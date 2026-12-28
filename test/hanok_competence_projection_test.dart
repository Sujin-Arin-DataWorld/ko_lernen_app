import 'package:flutter_test/flutter_test.dart';

import 'package:ko_lernen_app/models/course_mastery.dart';
import 'package:ko_lernen_app/models/curriculum.dart';
import 'package:ko_lernen_app/models/hanok_competence.dart';
import 'package:ko_lernen_app/models/hanok_stage.dart';
import 'package:ko_lernen_app/models/ildu_construction_art.dart';
import 'package:ko_lernen_app/services/curriculum_catalog.dart';
import 'package:ko_lernen_app/services/hanok_competence_projection_service.dart';

const _text = CurriculumText(ko: '장면', de: 'Szene', en: 'Scene');

CourseUnit _unit(String id, String level, int order) =>
    CourseUnit(id: id, level: level, order: order, title: _text, canDo: _text);

void main() {
  test(
    'honest read propagates corrupt progress while legacy API remains compatible',
    () async {
      Future<CurriculumCatalog> broken() async =>
          throw const FormatException('corrupt progress');
      await expectLater(
        HanokCompetenceProjectionService.readCurrent(catalogLoader: broken),
        throwsFormatException,
      );
      final legacy = await HanokCompetenceProjectionService.loadCurrent(
        catalogLoader: broken,
      );
      expect(legacy.completedUnitCount, 0);
    },
  );

  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'counts only completed known units, never bypasses or browse history',
    () {
      final units = [
        _unit('a1_01', 'a1', 1),
        _unit('a1_02', 'a1', 2),
        _unit('a1_03', 'a1', 3),
        _unit('a1_04', 'a1', 4),
      ];
      final projection = HanokCompetenceProjection.fromSnapshot(
        snapshot: CourseMasterySnapshot(
          completedUnitIds: const ['a1_01', 'unknown', 'a1_01'],
          bypassedPrerequisiteUnitIds: const ['a1_02'],
          scenarioCheckpoints: [
            ScenarioCheckpointEvidence(
              scenarioId: 'browse_only',
              score: 1,
              occurredAt: DateTime.utc(2026),
            ),
          ],
        ),
        courseUnits: units,
      );

      expect(projection.completedUnitCount, 1);
      expect(projection.totalUnitCount, 4);
      expect(projection.a1Ratio, .25);
      expect(projection.stage, HanokStage.foundation);
      expect(projection.sarangchaeConstructionStage, 1);
    },
  );

  test('course and workbook units count together, each id once', () {
    HanokCompetenceProjection project(Iterable<String> workbook) =>
        HanokCompetenceProjection.fromSnapshot(
          snapshot: CourseMasterySnapshot(
            completedUnitIds: const ['a1_01', 'a1_02'],
            bypassedPrerequisiteUnitIds: const ['a1_02'],
          ),
          courseUnits: [_unit('a1_01', 'a1', 1), _unit('a1_02', 'a1', 2)],
          workbookUnitIds: workbook,
        );
    final both = project(const [
      'L00.U01',
      'L00.U01',
      'L01.U02',
      'L01.G',
      'a1_01',
      'legacy-unit',
    ]);
    expect(both.workbookUnitIds, {'L00.U01', 'L01.U02'});
    expect(both.completedUnitCount, 1);
    expect(both.constructionUnitCount, 3);
    expect(both.sarangchaeConstructionStage, 3);
    expect(both.courseConstructionStage, 1);
    expect(both.a1Ratio, project(const []).a1Ratio);
    expect(both.b2ConstructionStage, 0);
    expect(
      project([
        for (var i = 1; i <= 20; i++) 'L01.U${i.toString().padLeft(2, '0')}',
      ]).sarangchaeConstructionStage,
      16,
    );
  });

  test('units beyond the Sarangchae raise the estate only when it is on', () {
    int estate(int units, {bool on = true}) =>
        HanokCompetenceProjection.fromSnapshot(
          snapshot: CourseMasterySnapshot(
            completedUnitIds: [for (var i = 1; i <= units; i++) 'a1_$i'],
          ),
          courseUnits: [for (var i = 1; i <= 40; i++) _unit('a1_$i', 'a1', i)],
          buildsEstate: on,
        ).estateConstructionStage;
    expect(
      [for (final units in const [0, 16, 17, 24, 25, 40]) estate(units)],
      [0, 0, 1, 8, 9, 20],
    );
    expect(estate(40, on: false), 0);
  });

  test('Sarangchae projection clamps at 16 and ignores replay or bypass', () {
    final units = [
      for (var index = 1; index <= 20; index++) _unit('a1_$index', 'a1', index),
    ];
    final projection = HanokCompetenceProjection.fromSnapshot(
      snapshot: CourseMasterySnapshot(
        completedUnitIds: [
          for (var index = 1; index <= 20; index++) 'a1_$index',
          'a1_01',
          'unknown',
        ],
        bypassedPrerequisiteUnitIds: const ['a1_19', 'a1_20'],
      ),
      courseUnits: units,
    );

    expect(projection.completedUnitCount, 18);
    expect(projection.sarangchaeConstructionStage, 16);
    expect(projection.estateConstructionStage, projection.buildsEstate ? 2 : 0);
    expect(
      const HanokCompetenceProjection.empty().sarangchaeConstructionStage,
      0,
    );
  });

  test(
    'B2 projection uses the verified catalog fraction and ignores bypass',
    () {
      final units = [
        for (var index = 1; index <= 6; index++)
          _unit('b2_$index', 'b2', index),
      ];
      for (final expected in const [0, 5, 11, 17, 22, 28, 34]) {
        final completed = switch (expected) {
          0 => 0,
          5 => 1,
          11 => 2,
          17 => 3,
          22 => 4,
          28 => 5,
          _ => 6,
        };
        final projection = HanokCompetenceProjection.fromSnapshot(
          snapshot: CourseMasterySnapshot(
            completedUnitIds: [
              for (var index = 1; index <= completed; index++) 'b2_$index',
              if (completed > 0) 'b2_1',
            ],
          ),
          courseUnits: units,
        );
        expect(projection.b2ConstructionStage, expected);
      }

      final bypassed = HanokCompetenceProjection.fromSnapshot(
        snapshot: const CourseMasterySnapshot(
          completedUnitIds: ['b2_1'],
          bypassedPrerequisiteUnitIds: ['b2_1'],
        ),
        courseUnits: units,
      );
      expect(bypassed.b2Ratio, 0);
      expect(bypassed.b2ConstructionStage, 0);
      expect(ilduB2ConstructionStageForRatio(double.nan), 0);
    },
  );

  test('a completed course path raises structure from competence alone', () {
    final units = [
      for (var index = 1; index <= 4; index++) _unit('a1_$index', 'a1', index),
      for (var index = 1; index <= 4; index++) _unit('a2_$index', 'a2', index),
    ];
    final competence = HanokCompetenceProjection.fromSnapshot(
      snapshot: const CourseMasterySnapshot(
        completedUnitIds: ['a1_1', 'a1_2', 'a1_3', 'a1_4', 'a2_1'],
      ),
      courseUnits: units,
    );
    expect(competence.stage, HanokStage.tileRoofPartial);
  });

  test('never pools partial course levels into a new structure', () {
    final competence = HanokCompetenceProjection.fromSnapshot(
      snapshot: const CourseMasterySnapshot(completedUnitIds: ['a2_01']),
      courseUnits: [_unit('a1_01', 'a1', 1), _unit('a2_01', 'a2', 1)],
    );
    expect(competence.stage, HanokStage.empty);
  });

  test('a complete course path reaches the matching competence stage', () {
    final units = [
      _unit('a1_01', 'a1', 1),
      _unit('a2_01', 'a2', 1),
      for (var index = 1; index <= 4; index++) _unit('b1_$index', 'b1', index),
    ];
    final competence = HanokCompetenceProjection.fromSnapshot(
      snapshot: const CourseMasterySnapshot(
        completedUnitIds: ['a1_01', 'a2_01', 'b1_1'],
      ),
      courseUnits: units,
    );
    expect(competence.stage, HanokStage.gate);
  });

  test('loadCurrent ignores pack progress and placement bypasses', () async {
    final fixtureCatalog = await CurriculumCatalog.load();
    final unit = fixtureCatalog.courseUnits.firstWhere(
      (candidate) => candidate.level == 'a1',
    );
    final result = await HanokCompetenceProjectionService.loadCurrent(
      catalogLoader: () async => fixtureCatalog,
      snapshotReader: (_) => CourseMasterySnapshot(
        completedUnitIds: [unit.id],
        bypassedPrerequisiteUnitIds: [unit.id],
      ),
    );

    expect(result.completedUnitCount, 0);
    expect(result.stage, HanokStage.empty);
  });
}
