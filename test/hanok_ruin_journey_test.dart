import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_journey.dart';
import 'package:ko_lernen_app/services/cloud_sync.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

HanokRuinJourney journey({
  Iterable<HanokRuinStep> steps = const [],
  int owned = 0,
  int eligible = 0,
  int balance = 0,
  bool showResult = false,
}) => HanokRuinJourney(
  steps: {for (final step in steps) step.id},
  owned: owned,
  eligible: eligible,
  balance: balance,
  showResult: showResult,
);

/// Highest finished stage a scene reveals; a material lies on the stage before.
int revealed(String name) => switch (name[0]) {
  's' => int.parse(name.substring(1)),
  'p' => int.parse(name.substring(1)) - 1,
  'w' => HanokRuinJourney.stageCount,
  _ => 0,
};

Future<void> _initializeStorage([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  Storage.resetForTesting();
  await Storage.init();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the first visit follows one fixed order before any material', () {
    final done = <HanokRuinStep>[];
    final phases = <HanokRuinPhase>[];
    final pictures = <String>[];
    while (true) {
      final now = journey(steps: done, eligible: 1, balance: 40);
      phases.add(now.phase);
      pictures.add(now.picture);
      final next = now.nextStep;
      if (next == null) {
        break;
      }
      done.add(next);
    }
    expect(phases, [
      HanokRuinPhase.gate,
      HanokRuinPhase.desk,
      HanokRuinPhase.sortStones,
      HanokRuinPhase.cutWeeds,
      HanokRuinPhase.sweepYard,
      HanokRuinPhase.material,
    ]);
    expect(pictures, ['g0', 'm0', 'm0', 'm1', 'm2', 'p01']);
    expect(done, HanokRuinStep.beginning);
    expect(
      journey(steps: done).phase,
      HanokRuinPhase.firstLesson,
      reason: 'without an unlocked stage the yard leads to the lesson',
    );
  });

  test('a learner with built stages is never sent back to the beginning', () {
    for (var owned = 1; owned < HanokRuinJourney.stageCount; owned++) {
      expect(journey(owned: owned, eligible: owned).picture, _s(owned));
      expect(
        journey(owned: owned, eligible: owned + 1).phase,
        HanokRuinPhase.material,
      );
    }
  });

  test('no scene shows or falls back to a stage that is not built', () {
    for (var owned = 0; owned <= HanokRuinJourney.stageCount; owned++) {
      for (var eligible = owned; eligible <= 16; eligible++) {
        for (final showResult in [false, true]) {
          for (final steps in [
            const <HanokRuinStep>[],
            HanokRuinStep.beginning,
            HanokRuinStep.values,
          ]) {
            final now = journey(
              steps: steps,
              owned: owned,
              eligible: eligible,
              showResult: showResult,
            );
            expect(revealed(now.picture), lessThanOrEqualTo(owned));
            expect(HanokRuinArt.names, contains(now.picture));
            final fallback = HanokRuinArt.fallback(now.picture);
            if (fallback != null) {
              expect(revealed(fallback), lessThanOrEqualTo(owned));
            }
            final next = now.nextPicture;
            if (next != null) {
              expect(HanokRuinArt.names, contains(next));
            }
          }
        }
      }
    }
  });

  test('the wall starts only after stage 16 and has three steps', () {
    for (var owned = 0; owned < HanokRuinJourney.stageCount; owned++) {
      final now = journey(
        steps: HanokRuinStep.values,
        owned: owned,
        eligible: owned,
      );
      expect(now.phase, isNot(HanokRuinPhase.wall));
      expect(now.nextStep, isNull);
    }
    final done = <HanokRuinStep>[];
    final pictures = <String>[];
    while (true) {
      final now = journey(steps: done, owned: 16, eligible: 16);
      pictures.add(now.picture);
      final next = now.nextStep;
      if (next == null) {
        break;
      }
      done.add(next);
    }
    expect(pictures, ['s16', 'w1', 'w2', 'w3']);
    expect(done, HanokRuinStep.wall);
  });

  test('persisted step ids stay stable and unique', () {
    expect(HanokRuinStep.values.map((step) => step.id), [
      'gate',
      'book',
      'stones',
      'weeds',
      'yard',
      'wall_1',
      'wall_2',
      'wall_3',
    ]);
  });

  test('every scene is delivered with its reviewed bytes or pending', () {
    final manifest =
        jsonDecode(
              File('docs/assets/HANOK_RUIN_SCENES_20261227.json')
                  .readAsStringSync(),
            )
            as Map<String, dynamic>;
    final delivered = {
      for (final entry in manifest['assets'] as List)
        (entry as Map<String, dynamic>)['asset'] as String:
            entry['sha256'] as String,
    };
    final pending = (manifest['pending'] as List).cast<String>().toSet();
    expect({
      ...delivered.keys,
      for (final name in pending) 'assets/illustrations/hanok_ruin/$name',
    }, HanokRuinArt.names.map(HanokRuinArt.path).toSet());
    for (final entry in delivered.entries) {
      expect(
        sha256.convert(File(entry.key).readAsBytesSync()).toString(),
        entry.value,
        reason: entry.key,
      );
    }
    for (final name in pending) {
      expect(
        HanokRuinArt.fallback(name.replaceAll('.webp', '')),
        isNotNull,
        reason: '$name is missing and has no safe earlier state',
      );
    }
  });

  group('stored steps', () {
    test('are omitted while empty and otherwise travel with progress', () async {
      await _initializeStorage();
      var payload = await CloudSync.buildBackupPayload();
      expect(payload['progress'], isNot(contains('hanok_ruin_steps')));

      await Storage.addHanokRuinSteps(['gate', 'book']);
      await Storage.addHanokRuinSteps(['gate']);
      payload = await CloudSync.buildBackupPayload();
      expect((payload['progress'] as Map)['hanok_ruin_steps'], [
        'book',
        'gate',
      ]);
    });

    test('merge as a union and survive malformed cloud values', () async {
      await _initializeStorage({
        'kl_hanok_ruin_steps_v1': <String>['gate'],
      });
      await CloudSync.applyRestorePayload({
        'progress': {
          'hanok_ruin_steps': ['book', 'gate', 7, ''],
        },
      });
      expect(Storage.hanokRuinSteps, ['book', 'gate']);
      await CloudSync.applyRestorePayload({
        'progress': {'hanok_ruin_steps': 'gate'},
      });
      expect(Storage.hanokRuinSteps, ['book', 'gate']);
    });
  });
}

String _s(int stage) => HanokRuinArt.result(stage);
