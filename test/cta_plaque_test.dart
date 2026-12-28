import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/widgets/sori/cta_image_catalog.dart';
import 'package:ko_lernen_app/widgets/sori/cta_plaque.dart';

import 'support/einleitung_capture_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every packaged CTA is the exact reviewed whole image', () {
    final hashes = jsonDecode(
      File('test/fixtures/cta_image_hashes.json').readAsStringSync(),
    ) as Map;
    final directory = Directory('assets/illustrations/cta_images');
    final paths = [
      for (final image in directory.listSync().whereType<File>())
        image.path.replaceAll(Platform.pathSeparator, '/'),
      'assets/illustrations/cta_masters/gold-weiter.png',
    ];
    expect(paths, unorderedEquals(hashes.keys));
    for (final path in paths) {
      expect(
        sha256.convert(File(path).readAsBytesSync()).toString(),
        hashes[path],
        reason: path,
      );
    }
    final layout = jsonDecode(
      File('assets/spielprofil/layout.json').readAsStringSync(),
    ) as Map;
    for (final screen in layout['screens'] as List) {
      final plaques = (screen['layers'] as List).where(
        (l) => ['action', 'plaque'].contains(l['type']),
      );
      expect(plaques, isNotEmpty, reason: screen['id']);
      for (final plaque in plaques) {
        expect(plaque.keys, isNot(contains('asset')));
        expect(plaque.keys, isNot(contains('visualAsset')));
      }
    }
  });

  test('all introduction and profile actions resolve to packaged art in both app languages', () {
    for (final lang in ['de', 'en']) {
      final strings =
          jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map;
      void verify(String label, {bool compact = false, bool gold = false}) {
        final image = ctaImageFor(label, compact: compact, gold: gold);
        expect(image, isNotNull, reason: label);
        expect(File(image!.asset).existsSync(), isTrue, reason: image.asset);
      }

      for (final key in [
        'welcomeStart',
        'welcomeLater',
        'introApplyLevel',
        'btnClose',
        'btnRetry',
        'onboardingJourneyListen',
        'onboardingDemoStop',
        'onboardingV2CompanionContinue',
        'spielprofilMore',
        'spielprofilFirstChoice',
        'spielprofilChoose',
        'spielprofilLogin',
        'spielprofilGoogle',
        'spielprofilFacebook',
        'spielprofilApple',
        'spielprofilGuest',
        'spielprofilContacts',
        'spielprofilSkipContacts',
        'spielprofilSend',
        'spielprofilVerify',
        'spielprofilResend',
        'spielprofilChangeNumber',
        'spielprofilLoginGoogle',
        'spielprofilLoginApple',
        'spielprofilLoginFacebook',
      ]) {
        verify(strings[key] as String);
      }
      for (final name in ['Taego', 'Joy']) {
        verify(
          (strings['onboardingJourneyStartWith'] as String).replaceAll(
            '{name}',
            name,
          ),
        );
      }
      verify(strings['btnClose'], compact: true);
      verify(strings['spielprofilLogin'], compact: true);
      verify(strings['onboardingV2Next'], gold: true);
      verify(strings['spielprofilNext'], gold: true);
    }
  });

  testWidgets(
    'a bronze CTA displays the complete PNG with one accessible label',
    (tester) async {
      const label = 'Mit Facebook registrieren';
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: SizedBox(width: 350, child: SoriCtaFace(label: label)),
          ),
        ),
      );
      await settleEinleitungCaptureAssets(tester);
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        'assets/illustrations/cta_images/mit-facebook-registrieren.png',
      );
      expect(find.text(label), findsNothing);
      expect(find.bySemanticsLabel(label), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('system font enlargement keeps the whole action readable', (
    tester,
  ) async {
    await tester.runAsync(loadEinleitungFonts);
    const label = 'Ohne Synchronisierung weiter';
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: const Center(
            child: SizedBox(width: 240, child: SoriCtaFace(label: label)),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.text(label)).height, greaterThan(58));
    expect(find.bySemanticsLabel(label), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
