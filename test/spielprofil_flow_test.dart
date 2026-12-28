import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/onboarding_v2/onboarding_app_adapters.dart';
import 'package:ko_lernen_app/features/spielprofil/spielprofil_draft.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/screens/app_shell.dart';
import 'package:ko_lernen_app/screens/spielprofil/spielprofil_entry.dart';
import 'package:ko_lernen_app/screens/spielprofil/spielprofil_screen.dart';
import 'package:ko_lernen_app/services/local_data_lifetime.dart';
import 'package:ko_lernen_app/services/spielprofil_gateway.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/palette_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/einleitung_capture_assets.dart';

const captureDir = String.fromEnvironment('SPIELPROFIL_CAPTURE_DIR');
const captureKey = Key('spielprofil-capture');

// Keep widget-test fake time deterministic while using the production bundle's
// real manifest. Flutter delegates large string decoding to an isolate.
class _BundledArt extends CachingAssetBundle {
  _BundledArt(this.layout);
  final String layout;
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      key == 'assets/spielprofil/layout.json'
      ? Future.value(layout)
      : rootBundle.loadString(key, cache: cache);
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

class _Gateway extends SpielprofilGateway {
  @override
  String? anonymousUid;
  @override
  String? memberUid;
  @override
  bool phoneVerified = false;
  final providers = <String>[];
  final sent = <String>[];
  final confirms = <String>[];
  final automatic = Completer<bool>();
  int syncs = 0, finished = 0, clears = 0;
  bool granted = true, cancel = false;
  bool facebookConfigured = true;
  Completer<bool>? signingIn;
  @override
  Future<bool> signInWith(String provider) async {
    providers.add(provider);
    if (provider == 'facebook' && !facebookConfigured) {
      throw PlatformException(code: 'facebook-not-configured');
    }
    if (cancel || (signingIn != null && !await signingIn!.future)) return false;
    memberUid = 'member-a';
    return true;
  }

  @override
  Future<bool> syncContacts() async {
    syncs++;
    return granted;
  }

  @override
  Future<void> finishContacts() async {
    finished++;
  }

  @override
  void discardContacts() {
    clears++;
  }

  @override
  void discardPendingPhone() {}
  @override
  Future<SpielprofilSmsChallenge> requestSms(
    String e164, {
    bool resend = false,
  }) async {
    sent.add(e164);
    return SpielprofilSmsChallenge(
      id: 'challenge-${sent.length}',
      automaticVerification: automatic.future,
    );
  }

  @override
  Future<void> confirmSms(
    SpielprofilSmsChallenge challenge,
    String digits,
  ) async {
    confirms.add(digits);
    if (digits != '123456') throw StateError('invalid');
    phoneVerified = true;
  }
}

Finder byId(String id) => find.byKey(ValueKey('spielprofil-$id'));
Future<void> tap(WidgetTester tester, String id) async {
  final f = byId(id);
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _show(
  WidgetTester tester,
  _Gateway gateway,
  SpielprofilDraft draft,
  VoidCallback finish, {
  String locale = 'de',
  double width = 402,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 874);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final layout = await tester.runAsync(
    () => rootBundle.loadString('assets/spielprofil/layout.json'),
  );
  final bundle = _BundledArt(layout!);
  await tester.pumpWidget(
    RepaintBoundary(
      key: captureKey,
      child: MaterialApp(
        locale: Locale(locale),
        theme: AppTheme.lightFor(
          PaletteVariant.dancheong,
          locale: Locale(locale),
        ),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: DefaultAssetBundle(
          bundle: bundle,
          child: SpielprofilScreen(
            key: ValueKey('screen-${draft.step}-${draft.character}'),
            initial: draft,
            gateway: gateway,
            onFinished: finish,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> capture(WidgetTester tester, String name) async {
  if (captureDir.isEmpty) return;
  await settleEinleitungCaptureAssets(tester);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(captureKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final dir = Directory(captureDir)..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadEinleitungFonts);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Storage.resetForTesting();
    await Storage.init();
  });
  test('only new onboarding completions acquire a profile and keep saved course data', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('kl_last_activity_id', 'lesson-before-update');
    await Storage.setHasCompletedOnboardingStrict(true);
    expect(afterEinleitung(), isA<AppShell>());
    expect(SpielprofilDraft.read(), isNull);
    await Storage.setHasCompletedOnboardingStrict(false);
    await StorageOnboardingCommitGateway().markLegacyOnboardingComplete();
    expect(SpielprofilDraft.read()?.step, SpielprofilStep.select);
    expect(afterEinleitung(), isNot(isA<AppShell>()));
    await const SpielprofilDraft(
      character: 12,
      name: 'Mika',
      age: 24,
      step: SpielprofilStep.complete,
    ).save(LocalDataLifetime.capture());
    await SpielprofilDraft.beginIfAbsent();
    expect(SpielprofilDraft.read()?.character, 12);
    expect(afterEinleitung(), isA<AppShell>());
    expect(
      preferences.getString('kl_last_activity_id'),
      'lesson-before-update',
    );
  });
  test('number entry accepts both national and international forms', () {
    expect(spielprofilPhoneNumber('+49', '0176 12345678'), '+4917612345678');
    expect(spielprofilPhoneNumber('+49', '+82-10-1234-5678'), '+821012345678');
    expect(spielprofilPhoneNumber('+39', '02 12345678'), '+390212345678');
    expect(spielprofilPhoneNumber('+49', '0043 664 123456'), '+43664123456');
    expect(spielprofilPhoneNumber('+49', '12 letters'), isNull);
  });
  testWidgets(
    'roster, blank real inputs, legal links and direct guest learning',
    (tester) async {
      final gateway = _Gateway()..anonymousUid = 'local-guest';
      var finished = 0;
      await _show(tester, gateway, const SpielprofilDraft(), () => finished++);
      await capture(tester, '01-select');
      await tap(tester, 'mehr-entdecken');
      expect(SpielprofilDraft.read()?.character ?? 1, 1);
      await tap(tester, 'character-12');
      await capture(tester, '01b-select-12');
      await tap(tester, 'zur-ersten-auswahl');
      expect(SpielprofilDraft.read()?.character, 12);
      await tap(tester, 'das-bin-ich');
      await tap(tester, 'weiter');
      expect(find.text('Gib deinen Spielnamen ein.'), findsOneWidget);
      await capture(tester, 'error-name');
      expect(byId('terms'), findsOneWidget);
      expect(byId('privacy'), findsOneWidget);
      await tester.enterText(byId('input-name'), 'Mika');
      await tester.enterText(byId('input-age'), '0');
      await tap(tester, 'weiter');
      expect(
        find.text('Gib dein Alter zwischen 1 und 120 Jahren ein.'),
        findsOneWidget,
      );
      await capture(tester, 'error-age');
      await tester.enterText(byId('input-age'), '24');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(SpielprofilDraft.read()?.step, SpielprofilStep.account);
      await capture(tester, '03-account-12');
      await tap(tester, 'als-gast-weiterlernen');
      expect(finished, 1);
      expect(gateway.providers, isEmpty);
      expect(gateway.syncs, 0);
      expect(gateway.sent, isEmpty);
      final saved = SpielprofilDraft.read()!;
      expect(saved.accountUid, 'local-guest');
      expect(
        (saved.character, saved.age, saved.name, saved.step),
        (12, 24, 'Mika', SpielprofilStep.complete),
      );
    },
  );
  testWidgets(
    'real registration boundary, denied contact permission, invalid and confirmed SMS',
    (tester) async {
      final gateway = _Gateway()..granted = false;
      var finished = 0;
      const draft = SpielprofilDraft(
        step: SpielprofilStep.account,
        name: 'Mika',
        age: 24,
        character: 2,
      );
      await _show(tester, gateway, draft, () => finished++);
      gateway.cancel = true;
      await tap(tester, 'mit-google-registrieren');
      expect(byId('mit-facebook-registrieren'), findsOneWidget);
      gateway.cancel = false;
      await tap(tester, 'mit-facebook-registrieren');
      expect(gateway.providers, ['google', 'facebook']);
      expect(SpielprofilDraft.read()?.step, SpielprofilStep.contacts);
      await capture(tester, '04-freunde');
      await tap(tester, 'kontakte-synchronisieren');
      expect(gateway.syncs, 1);
      await capture(tester, '05-nummer');
      await tester.tap(byId('country'));
      await tester.pump();
      await tester.pump(
        kThemeAnimationDuration + const Duration(milliseconds: 100),
      );
      await capture(tester, 'country-dialog');
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      await tap(tester, 'sms-code-anfordern');
      expect(gateway.sent, isEmpty);
      await capture(tester, 'error-phone');
      await tester.enterText(byId('input-phone'), '0176 12345678');
      await tap(tester, 'sms-code-anfordern');
      expect(gateway.sent, ['+4917612345678']);
      await capture(tester, '06-code');
      await tester.enterText(byId('input-code'), '12');
      await tester.pump();
      await capture(tester, 'code-partial-focus');
      await tester.enterText(byId('input-code'), '000000');
      await tap(tester, 'code-bestaetigen');
      expect(finished, 0);
      expect(find.textContaining('nicht bestätigt'), findsOneWidget);
      await capture(tester, 'error-code');
      await tester.enterText(byId('input-code'), '123456');
      await tap(tester, 'code-bestaetigen');
      expect(finished, 1);
      expect(gateway.finished, 1);
      expect(Storage.spielprofilRecord, isNot(contains('17612345678')));
      expect(Storage.spielprofilRecord, isNot(contains('123456')));
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('Facebook sign-in can be retried after a configuration error', (
    tester,
  ) async {
    final gateway = _Gateway()..facebookConfigured = false;
    var finished = 0;
    await _show(
      tester,
      gateway,
      const SpielprofilDraft(character: 8),
      () => finished++,
    );
    Future<void> login() async {
      await tester.ensureVisible(byId('anmelden'));
      await tester.tap(byId('anmelden'));
      await tester.pump();
      await tester.pump(
        kThemeAnimationDuration + const Duration(milliseconds: 100),
      );
      expect(
        find.textContaining(
          'Die Facebook-Anmeldung ist derzeit nicht verfügbar.',
        ),
        findsNothing,
      );
      await capture(
        tester,
        gateway.providers.isEmpty ? 'login-sheet' : 'login-sheet-retry',
      );
      await tester.tap(find.bySemanticsLabel('Mit Facebook anmelden'));
      await tester.pumpAndSettle();
    }

    await login();
    expect(
      find.textContaining(
        'Die Facebook-Anmeldung ist derzeit nicht verfügbar.',
      ),
      findsOneWidget,
    );
    expect(finished, 0);
    gateway
      ..facebookConfigured = true
      ..phoneVerified = true;
    await login();
    expect(gateway.providers, ['facebook', 'facebook']);
    expect(finished, 1);
    expect(gateway.sent, isEmpty);
  });

  testWidgets(
    'registration art clears the binding and retains usable touch targets',
    (tester) async {
      const draft = SpielprofilDraft(
        step: SpielprofilStep.account,
        character: 12,
        name: 'Mika',
        age: 24,
      );
      const providers = [
        'mit-google-registrieren',
        'mit-facebook-registrieren',
        'mit-apple-registrieren',
      ];
      for (final width in [320.0, 349.0, 350.0, 371.0, 402.0]) {
        await _show(tester, _Gateway(), draft, () {}, width: width);
        final rows = [
          for (final id in [...providers, 'als-gast-weiterlernen'])
            tester.getRect(byId(id)),
        ];
        for (var n = 0; n < rows.length; n++) {
          expect(rows[n].height, greaterThanOrEqualTo(47.99));
          expect(rows[n].center.dx, closeTo(rows.first.center.dx, .01));
          if (n > 0) expect(rows[n].top, greaterThan(rows[n - 1].bottom));
        }
        expect(rows.last.width, lessThan(rows.first.width));
        if (width == 402) {
          expect(rows.first.width, closeTo(308, .01));
          expect(rows.first.center.dx, closeTo(206, .01));
          expect(rows.last.width, closeTo(264, .01));
          expect(rows[1].center.dy - rows[0].center.dy, closeTo(62, .01));
          expect(rows[2].center.dy - rows[1].center.dy, closeTo(62, .01));
        }
        final facebookArt = find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName.endsWith(
                '/mit-facebook-registrieren.png',
              ),
        );
        expect(
          tester.getSize(facebookArt).aspectRatio,
          closeTo(2148 / 732, .01),
        );
      }
      await _show(tester, _Gateway(), draft, () {}, width: 350, textScale: 2);
      final facebook = byId(providers[1]);
      await tester.ensureVisible(facebook);
      final fb = tester.getRect(facebook);
      expect(fb.height, greaterThan(52));
      expect(
        fb.contains(
          tester.getRect(find.text('Mit Facebook registrieren')).bottomRight -
              const Offset(1, 1),
        ),
        isTrue,
      );
      expect(tester.getRect(byId(providers[2])).top, greaterThan(fb.bottom));
      final copy = tester.widget<Text>(find.text('Mit Facebook registrieren'));
      final word = TextPainter(
        text: TextSpan(text: 'registrieren', style: copy.style),
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.linear(2),
      )..layout();
      expect(word.width, lessThan(fb.width - 22));
      word.dispose();
      await capture(tester, 'account-accessibility-350-200');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'registration targets keep provider and guest actions separate at 350dp',
    (tester) async {
      final gateway = _Gateway()..cancel = true;
      var finished = 0;
      await _show(
        tester,
        gateway,
        const SpielprofilDraft(
          step: SpielprofilStep.account,
          character: 2,
          name: 'Mika',
          age: 24,
        ),
        () => finished++,
        width: 350,
      );
      for (final provider in ['google', 'facebook', 'apple']) {
        final target = tester.getRect(byId('mit-$provider-registrieren'));
        await tester.tapAt(Offset(target.center.dx, target.bottom - 1));
        await tester.pumpAndSettle();
        expect(gateway.providers.last, provider);
      }
      final guest = tester.getRect(byId('als-gast-weiterlernen'));
      await tester.tapAt(Offset(guest.center.dx, guest.top + 1));
      await tester.pumpAndSettle();
      expect(gateway.providers, ['google', 'facebook', 'apple']);
      expect(finished, 1);
    },
  );

  testWidgets(
    'English large-type flow keeps the chosen figure, prevents duplicate provider taps and skips contacts',
    (tester) async {
      final gateway = _Gateway()..signingIn = Completer<bool>();
      var finished = 0;
      const draft = SpielprofilDraft(
        step: SpielprofilStep.account,
        character: 3,
        name: 'Ari',
        age: 21,
      );
      await _show(
        tester,
        gateway,
        draft,
        () => finished++,
        locale: 'en',
        width: 320,
        textScale: 2,
      );
      expect(find.text('How would you like to start?'), findsOneWidget);
      final button = byId('mit-apple-registrieren');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
      await tester.tap(button);
      await tester.pump();
      expect(gateway.providers, ['apple']);
      gateway.signingIn!.complete(true);
      await tester.pumpAndSettle();
      await tap(tester, 'ohne-synchronisierung-weiter');
      expect(gateway.syncs, 0);
      expect(gateway.clears, 1);
      await tester.enterText(byId('input-phone'), '+43664123456');
      await tap(tester, 'sms-code-anfordern');
      await tap(tester, 'nummer-aendern');
      expect(byId('input-phone'), findsOneWidget);
      await tap(tester, 'sms-code-anfordern');
      gateway.phoneVerified = true;
      gateway.automatic.complete(true);
      await tester.pumpAndSettle();
      expect(finished, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'a restored authenticated step must belong to the same current account',
    (tester) async {
      final gateway = _Gateway()..memberUid = 'another-member';
      const draft = SpielprofilDraft(
        step: SpielprofilStep.phone,
        accountUid: 'member-a',
        name: 'Mika',
        age: 24,
      );
      await _show(tester, gateway, draft, () {});
      expect(byId('mit-google-registrieren'), findsOneWidget);
      expect(byId('sms-code-anfordern'), findsNothing);
      expect(gateway.sent, isEmpty);
    },
  );
  testWidgets(
    'all twelve choices preserve the selected identity when switching pages',
    (tester) async {
      await _show(tester, _Gateway(), const SpielprofilDraft(), () {});
      for (var n = 1; n <= 12; n++) {
        if (n == 7) await tap(tester, 'mehr-entdecken');
        await tap(tester, 'character-$n');
        expect(SpielprofilDraft.read()?.character, n);
      }
      await tap(tester, 'das-bin-ich');
      expect(SpielprofilDraft.read()?.character, 12);
      expect(byId('input-name'), findsOneWidget);
    },
  );

  testWidgets(
    'approved opt-in, resend cooldown and automatic SMS verification',
    (tester) async {
      final gateway = _Gateway()..memberUid = 'member-a';
      const draft = SpielprofilDraft(
        step: SpielprofilStep.contacts,
        accountUid: 'member-a',
        character: 4,
        name: 'Ari',
        age: 24,
      );
      var completed = 0;
      await _show(tester, gateway, draft, () => completed++);
      await tap(tester, 'kontakte-synchronisieren');
      expect(gateway.syncs, 1);
      await tester.enterText(byId('input-phone'), '0176 12345678');
      await tap(tester, 'sms-code-anfordern');
      await tester.pump(const Duration(seconds: 31));
      await capture(tester, 'code-can-resend');
      await tap(tester, 'code-erneut-senden');
      expect(gateway.sent, ['+4917612345678', '+4917612345678']);
      gateway.phoneVerified = true;
      gateway.automatic.complete(true);
      await tester.pumpAndSettle();
      expect(completed, 1);
      expect(gateway.finished, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'capture every personalized Figma state with editable Flutter inputs',
    (tester) async {
      for (var n = 1; n <= 12; n++) {
        for (final step in [
          SpielprofilStep.select,
          SpielprofilStep.profile,
          SpielprofilStep.account,
        ]) {
          final draft = SpielprofilDraft(
            character: n,
            name: 'Mika',
            age: 24,
            step: step,
          );
          await _show(tester, _Gateway(), draft, () {});
          final number = n.toString().padLeft(2, '0');
          await capture(tester, '${step.name}-$number');
          if (step == SpielprofilStep.select) {
            await tap(tester, n <= 6 ? 'mehr-entdecken' : 'zur-ersten-auswahl');
            await capture(tester, 'roster-alternate-$number');
            expect(
              byId(n <= 6 ? 'character-7' : 'character-1'),
              findsOneWidget,
            );
          }
        }
      }
    },
    skip:
        captureDir.isEmpty ||
        !const bool.fromEnvironment('SPIELPROFIL_CAPTURE_ALL'),
    timeout: const Timeout(Duration(minutes: 5)),
  );

  testWidgets(
    'profile controls remain distinct on both illustrated page sizes',
    (tester) async {
      void checkTargets(List<String> labels) {
        final occupied = <Rect>[];
        for (final id in labels) {
          final target = tester.getRect(byId(id));
          expect(target.width, greaterThanOrEqualTo(47.99), reason: id);
          expect(target.height, greaterThanOrEqualTo(47.99), reason: id);
          for (final other in occupied) {
            expect(
              target.overlaps(other),
              isFalse,
              reason: '$id intersects $other',
            );
          }
          occupied.add(target);
        }
      }

      for (final width in [350.0, 402.0]) {
        final gateway = _Gateway()..memberUid = 'member-a';
        for (final step in [
          SpielprofilStep.select,
          SpielprofilStep.profile,
          SpielprofilStep.contacts,
        ]) {
          await tester.pumpWidget(const SizedBox());
          await _show(
            tester,
            gateway,
            SpielprofilDraft(
              step: step,
              accountUid: 'member-a',
              name: 'Mika',
              age: 24,
            ),
            () {},
            width: width,
          );
          switch (step) {
            case SpielprofilStep.select:
              checkTargets([
                for (var n = 1; n <= 6; n++) 'character-$n',
                'mehr-entdecken',
                'das-bin-ich',
                'anmelden',
              ]);
            case SpielprofilStep.profile:
              checkTargets([
                'terms',
                'privacy',
                'weiter',
                'input-name',
                'input-age',
              ]);
            case SpielprofilStep.contacts:
              checkTargets([
                'kontakte-synchronisieren',
                'ohne-synchronisierung-weiter',
              ]);
              await tap(tester, 'ohne-synchronisierung-weiter');
              checkTargets(['country', 'input-phone', 'sms-code-anfordern']);
              await tester.enterText(byId('input-phone'), '0176 12345678');
              await tap(tester, 'sms-code-anfordern');
              checkTargets([
                'code-bestaetigen',
                'code-erneut-senden',
                'nummer-aendern',
              ]);
            default:
              fail('Unexpected step');
          }
          expect(tester.takeException(), isNull);
        }
      }
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'enlarged profile preserves the two-column choices and reachable legal links',
    (tester) async {
      for (final locale in ['de', 'en']) {
        for (final selected in [2, 8]) {
          await tester.pumpWidget(const SizedBox());
          await _show(
            tester,
            _Gateway(),
            SpielprofilDraft(character: selected),
            () {},
            width: 320,
            textScale: 2,
            locale: locale,
          );
          await tester.ensureVisible(byId('character-$selected'));
          final cell = byId('character-$selected');
          final node = tester.getSemantics(cell);
          expect(node.label, contains('$selected'));
          expect(node.label.length, greaterThan(14));
          final first = selected <= 6 ? 1 : 7;
          expect(
            tester.getRect(byId('character-$first')).top,
            closeTo(tester.getRect(byId('character-${first + 1}')).top, .1),
          );
          expect(
            tester.getRect(byId('character-${first + 2}')).top,
            greaterThan(tester.getRect(byId('character-$first')).bottom),
          );
          await capture(tester, 'select-$selected-$locale-320-200');
        }
        await tester.pumpWidget(const SizedBox());
        await _show(
          tester,
          _Gateway(),
          const SpielprofilDraft(
            step: SpielprofilStep.profile,
            character: 8,
            name: 'Mika',
            age: 24,
          ),
          () {},
          width: 320,
          textScale: 2,
          locale: locale,
        );
        await capture(tester, 'profile-$locale-320-200');
        await tester.ensureVisible(byId('weiter'));
        for (final id in ['terms', 'privacy', 'weiter']) {
          expect(tester.getSize(byId(id)).height, greaterThanOrEqualTo(47.99));
        }
        await capture(tester, 'profile-bottom-$locale-320-200');
        await tap(tester, 'weiter');
        expect(byId('als-gast-weiterlernen'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('profile artwork capture uses actual editable text', (
    tester,
  ) async {
    const draft = SpielprofilDraft(
      step: SpielprofilStep.profile,
      character: 1,
      name: 'Mika',
      age: 24,
    );
    await _show(tester, _Gateway(), draft, () {});
    expect(
      tester.widget<TextField>(byId('input-name')).controller!.text,
      'Mika',
    );
    await capture(tester, '02-profil');
  });
}
