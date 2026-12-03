import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'auth_service.dart';
import 'spielprofil_contacts.dart';

class SpielprofilSmsChallenge {
  const SpielprofilSmsChallenge({
    required this.id,
    this.verified = false,
    this.automaticVerification,
  });

  final String id;
  final bool verified;
  final Future<bool>? automaticVerification;
}

class _PhoneRequest {
  _PhoneRequest(this.uid, this.phone);

  final String uid;
  final String phone;
  final sent = Completer<SpielprofilSmsChallenge>();
  final automatic = Completer<bool>();
  String? id;
  int? resendToken;
  ConfirmationResult? webConfirmation;
  Future<void>? linking;

  void codeSent(String verificationId) {
    id = verificationId;
    if (!sent.isCompleted) {
      sent.complete(
        SpielprofilSmsChallenge(
          id: verificationId,
          automaticVerification: automatic.future,
        ),
      );
    }
  }

  void verified() {
    if (!automatic.isCompleted) automatic.complete(true);
    if (!sent.isCompleted) {
      id ??= 'verified';
      sent.complete(SpielprofilSmsChallenge(id: id!, verified: true));
    }
  }

  void fail(Object error, [StackTrace? stack]) {
    if (!sent.isCompleted) sent.completeError(error, stack);
  }

  void abandon() {
    if (!automatic.isCompleted) automatic.complete(false);
    fail(StateError('Die Anfrage ist nicht mehr aktuell.'));
  }
}

class SpielprofilGateway {
  final _contacts = SpielprofilContacts();
  _PhoneRequest? _request;

  String? get memberUid {
    final user = AuthService.current;
    return user == null || user.isAnonymous ? null : user.uid;
  }

  String? get anonymousUid {
    final user = AuthService.current;
    return user != null && user.isAnonymous ? user.uid : null;
  }

  bool get phoneVerified =>
      memberUid != null &&
      (AuthService.current?.phoneNumber?.isNotEmpty ?? false);

  Future<bool> signInWith(String provider) async {
    final user = switch (provider.toLowerCase()) {
      'apple' => await AuthService.linkWithApple(),
      'facebook' => await AuthService.linkWithFacebook(),
      'google' => await AuthService.linkWithGoogle(),
      _ => throw ArgumentError.value(provider, 'provider'),
    };
    return user != null && memberUid == user.uid;
  }

  Future<bool> syncContacts() => _contacts.requestSync();

  Future<void> finishContacts() => _contacts.finish();

  void discardPendingPhone() {
    final pending = _request;
    _request = null;
    pending?.abandon();
  }

  void discardContacts() => _contacts.clear();

  bool _isCurrent(_PhoneRequest request) =>
      identical(request, _request) && memberUid == request.uid;

  User _userFor(_PhoneRequest request) {
    if (!_isCurrent(request)) {
      throw StateError('Die Anmeldung hat sich geändert.');
    }
    return AuthService.current!;
  }

  Future<SpielprofilSmsChallenge> requestSms(
    String e164, {
    bool resend = false,
  }) {
    final user = AuthService.current;
    if (user == null || user.isAnonymous) {
      throw StateError('Melde dich zuerst an.');
    }
    if (!RegExp(r'^\+[1-9]\d{6,14}$').hasMatch(e164)) {
      throw const FormatException('Ungültige Handynummer.');
    }
    final previous = _request;
    final token = resend && previous?.uid == user.uid && previous?.phone == e164
        ? previous?.resendToken
        : null;
    discardPendingPhone();
    final pending = _PhoneRequest(user.uid, e164);
    _request = pending;
    if (user.phoneNumber == e164) {
      pending.verified();
    } else if (user.phoneNumber?.isNotEmpty ?? false) {
      pending.fail(
        StateError('Für dieses Konto ist bereits eine Nummer bestätigt.'),
      );
    } else {
      unawaited(_start(pending, token));
    }
    return pending.sent.future;
  }

  Future<void> _start(_PhoneRequest pending, int? token) async {
    try {
      if (kIsWeb) {
        final response = await _userFor(pending)
            .linkWithPhoneNumber(pending.phone);
        _userFor(pending);
        pending.webConfirmation = response;
        pending.codeSent(response.verificationId);
        return;
      }
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: pending.phone,
        forceResendingToken: token,
        verificationCompleted: (credential) async {
          if (!_isCurrent(pending)) return;
          try {
            await _link(pending, (user) => user.linkWithCredential(credential));
            pending.verified();
          } on Object catch (error, stack) {
            if (_isCurrent(pending)) pending.fail(error, stack);
          }
        },
        verificationFailed: (error) => pending.fail(error),
        codeSent: (id, resendToken) {
          if (!_isCurrent(pending)) return;
          pending.resendToken = resendToken;
          pending.codeSent(id);
        },
        codeAutoRetrievalTimeout: (id) {
          if (_isCurrent(pending) && !pending.sent.isCompleted) {
            pending.codeSent(id);
          }
        },
      );
    } on Object catch (error, stack) {
      pending.fail(error, stack);
    }
  }

  Future<void> confirmSms(
    SpielprofilSmsChallenge challenge,
    String digits,
  ) async {
    final pending = _request;
    if (pending == null || pending.id != challenge.id) {
      throw StateError('Fordere einen neuen Code an.');
    }
    if (_userFor(pending).phoneNumber == pending.phone) return;
    if (!RegExp(r'^\d{6}$').hasMatch(digits)) {
      throw const FormatException('Gib sechs Ziffern ein.');
    }
    final web = pending.webConfirmation;
    await _link(
      pending,
      (user) => web == null
          ? user.linkWithCredential(
              PhoneAuthProvider.credential(
                verificationId: challenge.id,
                smsCode: digits,
              ),
            )
          : web.confirm(digits),
    );
  }

  Future<void> _link(
    _PhoneRequest pending,
    Future<UserCredential> Function(User) action,
  ) {
    final current = pending.linking;
    if (current != null) return current;
    final result = AuthService.runDurableAccountAdmission<void>(
      onAdmitted: () async {
        final user = _userFor(pending);
        if (user.phoneNumber == pending.phone) return;
        final linked = await action(user);
        if (linked.user?.uid != pending.uid || !_isCurrent(pending)) {
          throw StateError('Die Anmeldung hat sich geändert.');
        }
        if (linked.user?.phoneNumber != pending.phone) {
          await user.reload();
          if (_userFor(pending).phoneNumber != pending.phone) {
            throw StateError('Die Nummer wurde nicht bestätigt.');
          }
        }
      },
      onBlocked: () async =>
          throw StateError('Die Kontoänderung ist noch nicht abgeschlossen.'),
    );
    pending.linking = result;
    return result.whenComplete(() => pending.linking = null);
  }
}
