import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/hanok_building/hanok_building_stage.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations_de.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations_en.dart';
import 'package:ko_lernen_app/models/course_mastery.dart';
import 'package:ko_lernen_app/models/curriculum.dart';
import 'package:ko_lernen_app/models/hanok_competence.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/services/mission_recommender.dart';

const _text = CurriculumText(ko: '단원', de: 'Einheit', en: 'Unit');

CourseUnit _unit(int order, {String level = 'a1'}) => CourseUnit(
  id: '${level}_$order',
  level: level,
  order: order,
  title: _text,
  canDo: _text,
);

CoursePick _pick({String level = 'a1'}) => CoursePick(
  unit: _unit(99, level: level),
  missionNumber: 1,
  totalMissions: 20,
  fraction: 0,
  started: false,
);

HanokCompetenceProjection _competence(
  int completed, {
  bool buildsEstate = true,
}) => HanokCompetenceProjection.fromSnapshot(
  snapshot: CourseMasterySnapshot(
    completedUnitIds: [for (var i = 1; i <= completed; i++) 'a1_$i'],
  ),
  courseUnits: [for (var i = 1; i <= 96; i++) _unit(i)],
  buildsEstate: buildsEstate,
);

RewardReceipt _receipt(List<String> claims) => RewardReceipt(
  activityId: 'course',
  receiptId: 'test',
  items: [
    for (final claim in claims)
      RewardReceiptItem(
        kind: SoriRewardKind.yeopjeon,
        identity: claim,
        amount: 40,
        label: const SoriLocalizedCopy(de: 'Yeopjeon', en: 'Yeopjeon'),
      ),
  ],
);

void main() {
  test('n completed units announce stage n + 1, with its own sentence', () {
    for (final t in [AppL10nDe(), AppL10nEn()]) {
      final lines = <String>{};
      for (var completed = 0; completed < 82; completed++) {
        final stage = hanokStageFromLesson(
          pick: _pick(),
          competence: _competence(completed),
          wallet: null,
          enabled: true,
        );
        expect(stage, completed + 1);
        final line = hanokBuildingLineText(t, stage)!;
        expect(line, endsWith('.'));
        lines.add(line);
      }
      expect(lines, hasLength(82));
    }
  });

  test('sentences follow the stage catalog', () {
    final t = AppL10nDe();
    final stages =
        (jsonDecode(
                  File(
                    'assets/data/sarangchae_construction_v3.json',
                  ).readAsStringSync(),
                )
                as Map<String, dynamic>)['stages']
            as List;
    const words = {
      '초석': 'Fundamentsteine',
      '기둥': 'Holzstützen',
      '보': 'Balken',
      '상량': 'Firstbalken',
      '서까래': 'Dachsparren',
      '보토': 'Erdschicht',
      '기와': 'Ziegeln',
      '흙벽': 'Lehmwände',
      '온돌': 'Fußbodenheizung',
      '창호': 'Türen und Fenster',
      '사랑채': 'Sarangchae',
    };
    for (final stage in stages.cast<Map<String, dynamic>>()) {
      final word = words[stage['term']];
      if (word != null) {
        expect(
          hanokBuildingLineText(t, stage['sequence'] as int),
          contains(word),
        );
      }
    }
  });

  test('no line when the flag is off', () {
    expect(
      hanokStageFromLesson(
        pick: _pick(),
        competence: _competence(3),
        wallet: null,
        enabled: false,
      ),
      isNull,
    );
    expect(
      hanokStageUnlockedBy(_receipt(['milestone:s:3']), enabled: false),
      isNull,
    );
  });

  test('no line when the lesson cannot bring a stage', () {
    int? stage(
      MissionPick? pick, {
      int completed = 3,
      YeopjeonWallet? wallet,
      bool walletUnavailable = false,
      bool buildsEstate = true,
    }) => hanokStageFromLesson(
      pick: pick,
      competence: _competence(completed, buildsEstate: buildsEstate),
      wallet: wallet,
      walletUnavailable: walletUnavailable,
      enabled: true,
    );

    expect(stage(_pick()), 4);
    expect(stage(null), isNull);
    expect(stage(const ReviewPick(dueCount: 4)), isNull);
    const checkpoint = WorkbookPick(
      id: 'L01.G',
      title: _text,
      checkpoint: true,
      started: true,
    );
    expect(stage(checkpoint), isNull, reason: 'it pays a gift, not a stage');
    expect(stage(_pick(level: 'c1')), isNull);
    expect(stage(_pick(), completed: 16), 17);
    expect(stage(_pick(), completed: 16, buildsEstate: false), isNull);
    expect(stage(_pick(), completed: 82), isNull);
    expect(stage(_pick(), walletUnavailable: true), isNull);
    expect(
      stage(
        _pick(),
        wallet: YeopjeonWallet.grandfather(sarangchaeStage: 16, b2Stage: 5),
      ),
      isNull,
    );
    expect(
      hanokStageFromLesson(
        pick: _pick(),
        competence: const HanokCompetenceProjection.empty(),
        wallet: null,
        enabled: true,
      ),
      isNull,
    );
    expect(hanokBuildingLineText(AppL10nDe(), null), isNull);
    expect(hanokBuildingLineText(AppL10nDe(), 83), isNull);
  });

  test('only a new season claim starts a building moment', () {
    int? stage(List<String> claims) =>
        hanokStageUnlockedBy(_receipt(claims), enabled: true);
    expect(stage(['daily:2026-12-26:first', 'milestone:s:8']), 8);
    expect(stage(['milestone:s:10', 'milestone:s:9']), 10);
    expect(stage(['daily:2026-12-26:first']), isNull);
    expect(stage(['milestone:b:2']), isNull);
    expect(stage(['milestone:s:16', 'milestone:e:1']), 17);
    expect(stage(['milestone:e:8']), 24);
    expect(stage(['milestone:e:20']), 36);
    expect(stage(['milestone:e:41']), 57);
    expect(stage(['milestone:e:55']), 71);
    expect(stage(['milestone:e:66']), 82);
    expect(
      stage(['milestone:s:17', 'milestone:s:x', 'milestone:e:67']),
      isNull,
    );
    expect(hanokStageUnlockedBy(null, enabled: true), isNull);
  });

  test('a workbook unit announces its stage once', () {
    const pick = WorkbookPick(
      id: 'L01.U03',
      title: _text,
      checkpoint: false,
      started: false,
    );
    HanokCompetenceProjection competence(Iterable<String> workbook) =>
        HanokCompetenceProjection.fromSnapshot(
          snapshot: CourseMasterySnapshot(completedUnitIds: const ['a1_1']),
          courseUnits: [for (var i = 1; i <= 20; i++) _unit(i)],
          workbookUnitIds: workbook,
        );
    int? stage(Iterable<String> workbook, {YeopjeonWallet? wallet}) =>
        hanokStageFromLesson(
          pick: pick,
          competence: competence(workbook),
          wallet: wallet,
          enabled: true,
        );
    expect(stage(const ['L01.U01', 'L01.U02']), 4);
    expect(
      stage(const ['L01.U01', 'L01.U03']),
      isNull,
      reason: 'already completed on another device',
    );
    expect(
      stage(
        const [],
        wallet: YeopjeonWallet.grandfather(sarangchaeStage: 5, b2Stage: 0),
      ),
      isNull,
    );
  });

  test('every stage has its ground, also where a building begins', () {
    expect(hanokStageGroundPath(1), endsWith('/m3.webp'));
    expect(hanokStageGroundPath(16), endsWith('/s15.webp'));
    expect(hanokStageGroundPath(17), endsWith('/changgo_n3.webp'));
    expect(hanokStageGroundPath(18), endsWith('/changgo_c01.webp'));
    expect(hanokStageGroundPath(25), endsWith('/jungmun_n3.webp'));
    expect(hanokStageGroundPath(26), endsWith('/jungmun_c01.webp'));
    expect(hanokStageGroundPath(37), endsWith('/arae_n3.webp'));
    expect(hanokStageGroundPath(38), endsWith('/arae_c01.webp'));
    expect(hanokStageGroundPath(49), endsWith('/privy_n3.webp'));
    expect(hanokStageGroundPath(50), endsWith('/privy_c01.webp'));
    expect(hanokStageGroundPath(58), endsWith('/anchae_n3.webp'));
    expect(hanokStageGroundPath(59), endsWith('/anchae_c01.webp'));
    expect(hanokStageGroundPath(72), endsWith('/store_n3.webp'));
    expect(hanokStageGroundPath(73), endsWith('/store_c01.webp'));
    for (var stage = 1; stage <= 82; stage++) {
      final path = hanokStageGroundPath(stage);
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });

  test('the moment shows only the next unpaid material, after the yard', () {
    const yard = ['gate', 'book', 'stones', 'weeds', 'yard'];
    int? moment(
      int owned,
      int eligible,
      int unlocked, [
      List<String> steps = const [],
    ]) => hanokMomentStage(
      unlocked: unlocked,
      wallet: YeopjeonWallet(
        balance: 40 * (eligible - owned),
        sarangchaeEligibleStage: eligible,
        b2EligibleStage: 0,
        sarangchaeOwnedStage: owned,
        b2OwnedStage: 0,
        grandfatheredSarangchaeStage: owned,
        grandfatheredB2Stage: 0,
        claims: {
          for (var stage = owned + 1; stage <= eligible; stage++)
            'milestone:s:$stage': 40,
        },
        completedSourceIds: const {},
        reviewedSourceIds: const {},
      ),
      steps: steps,
    );
    expect(moment(0, 1, 1), isNull);
    expect(moment(0, 1, 1, yard.sublist(0, 4)), isNull);
    expect(moment(0, 1, 1, yard), 1);
    expect(moment(4, 5, 5), 5);
    expect(moment(2, 5, 5), 3, reason: 'never a state between unpaid stages');
    expect(moment(5, 5, 5), isNull);
    expect(
      hanokMomentStage(unlocked: 1, wallet: null, steps: yard),
      isNull,
    );
    final storehouse = YeopjeonWallet.grandfather(
      sarangchaeStage: 16,
      b2Stage: 0,
    ).copyWith(
      balance: 40,
      estateEligibleStage: 1,
      claims: const {'milestone:e:1': 40},
    );
    final site = [
      'wall_1',
      'wall_2',
      'wall_3',
      'changgo_vines',
      'changgo_stones',
      'changgo_ground',
      'changgo_signs',
    ];
    int? first(List<String> steps) =>
        hanokMomentStage(unlocked: 17, wallet: storehouse, steps: steps);
    expect(first(yard), isNull);
    expect(first(site.sublist(0, 5)), isNull);
    expect(first(site), 17);
    for (var stage = 1; stage <= 82; stage++) {
      expect(File(hanokMaterialPicturePath(stage)).existsSync(), isTrue);
    }
  });

  test('nothing in the feature can pay, advance or record', () {
    for (final file in Directory(
      'lib/features/hanok_building',
    ).listSync().whereType<File>()) {
      final imports = file
          .readAsLinesSync()
          .where((line) => line.startsWith('import '))
          .join('\n');
      for (final forbidden in [
        'yeopjeon_service',
        'course_progress_service',
        'storage_service',
        'pronunciation_recorder',
        'package:record',
      ]) {
        expect(imports, isNot(contains(forbidden)), reason: file.path);
      }
    }
  });
}
