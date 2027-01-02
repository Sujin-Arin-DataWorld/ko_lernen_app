import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_journey.dart';
import 'package:ko_lernen_app/models/hanok_estate.dart';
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

/// Highest finished season stage a scene reveals; a material lies on the stage
/// before it.
int revealed(String name) {
  const first = HanokRuinJourney.stageCount;
  for (final (prefix, building) in const [
    ('changgo_', HanokEstateBuilding.changgo),
    ('jungmun_', HanokEstateBuilding.jungmunganchae),
    ('arae_', HanokEstateBuilding.araechae),
    ('privy_', HanokEstateBuilding.southPrivy),
    ('anchae_', HanokEstateBuilding.anchae),
    ('store_', HanokEstateBuilding.anchaeStore),
  ]) {
    if (!name.startsWith(prefix)) {
      continue;
    }
    final rest = name.substring(prefix.length);
    final number = int.parse(rest.substring(1));
    return building.offset +
        switch (rest[0]) {
          'c' => number,
          'k' => number - 1,
          // The memory comes in the middle of the lower house.
          'g' when building == HanokEstateBuilding.araechae => 6,
          // So does the sunny one of the main house; it shows the old house.
          'g' when building == HanokEstateBuilding.anchae => 7,
          'e' || 'g' => building.stageCount,
          _ => 0,
        };
  }
  return switch (name[0]) {
    's' => int.parse(name.substring(1)),
    'p' => int.parse(name.substring(1)) - 1,
    'w' => first,
    _ => 0,
  };
}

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
    final last = HanokEstate.readySeasonStage;
    for (var owned = 0; owned <= last; owned++) {
      for (var eligible = owned; eligible <= last; eligible++) {
        for (final showResult in [false, true]) {
          for (final steps in [
            const <HanokRuinStep>[],
            HanokRuinStep.beginning,
            [...HanokRuinStep.beginning, ...HanokRuinSite.sarangchae.wall],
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
            // Pictures can be missing in a row; every earlier one is safe.
            var fallback = HanokRuinArt.fallback(now.picture);
            for (var depth = 0; fallback != null; depth++) {
              expect(depth, lessThan(HanokRuinArt.names.length));
              expect(revealed(fallback), lessThanOrEqualTo(owned));
              fallback = HanokRuinArt.fallback(fallback);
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
      final now = journey(
        steps: done,
        owned: 16,
        eligible: 16,
        showResult: true,
      );
      pictures.add(now.picture);
      final next = now.nextStep;
      if (next == null) {
        break;
      }
      done.add(next);
    }
    expect(pictures, ['s16', 'w1', 'w2', 'w3']);
    expect(done, HanokRuinSite.sarangchae.wall);
    expect(journey(steps: done, owned: 16, eligible: 16).picture, 'changgo_n0');
  });

  /// Plays one site to its end and returns every phase with its picture.
  List<String> play(HanokRuinSite site, List<HanokRuinStep> done) {
    final seen = <String>[];
    var owned = site.building.offset;
    var showResult = false;
    while (true) {
      final now = journey(
        steps: done,
        owned: owned,
        eligible: HanokEstate.readySeasonStage,
        showResult: showResult,
      );
      if (now.site != site) {
        break;
      }
      seen.add('${now.phase.name}:${now.picture}');
      if (now.phase == HanokRuinPhase.material) {
        owned++;
        showResult = true;
      } else if (now.nextStep case final step?) {
        done.add(step);
        // The last free step keeps its view until the learner moves on.
        showResult =
            now.complete &&
            (step == site.wall.lastOrNull ||
                step == HanokRuinStep.jungmunRest ||
                step == HanokRuinStep.araeRest ||
                step == HanokRuinStep.privyRest ||
                step == HanokRuinStep.anchaeName ||
                step == HanokRuinStep.storeWonder);
      } else if (showResult) {
        showResult = false;
        if (now.phase != HanokRuinPhase.result) {
          final after = journey(
            steps: done,
            owned: owned,
            eligible: HanokEstate.readySeasonStage,
          );
          expect(after.site == site, !now.hasNextSite);
          break;
        }
      } else {
        break;
      }
    }
    return seen;
  }

  test('the storehouse follows the wall in one fixed order', () {
    final done = [...HanokRuinSite.sarangchae.wall];
    expect(play(HanokRuinSite.changgo, done), [
      'clearing:changgo_n0',
      'clearing:changgo_n1',
      'clearing:changgo_n2',
      'moment:changgo_n3',
      for (var stage = 1; stage <= 8; stage++) ...[
        'material:changgo_k0$stage',
        'result:changgo_c0$stage',
        if (stage == 4 || stage == 8) 'moment:changgo_c0$stage',
      ],
      'wall:changgo_e1',
      'wall:changgo_e2',
      'wall:changgo_e4',
    ]);
    expect(done.toSet(), {
      ...HanokRuinSite.sarangchae.wall,
      for (final step in HanokRuinStep.values)
        if (step.id.startsWith('changgo_')) step,
    });
  });

  test('the middle gate has moments but no wall', () {
    final done = [...HanokRuinSite.changgo.wall, HanokRuinStep.changgoPouch];
    String two(int number) => number.toString().padLeft(2, '0');
    expect(play(HanokRuinSite.jungmunganchae, done), [
      'clearing:jungmun_n0',
      'clearing:jungmun_n1',
      'clearing:jungmun_n2',
      for (var stage = 1; stage <= 12; stage++) ...[
        'material:jungmun_k${two(stage)}',
        'result:jungmun_c${two(stage)}',
        if (stage == 1 || stage == 6) 'moment:jungmun_c${two(stage)}',
      ],
      'moment:jungmun_g1',
      'moment:jungmun_g2',
      'moment:jungmun_c12',
      'finished:jungmun_c12',
    ]);
    expect(
      done.where((step) => step.id.startsWith('jungmun_')).toSet(),
      hasLength(8),
    );
  });

  test('the lower house opens a memory while it is being built', () {
    final done = [
      HanokRuinStep.jungmunAsk,
      HanokRuinStep.jungmunMemory,
      HanokRuinStep.jungmunRest,
    ];
    String two(int number) => number.toString().padLeft(2, '0');
    expect(play(HanokRuinSite.araechae, done), [
      'clearing:arae_n0',
      'clearing:arae_n0',
      for (var stage = 1; stage <= 12; stage++) ...[
        'material:arae_k${two(stage)}',
        'result:arae_c${two(stage)}',
        if (stage == 1) 'moment:arae_c01',
        if (stage == 6) 'moment:arae_g1',
      ],
      'moment:arae_c12',
      'moment:arae_c12',
      'finished:arae_c12',
    ]);
    expect(
      done.where((step) => step.id.startsWith('arae_')).toSet(),
      hasLength(6),
    );
    expect(HanokRuinArt.fallback('arae_g1'), 'arae_c06');
  });

  test('the privy keeps one view from the weeds to the last joke', () {
    final done = [HanokRuinStep.araeTalk, HanokRuinStep.araeRest];
    expect(play(HanokRuinSite.southPrivy, done), [
      'clearing:privy_n0',
      'clearing:privy_n0',
      for (var stage = 1; stage <= 9; stage++) ...[
        'material:privy_k0$stage',
        'result:privy_c0$stage',
        if (stage == 1 || stage == 5) 'moment:privy_c0$stage',
      ],
      'moment:privy_c09',
      'moment:privy_c09',
      'finished:privy_c09',
    ]);
    expect(
      done.where((step) => step.id.startsWith('privy_')).toSet(),
      hasLength(6),
    );
  });

  test('the main house keeps one view apart from its memory', () {
    final done = [HanokRuinStep.privyKnock, HanokRuinStep.privyRest];
    String two(int stage) => '$stage'.padLeft(2, '0');
    expect(play(HanokRuinSite.anchae, done), [
      'clearing:anchae_n0',
      'clearing:anchae_n0',
      for (var stage = 1; stage <= 14; stage++) ...[
        'material:anchae_k${two(stage)}',
        'result:anchae_c${two(stage)}',
        if (stage == 1) 'moment:anchae_c01',
        if (stage == 7) ...['moment:anchae_g1', 'moment:anchae_c07'],
      ],
      'moment:anchae_g1',
      'moment:anchae_c14',
      'finished:anchae_c14',
    ]);
    expect(
      done.where((step) => step.id.startsWith('anchae_')).toSet(),
      hasLength(7),
    );
    expect(HanokRuinArt.fallback('anchae_g1'), 'anchae_c07');
  });

  test('the store of the main house keeps one view from start to end', () {
    final done = [HanokRuinStep.anchaeFamily, HanokRuinStep.anchaeName];
    String two(int stage) => '$stage'.padLeft(2, '0');
    expect(play(HanokRuinSite.anchaeStore, done), [
      'clearing:store_n0',
      for (var stage = 1; stage <= 11; stage++) ...[
        'material:store_k${two(stage)}',
        'result:store_c${two(stage)}',
        if (stage == 1 || stage == 6) 'moment:store_c${two(stage)}',
      ],
      'moment:store_c11',
      'moment:store_c11',
      'finished:store_c11',
    ]);
    expect(
      done.where((step) => step.id.startsWith('store_')).toSet(),
      hasLength(5),
    );
  });

  test('a plot opens only after the wall and moments before it', () {
    final wall = [...HanokRuinSite.changgo.wall];
    expect(journey(steps: wall, owned: 24).site, HanokRuinSite.changgo);
    expect(
      journey(steps: [...wall, HanokRuinStep.changgoPouch], owned: 24).picture,
      'jungmun_n0',
    );
  });

  test('the cleared plot waits for a unit without showing a material', () {
    final now = journey(
      steps: [
        ...HanokRuinSite.sarangchae.wall,
        for (final (step, _) in HanokRuinSite.changgo.clearing) step,
      ],
      owned: 16,
      eligible: 16,
    );
    expect(now.phase, HanokRuinPhase.firstLesson);
    expect(now.picture, 'changgo_n3');
    expect(now.nextStep, isNull);
  });

  test('stages from another device never lead back to the clearing', () {
    for (var owned = 17; owned < HanokEstate.readySeasonStage; owned++) {
      final now = journey(owned: owned, eligible: owned, showResult: true);
      expect(
        now.site,
        switch (owned) {
          <= 24 => HanokRuinSite.changgo,
          <= 36 => HanokRuinSite.jungmunganchae,
          <= 48 => HanokRuinSite.araechae,
          <= 57 => HanokRuinSite.southPrivy,
          <= 71 => HanokRuinSite.anchae,
          _ => HanokRuinSite.anchaeStore,
        },
      );
      expect(now.phase, HanokRuinPhase.result);
      expect(now.picture, HanokRuinArt.result(owned));
    }
  });

  test('the ledger and the tab ask for the same free work', () {
    for (final site in HanokRuinSite.values.skip(1)) {
      expect(site.building.requiredSteps, {
        for (final step in HanokRuinSite.values[site.index - 1].wall) step.id,
        for (final (step, _) in site.clearing) step.id,
      });
    }
  });

  test('the season table adds up to 128 stages', () {
    var offset = 0;
    for (final building in HanokEstateBuilding.values) {
      expect(building.offset, offset);
      expect(HanokEstate.at(offset + 1), (building, 1));
      offset += building.stageCount;
      expect(HanokEstate.at(offset), (building, building.stageCount));
    }
    expect(offset, 128);
    expect(HanokEstate.stageCount, 112);
    expect(HanokEstate.readyStage, 66);
    expect(HanokRuinSite.values.last.building, HanokEstate.readyBuilding);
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
      'changgo_vines',
      'changgo_stones',
      'changgo_ground',
      'changgo_signs',
      'changgo_box_memory',
      'changgo_pouch',
      'changgo_wall_1',
      'changgo_wall_2',
      'jungmun_tiles',
      'jungmun_branches',
      'jungmun_path',
      'jungmun_name_tags',
      'jungmun_gatekeeper',
      'jungmun_ask',
      'jungmun_memory',
      'jungmun_rest',
      'arae_well',
      'arae_grass',
      'arae_schedule',
      'arae_memory',
      'arae_talk',
      'arae_rest',
      'privy_hurry',
      'privy_grass',
      'privy_boast',
      'privy_advice',
      'privy_knock',
      'privy_rest',
      'anchae_hello',
      'anchae_grass',
      'anchae_laugh',
      'anchae_sun',
      'anchae_ask',
      'anchae_family',
      'anchae_name',
      'store_grass',
      'store_knot',
      'store_seeds',
      'store_bloom',
      'store_wonder',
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
