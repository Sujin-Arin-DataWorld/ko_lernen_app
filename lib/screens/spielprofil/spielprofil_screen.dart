import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../../features/spielprofil/spielprofil_draft.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../services/account/account_transition_coordinator.dart';
import '../../services/account/account_ui_operations.dart';
import '../../services/local_data_lifetime.dart';
import '../../services/spielprofil_gateway.dart';
import '../../widgets/sori/account_operation_ui.dart';
import '../../widgets/sori/button.dart';
import '../../widgets/sori/cta_plaque.dart';
import '../../widgets/sori/dialog.dart';
import '../../widgets/sori/external_link.dart';
import '../../widgets/sori/sheet.dart';
import '../../widgets/sori/toast.dart';
import '../../widgets/sori/tokens.dart';

part 'spielprofil_layout.dart';
part 'spielprofil_pickers.dart';

class SpielprofilScreen extends StatefulWidget {
  const SpielprofilScreen({
    super.key,
    required this.initial,
    required this.onFinished,
    this.gateway,
  });
  final SpielprofilDraft initial;
  final VoidCallback onFinished;
  final SpielprofilGateway? gateway;

  @override
  State<SpielprofilScreen> createState() => _SpielprofilScreenState();
}

class _SpielprofilScreenState extends State<SpielprofilScreen> {
  late final _gateway = widget.gateway ?? SpielprofilGateway();
  late final _lease = LocalDataLifetime.capture();
  late SpielprofilDraft _draft = widget.initial;
  late bool _secondRoster = _draft.character > 6;
  late final _name = TextEditingController(text: _draft.name);
  late final _age = TextEditingController(text: _draft.age?.toString() ?? '');
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _nameFocus = FocusNode();
  final _ageFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _codeFocus = FocusNode();
  String _prefix = '+49';
  String? _error;
  bool _busy = false;
  bool _finished = false;
  bool _pickerOpen = false;
  SpielprofilSmsChallenge? _challenge;
  SpielprofilSmsChallenge? _autoConfirmed;
  String? _requestedNumber;
  Timer? _resendCooldown;
  AssetBundle? _bundle;
  Future<Map<String, _ArtPage>>? _layouts;

  AppL10n get t => AppL10n.of(context);
  bool get _inCode => _challenge != null;
  bool get _memberMatches =>
      _draft.accountUid.isNotEmpty && _gateway.memberUid == _draft.accountUid;

  @override
  void initState() {
    super.initState();
    if ((_draft.step == SpielprofilStep.phone ||
            _draft.step == SpielprofilStep.contacts) &&
        !_memberMatches) {
      _draft = _draft.copyWith(step: SpielprofilStep.account, accountUid: '');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (!identical(bundle, _bundle)) {
      _bundle = bundle;
      _layouts = _ArtPage.load(bundle);
    }
  }

  @override
  void dispose() {
    _resendCooldown?.cancel();
    _gateway.discardPendingPhone();
    for (final controller in [_name, _age, _phone, _code]) {
      controller.dispose();
    }
    for (final node in [_nameFocus, _ageFocus, _phoneFocus, _codeFocus]) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work, {String? error}) async {
    if (_busy || _finished) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } catch (_) {
      if (mounted) setState(() => _error = error ?? t.spielprofilServiceError);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        final automatic = _autoConfirmed;
        _autoConfirmed = null;
        if (automatic != null &&
            identical(automatic, _challenge) &&
            !_finished) {
          unawaited(_run(_verified));
        }
      }
    }
  }

  Future<void> _save(SpielprofilDraft next) async {
    await next.save(_lease);
    if (!mounted) return;
    if (next.step != _draft.step) FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _draft = next;
      _error = null;
    });
  }

  bool _validProfileAge(int? years) =>
      years != null && years >= 1 && years <= 120;

  void _profileValueChanged(String field, String value) {
    final corrected = field == 'name'
        ? _error == t.spielprofilBadName && value.trim().isNotEmpty
        : _error == t.spielprofilBadAge &&
              _validProfileAge(int.tryParse(value));
    if (corrected) {
      setState(() => _error = null);
    }
  }

  void _editProfile() {
    final name = _name.text.trim();
    final age = int.tryParse(_age.text.trim());
    if (name.isEmpty || !_validProfileAge(age)) {
      final missingName = name.isEmpty;
      setState(
        () => _error = missingName ? t.spielprofilBadName : t.spielprofilBadAge,
      );
      (missingName ? _nameFocus : _ageFocus).requestFocus();
      return;
    }
    unawaited(
      _run(
        () => _save(
          _draft.copyWith(
            name: name,
            age: age,
            step: _memberMatches
                ? SpielprofilStep.contacts
                : SpielprofilStep.account,
          ),
        ),
        error: t.spielprofilSaveError,
      ),
    );
  }

  Future<void> _complete({bool existingAccount = false}) async {
    if (existingAccount) {
      // The confirmed switch may have restored a different local generation.
      // Keep that account's profile, without copying the abandoned draft.
      final current = SpielprofilDraft.read();
      if (current != null && current.step != SpielprofilStep.complete) {
        await const SpielprofilDraft(step: SpielprofilStep.complete)
            .save(LocalDataLifetime.capture());
      }
    } else {
      await _save(
        _draft.copyWith(
          step: SpielprofilStep.complete,
          accountUid: _draft.accountUid.isEmpty ? _gateway.anonymousUid : null,
        ),
      );
    }
    if (!mounted || _finished) return;
    _finished = true;
    widget.onFinished();
  }

  Future<void> _authenticate(
    String provider, {
    bool existingIntent = false,
  }) async {
    final previousUid = _gateway.memberUid;
    try {
      if (!await _gateway.signInWith(provider) || !mounted) return;
    } on ExistingAccountLinkConflict catch (conflict) {
      if (!mounted) return;
      await confirmExistingAccountSwitch(
        context,
        conflict: conflict,
        operations: const ProductionAccountUiOperations(),
        retry: () => _authenticate(provider, existingIntent: existingIntent),
        onCompleted: () => _complete(existingAccount: true),
      );
      return;
    } catch (error) {
      final code = switch (error) {
        FirebaseAuthException(:final code) => code,
        PlatformException(:final code) => code,
        _ => null,
      };
      if (provider != 'facebook' ||
          !{
            'facebook-not-configured',
            'operation-not-allowed',
          }.contains(code)) {
        rethrow;
      }
      if (mounted) setState(() => _error = t.spielprofilFacebookUnavailable);
      return;
    }
    final uid = _gateway.memberUid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Missing authenticated account');
    }
    if (existingIntent &&
        (_gateway.phoneVerified ||
            (previousUid == uid && _draft.accountUid != uid))) {
      await _complete(existingAccount: true);
      return;
    }
    await _save(
      _draft.copyWith(
        accountUid: uid,
        step: _draft.name.isEmpty || _draft.age == null
            ? SpielprofilStep.profile
            : SpielprofilStep.contacts,
      ),
    );
  }

  Future<String?> _pick(Future<String?> Function() open) async {
    if (_pickerOpen) return null;
    _pickerOpen = true;
    try {
      return await open();
    } finally {
      _pickerOpen = false;
    }
  }

  Future<void> _login() async {
    if (_error != null) setState(() => _error = null);
    final provider = await _pick(() => _showSpielprofilLogin(context));
    if (provider != null && mounted) {
      await _run(() => _authenticate(provider, existingIntent: true));
    }
  }

  Future<bool> _requireMember() async {
    if (_memberMatches) return true;
    _gateway.discardContacts();
    _resetChallenge();
    await _save(_draft.copyWith(step: SpielprofilStep.account, accountUid: ''));
    return false;
  }

  Future<void> _contacts(bool allow) async {
    if (!await _requireMember() || !mounted) return;
    if (allow) {
      await _gateway.syncContacts();
    } else {
      _gateway.discardContacts();
    }
    if (!await _requireMember() || !mounted) return;
    if (_gateway.phoneVerified) {
      await _verified();
    } else {
      await _save(_draft.copyWith(step: SpielprofilStep.phone));
    }
  }

  Future<void> _verified() async {
    if (!await _requireMember() || !mounted) return;
    if (!_gateway.phoneVerified) {
      throw StateError('Phone verification not confirmed');
    }
    // Matching is optional; the gateway retains a failed request for retry.
    unawaited(_gateway.finishContacts().catchError((Object _) {}));
    await _complete();
  }

  void _resetChallenge() {
    _gateway.discardPendingPhone();
    _resendCooldown?.cancel();
    _resendCooldown = null;
    _challenge = null;
    _autoConfirmed = null;
    _requestedNumber = null;
    _code.clear();
  }

  Future<void> _sendSms({bool resend = false}) async {
    if (!await _requireMember() || !mounted) return;
    if (_gateway.phoneVerified) {
      await _verified();
      return;
    }
    final number = resend
        ? _requestedNumber
        : spielprofilPhoneNumber(_prefix, _phone.text);
    if (number == null) {
      if (mounted) setState(() => _error = t.spielprofilBadPhone);
      _phoneFocus.requestFocus();
      return;
    }
    if (resend && (_resendCooldown?.isActive ?? false)) return;
    final challenge = await _gateway.requestSms(number, resend: resend);
    if (!await _requireMember() || !mounted) return;
    if (challenge.verified || _gateway.phoneVerified) {
      await _verified();
      return;
    }
    if (challenge.id.isEmpty) throw StateError('Missing phone challenge');
    FocusManager.instance.primaryFocus?.unfocus();
    _code.clear();
    _resendCooldown?.cancel();
    _resendCooldown = Timer(const Duration(seconds: 30), () {
      if (mounted) setState(() {});
    });
    setState(() {
      _challenge = challenge;
      _requestedNumber = number;
    });
    final automatic = challenge.automaticVerification;
    if (automatic != null) {
      unawaited(_onAutomaticVerification(challenge, automatic));
    }
    if (resend && mounted) {
      soriNotice(context, t.spielprofilSmsSent);
    }
  }

  Future<void> _onAutomaticVerification(
    SpielprofilSmsChallenge challenge,
    Future<bool> automatic,
  ) async {
    final success = await automatic;
    if (!mounted ||
        !success ||
        !identical(_challenge, challenge) ||
        _finished) {
      return;
    }
    if (_busy) {
      _autoConfirmed = challenge;
    } else {
      await _run(_verified);
    }
  }

  Future<void> _verify() async {
    if (!await _requireMember() || !mounted) return;
    if (_gateway.phoneVerified) {
      await _verified();
      return;
    }
    final challenge = _challenge;
    if (challenge == null || !RegExp(r'^\d{6}$').hasMatch(_code.text)) {
      setState(() => _error = t.spielprofilBadCode);
      _codeFocus.requestFocus();
      return;
    }
    await _gateway.confirmSms(challenge, _code.text);
    if (mounted) await _verified();
  }

  Future<void> _country() async {
    final prefix = await _pick(() => _showSpielprofilCountry(context, _prefix));
    if (prefix != null && mounted) {
      setState(() {
        _prefix = prefix;
        _error = null;
      });
      _phoneFocus.requestFocus();
    }
  }

  void _back() {
    if (_busy || _finished) return;
    if (_draft.step == SpielprofilStep.select && _secondRoster) {
      setState(() => _secondRoster = false);
      return;
    }
    if (_inCode) {
      setState(_resetChallenge);
      return;
    }
    final previous = switch (_draft.step) {
      SpielprofilStep.select || SpielprofilStep.complete => null,
      SpielprofilStep.profile => SpielprofilStep.select,
      SpielprofilStep.account => SpielprofilStep.profile,
      SpielprofilStep.contacts => SpielprofilStep.account,
      SpielprofilStep.phone => SpielprofilStep.contacts,
    };
    if (previous != null) {
      unawaited(
        _run(
          () => _save(_draft.copyWith(step: previous)),
          error: t.spielprofilSaveError,
        ),
      );
    } else {
      unawaited(Navigator.of(context).maybePop());
    }
  }

  String get _pageId {
    final n = _draft.character.toString().padLeft(2, '0');
    return switch (_draft.step) {
      SpielprofilStep.select => 'select-$n',
      SpielprofilStep.profile => 'profile-$n',
      SpielprofilStep.account => 'account-$n',
      SpielprofilStep.contacts => '04-freunde',
      SpielprofilStep.phone => _inCode ? '06-code' : '05-nummer',
      SpielprofilStep.complete => '',
    };
  }

  void _act(String id) {
    if (_busy || _finished) return;
    if (id.startsWith('character-')) {
      final n = int.tryParse(id.substring(10));
      if (n != null && n >= 1 && n <= 12) {
        unawaited(_run(() => _save(_draft.copyWith(character: n))));
      }
      return;
    }
    switch (id) {
      case 'back':
        _back();
      case 'mehr-entdecken':
        setState(() => _secondRoster = true);
      case 'zur-ersten-auswahl':
        setState(() => _secondRoster = false);
      case 'das-bin-ich':
        unawaited(
          _run(() => _save(_draft.copyWith(step: SpielprofilStep.profile))),
        );
      case 'anmelden':
        unawaited(_login());
      case 'weiter':
        _editProfile();
      case 'terms':
        unawaited(openExternalUrl(context, 'https://hangul-sori.com/terms'));
      case 'privacy':
        unawaited(openExternalUrl(context, 'https://hangul-sori.com/privacy'));
      case 'mit-google-registrieren':
        unawaited(_run(() => _authenticate('google')));
      case 'mit-facebook-registrieren':
        unawaited(_run(() => _authenticate('facebook')));
      case 'mit-apple-registrieren':
        unawaited(_run(() => _authenticate('apple')));
      case 'als-gast-weiterlernen':
        unawaited(
          _run(() async {
            final uid = _gateway.memberUid;
            if (uid != null && uid.isNotEmpty) {
              await _save(
                _draft.copyWith(
                  step: SpielprofilStep.contacts,
                  accountUid: uid,
                ),
              );
            } else {
              _gateway.discardContacts();
              await _complete();
            }
          }),
        );
      case 'kontakte-synchronisieren':
        unawaited(_run(() => _contacts(true)));
      case 'ohne-synchronisierung-weiter':
        unawaited(_run(() => _contacts(false)));
      case 'country':
        unawaited(_country());
      case 'sms-code-anfordern':
        unawaited(_run(_sendSms, error: t.spielprofilSmsFailed));
      case 'code-bestaetigen':
        unawaited(_run(_verify, error: t.spielprofilCodeFailed));
      case 'code-erneut-senden':
        unawaited(
          _run(() => _sendSms(resend: true), error: t.spielprofilSmsFailed),
        );
      case 'nummer-aendern':
        setState(_resetChallenge);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop:
        !_busy &&
        !_inCode &&
        !_secondRoster &&
        _draft.step == SpielprofilStep.select,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _back();
    },
    child: Scaffold(
      backgroundColor: const Color(0xff103529),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<Map<String, _ArtPage>>(
                future: _layouts,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return Center(
                      child: Semantics(
                        label: t.speechIndicatorResolving,
                        child: const SoriLoadingIndicator(
                          color: SoriColors.gold,
                        ),
                      ),
                    );
                  }
                  final page = _visiblePage(snapshot.data);
                  return _layout(page);
                },
              ),
            ),
            if (_error != null)
              Material(
                color: const Color(0xffffebda),
                child: Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Color(0xff752b1f)),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            if (_busy) const LinearProgressIndicator(minHeight: 3),
          ],
        ),
      ),
    ),
  );
}

String? spielprofilPhoneNumber(String prefix, String raw) {
  final cleaned = raw.trim().replaceAll(RegExp(r'[\s()./\-]'), '');
  if (!RegExp(r'^\+?\d+$').hasMatch(cleaned)) return null;
  final international = cleaned.startsWith('00')
      ? '+${cleaned.substring(2)}'
      : cleaned.startsWith('+')
      ? cleaned
      : '$prefix$cleaned';
  try {
    final parsed = PhoneNumber.parse(international);
    return parsed.isValid() ? parsed.international : null;
  } on Exception {
    return null;
  }
}
