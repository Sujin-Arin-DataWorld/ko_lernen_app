import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show CachingAssetBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/data/milestone.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/feedback_completion.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/sound_service.dart';
import 'package:ko_lernen_app/widgets/sori/level_seal_art.dart';
import 'package:ko_lernen_app/widgets/sori/level_seal_celebration.dart';
import 'package:ko_lernen_app/widgets/sori/milestone_celebration.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SealBundle extends CachingAssetBundle {
  final paths = <String>{};

  @override
  Future<ByteData> load(String key) {
    paths.add(key);
    return SynchronousFuture(ByteData.sublistView(File(key).readAsBytesSync()));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    paths.add(key);
    return SynchronousFuture(File(key).readAsStringSync());
  }
}

void main() {
  testWidgets('the two localized seals use every bundled illustration', (
    tester,
  ) async {
    final bundle = _SealBundle();
    await tester.runAsync(() async {
      for (final level in [5, 10]) {
        for (final lang in ['de', 'en']) {
          final art = await LevelSealArt.load(bundle, level, lang);
          art.dispose();
        }
      }
    });
    final files = Directory('assets/illustrations/milestones')
        .listSync()
        .whereType<File>();
    expect(
      bundle.paths,
      files.map((f) => f.path.replaceAll('\\', '/')).toSet(),
    );
  });

  for (final (level, reduce) in [(5, false), (10, true)]) {
    testWidgets(
      'level $level returns to the same route one second after the seal leaves',
      (tester) async {
        SoundService.playImpl = (_) {};
        addTearDown(SoundService.resetForTesting);
        final bundle = _SealBundle();
        SharedPreferences.setMockInitialValues({
          'kl_xp': level == 5 ? 438 : 967,
          'kl_reduced_motion': reduce,
        });
        Storage.resetForTesting();
        await Storage.init();
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) =>
                DefaultAssetBundle(bundle: bundle, child: child!),
            locale: Locale(reduce ? 'en' : 'de'),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  key: const Key('origin'),
                  onPressed: () {
                    showMilestoneCelebration(
                      context,
                      Milestone(MilestoneType.level, level),
                      feedbackContext: FeedbackCompletion.milestone(
                        milestoneId: 'level_$level',
                        milestoneType: 'level',
                        value: level,
                      ).context,
                    );
                  },
                  child: const Text('Heute'),
                ),
              ),
            ),
          ),
        );
        final origin = tester.element(find.byKey(const Key('origin')));
        await tester.tap(find.byKey(const Key('origin')));
        final scene = find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is LevelSealPainter,
        );
        // The bundled WebP atlases are decoded by the real engine; fake time
        // stands still until the first frame is painted.
        for (var i = 0; i < 100 && scene.evaluate().isEmpty; i++) {
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
        }
        expect(scene, findsOneWidget);
        await tester.pump();
        if (!reduce) {
          await tester.pump(const Duration(microseconds: 1183334));
          expect(
            (tester.widget<CustomPaint>(scene).painter! as LevelSealPainter)
                .frame,
            72,
          );
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.paused,
          );
          await tester.pump(const Duration(seconds: 3));
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pump();
        } else {
          expect(
            (tester.widget<CustomPaint>(scene).painter! as LevelSealPainter)
                .frame,
            246,
          );
        }
        await tester.pump(const Duration(milliseconds: 999));
        expect(find.byType(LevelSealCelebration), findsOneWidget);
        expect(ModalRoute.of(tester.element(scene))!.isCurrent, isTrue);
        expect(find.text(reduce ? '967 XP' : '438 XP'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 2));
        expect(ModalRoute.of(origin)!.isCurrent, isTrue);
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(LevelSealCelebration), findsNothing);
        expect(tester.element(find.byKey(const Key('origin'))), same(origin));
      },
    );
  }
}
