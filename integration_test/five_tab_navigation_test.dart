import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ko_lernen_app/main.dart';
import 'package:ko_lernen_app/services/locale_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a returning guest navigates the five approved destinations', (
    tester,
  ) async {
    // The test owns its preferences. Points, course progress and claims start empty.
    SharedPreferences.setMockInitialValues({
      'kl_consent_accepted': true,
      'kl_onboarding_completed': true,
      'kl_tut_home_tour': true,
      'kl_locale': 'de',
    });
    Storage.resetForTesting();
    await Storage.init();
    await setLocale(const Locale('de'));
    await tester.pumpWidget(
      const KoLernenApp(splashDisplayDuration: Duration.zero),
    );

    Future<Finder> waitFor(String key) async {
      final result = find.byKey(ValueKey(key));
      for (var i = 0; i < 160; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (result.hitTestable().evaluate().isNotEmpty) return result;
      }
      fail('The real route did not expose $key.');
    }

    Future<void> tap(String key) async {
      await tester.tap(await waitFor(key));
      await tester.pump(const Duration(milliseconds: 400));
    }

    final capture = const bool.fromEnvironment('CAPTURE_FIVE_TABS');
    var converted = false;
    Future<void> verify(String action, int tab, String name) async {
      await waitFor('five-tab-action-$action');
      expect(
        tester.widget<FiveTabArtwork>(find.byType(FiveTabArtwork)).tabIndex,
        tab,
      );
      if (capture) {
        if (!converted &&
            !kIsWeb &&
            defaultTargetPlatform == TargetPlatform.android) {
          await binding.convertFlutterSurfaceToImage();
          converted = true;
        }
        // Android may still be decoding the newly entered book's large layers
        // after its touch targets mount, especially on the first cold launch.
        await tester.pump(const Duration(milliseconds: 900));
        for (var frame = 0; frame < 100; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
          if (frame >= 2 &&
              PaintingBinding.instance.imageCache.pendingImageCount == 0) {
            break;
          }
        }
        expect(PaintingBinding.instance.imageCache.pendingImageCount, 0);
        final bytes = await binding.takeScreenshot(name);
        expect(bytes, isNotEmpty);
        if (const bool.fromEnvironment('CAPTURE_TO_DEVICE') &&
            defaultTargetPlatform == TargetPlatform.android) {
          final cache = await getTemporaryDirectory();
          final file = File('${cache.path}/five-tab-review/$name.png');
          await file.create(recursive: true);
          await file.writeAsBytes(bytes, flush: true);
          // Avoid sending ten full-resolution PNGs in one driver response.
          binding.reportData?.remove('screenshots');
        }
      }
    }

    await verify('settings', 0, '01-heute');
    await tap('five-tab-nav-1');
    await verify('nextBook', 1, '02-lernen');
    await tap('five-tab-action-nextBook');
    await verify('previousBook', 1, '03-lernen-second');
    await tap('five-tab-nav-2');
    await verify('ownWords', 2, '04-spiele');
    await tap('five-tab-action-ownWords');
    await verify('gameBack', 2, '05-spiele-second');
    await tap('five-tab-nav-3');
    await verify('hanokBook', 3, '06-hanok');
    await tap('five-tab-action-sectionGye');
    await verify('gyeSolo', 3, '07-gye');
    await tap('five-tab-action-sectionDancheong');
    await verify('dancheongPatterns', 3, '08-dancheong');
    await tap('five-tab-nav-4');
    await verify('dailyQuests', 4, '09-belohnungen');
    await tap('five-tab-nav-0');
    await verify('settings', 0, '10-heute-return');
    expect(tester.takeException(), isNull);
  });
}
