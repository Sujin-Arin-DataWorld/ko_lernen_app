import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/spielprofil/spielprofil_draft.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/screens/spielprofil/spielprofil_screen.dart';
import 'package:ko_lernen_app/services/palette_service.dart';
import 'package:ko_lernen_app/services/spielprofil_gateway.dart';
import 'package:ko_lernen_app/theme.dart';

import 'support/einleitung_capture_assets.dart';

class _Member extends SpielprofilGateway {
  @override
  String get memberUid => 'picker-member';
  @override
  bool get phoneVerified => false;
  @override
  Future<SpielprofilSmsChallenge> requestSms(
    String e164, {
    bool resend = false,
  }) async => SpielprofilSmsChallenge(id: 'test-cell-selection');
}

class _ArtBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      key == 'assets/spielprofil/layout.json'
      ? File(key).readAsStringSync()
      : rootBundle.loadString(key, cache: cache);

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

const _captureKey = Key('picker-capture');

Finder _id(String id) => find.byKey(ValueKey('spielprofil-$id'));

Future<void> _open(WidgetTester tester, String id) async {
  await tester.ensureVisible(_id(id));
  await tester.tap(_id(id));
  await tester.pumpAndSettle();
}

Future<void> _show(
  WidgetTester tester,
  SpielprofilStep step, {
  bool large = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = large
      ? const Size(350, 720)
      : const Size(402, 874);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _captureKey,
      child: MaterialApp(
        locale: Locale(large ? 'en' : 'de'),
        theme: AppTheme.lightFor(
          PaletteVariant.dancheong,
          locale: Locale(large ? 'en' : 'de'),
        ),
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(large ? 2 : 1)),
          child: child!,
        ),
        home: DefaultAssetBundle(
          bundle: _ArtBundle(),
          child: SpielprofilScreen(
            initial: SpielprofilDraft(step: step, accountUid: 'picker-member'),
            gateway: _Member(),
            onFinished: () =>
                fail('A local picker must not complete onboarding'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  const path = String.fromEnvironment('SPIELPROFIL_CAPTURE_DIR');
  if (path.isEmpty) return;
  await settleEinleitungCaptureAssets(tester);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_captureKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(path).createSync(recursive: true);
      File('$path/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadEinleitungFonts);

  testWidgets('SMS cells follow the native selection when a digit is tapped', (
    tester,
  ) async {
    await _show(tester, SpielprofilStep.phone);
    expect(
      find.image(const AssetImage('assets/spielprofil/05-nummer-label.webp')),
      findsOneWidget,
    );
    await tester.enterText(_id('input-phone'), '0176 12345678');
    await _open(tester, 'sms-code-anfordern');
    expect(
      find.image(const AssetImage('assets/spielprofil/06-code-label.webp')),
      findsOneWidget,
    );
    final code = _id('input-code');
    await tester.enterText(code, '123');
    final row = tester.getRect(code);
    await tester.tapAt(Offset(row.left + row.width * .20, row.center.dy));
    await tester.pump();
    final field = tester.widget<TextField>(code);
    expect(field.controller!.selection.extentOffset, 1);
    expect(field.focusNode!.hasFocus, isTrue);
    await _capture(tester, 'sms-code-partial-focused');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a country code can be corrected in place and applied', (
    tester,
  ) async {
    await _show(tester, SpielprofilStep.phone);
    await _open(tester, 'country');
    expect(find.byType(LinearProgressIndicator), findsNothing);
    final country = _id('input-country');
    await tester.enterText(country, '+0000');
    await tester.tap(find.text('Weiter'));
    await tester.pumpAndSettle();
    final error = find.text('Gib eine gültige Ländervorwahl ein, etwa +49.');
    expect(error, findsOneWidget);
    expect(country, findsOneWidget);
    await _capture(tester, 'country-dialog-error');

    await tester.enterText(country, '+43');
    await tester.pump();
    expect(error, findsNothing);
    await _capture(tester, 'country-dialog-recovered');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(country, findsNothing);
    expect(find.text('+43'), findsOneWidget);
    expect(
      tester.widget<TextField>(_id('input-phone')).focusNode!.hasFocus,
      isTrue,
    );
    await _capture(tester, 'phone-country-updated');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'large English local pickers retain close, cancel and provider actions',
    (tester) async {
      await _show(tester, SpielprofilStep.select, large: true);
      await _open(tester, 'anmelden');
      expect(find.byType(LinearProgressIndicator), findsNothing);
      for (final provider in ['google', 'facebook', 'apple']) {
        expect(
          tester.getSize(_id('login-$provider')).height,
          greaterThanOrEqualTo(48),
        );
      }
      expect(
        tester.getSize(_id('login-close')).shortestSide,
        greaterThanOrEqualTo(48),
      );
      await _capture(tester, 'login-sheet-en-200');
      await _open(tester, 'login-close');
      expect(_id('login-google'), findsNothing);
      await tester.pumpWidget(const SizedBox());

      await _show(tester, SpielprofilStep.phone, large: true);
      await _open(tester, 'country');
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await _capture(tester, 'country-dialog-en-200');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(_id('input-country'), findsNothing);
      expect(_id('input-phone'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
