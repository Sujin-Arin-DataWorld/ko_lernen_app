import 'package:flutter_test/flutter_test.dart';

import 'package:ko_lernen_app/models/curriculum.dart';
import 'package:ko_lernen_app/models/course_mastery.dart';
import 'package:ko_lernen_app/models/pack_progress.dart';
import 'package:ko_lernen_app/models/scenario.dart';
import 'package:ko_lernen_app/models/vocab_pack.dart';
import 'package:ko_lernen_app/services/mission_recommender.dart';
import 'package:ko_lernen_app/services/today_learning_snapshot.dart';

void main() {
  test('Today uses the selected A1 course level over a stale C2 mirror', () {
    expect(
      todayRecommendationLevel(placementLevelCode: 'a1', legacyLevelCode: 'c2'),
      LearnerLevel.a1,
    );
  });

  test('Today recommends A1 when the catalog also has C2 order one', () {
    const c2 = CourseUnit(
      id: 'c2_first',
      level: 'c2',
      order: 1,
      title: CurriculumText(ko: '고급', de: 'Fortgeschritten', en: 'Advanced'),
      canDo: CurriculumText(ko: '', de: '', en: ''),
    );
    const a1 = CourseUnit(
      id: 'a1_first',
      level: 'a1',
      order: 1,
      title: CurriculumText(ko: '시작', de: 'Anfang', en: 'Start'),
      canDo: CurriculumText(ko: '', de: '', en: ''),
    );
    final today = TodayLearningSnapshot.fromInputs(
      TodayLearningInputs(courseUnits: [c2, a1], userLevel: LearnerLevel.a1),
    );
    expect((today.pick as CoursePick).unit.id, 'a1_first');
  });

  const course = CourseUnit(
    id: 'a1_hello',
    level: 'a1',
    order: 1,
    title: CurriculumText(ko: '인사', de: 'Begrüßung', en: 'Greetings'),
    canDo: CurriculumText(ko: '인사해요', de: 'Ich grüße', en: 'I greet'),
  );
  const pack = VocabPack(id: 'a2_cafe', level: 'A2', words: []);
  const scenario = Scenario(
    id: 'at_cafe',
    level: LearnerLevel.a1,
    emoji: '☕',
    register: Register.polite,
    title: LocalizedText(ko: '카페에서', de: 'Im Café', en: 'At the cafe'),
    intro: LocalizedText(
      ko: '커피를 주문해요.',
      de: 'Du bestellst Kaffee.',
      en: 'You order coffee.',
    ),
    vocab: [],
    grammarIds: [],
    dialog: [],
    quests: [],
  );
  final node = (
    pack: pack,
    progress: const PackProgress(
      packId: 'a2_cafe',
      level: 'A2',
      status: PackStatus.inProgress,
      wordsLearned: 4,
      wordsTotal: 10,
      bossAccuracy: 0,
      attempts: 0,
      clearedAtIso: null,
    ),
  );

  test(
    'workbook priority keeps the exact started pack available to resume',
    () {
      final workbook = WorkbookPick(
        id: 'L01.U01',
        title: course.title,
        checkpoint: false,
        started: true,
      );
      final today = TodayLearningSnapshot.fromInputs(
        TodayLearningInputs(
          userLevel: LearnerLevel.a2,
          nowNode: node,
          dueCount: 3,
        ),
        workbook: workbook,
      );
      expect(today.destination?.route, '/course/study');
      expect(today.resumePackId, pack.id);
      expect(today.dueCount, 3);
      final fresh = TodayLearningSnapshot.fromInputs(
        TodayLearningInputs(
          userLevel: LearnerLevel.a2,
          nowNode: (
            pack: pack,
            progress: PackProgress.fresh(
              packId: pack.id,
              level: pack.level,
              wordsTotal: 10,
            ),
          ),
        ),
        workbook: workbook,
      );
      expect(fresh.resumePackId, isNull);
    },
  );

  test('uses the existing priority once for every today surface', () {
    const a2Course = CourseUnit(
      id: 'a2_hello',
      level: 'a2',
      order: 1,
      title: CurriculumText(ko: '인사', de: 'Begrüßung', en: 'Greetings'),
      canDo: CurriculumText(ko: '인사해요', de: 'Ich grüße', en: 'I greet'),
    );
    final snapshot = TodayLearningSnapshot.fromInputs(
      TodayLearningInputs(
        courseUnits: [a2Course],
        currentCourseUnitId: 'a2_hello',
        nowNode: node,
        dueCount: 12,
        scenarioCompleted: false,
        userLevel: LearnerLevel.a2,
      ),
      hardCount: 3,
    );

    expect(snapshot.pick, isA<CoursePick>());
    expect((snapshot.pick as CoursePick).unit.id, 'a2_hello');
    expect(
      snapshot.destination,
      const TodayLearningDestination(route: '/course/mission'),
    );
    expect(
      snapshot.presentationRevision,
      TodayLearningSnapshot.currentPresentationRevision,
    );
    expect(snapshot.dueCount, 12);
    expect(snapshot.hardCount, 3);
  });

  test('keeps a read-only copy of recommendation inputs', () {
    final units = <CourseUnit>[course];
    final inputs = TodayLearningInputs(
      courseUnits: units,
      dueCount: 11,
      scenarioCompleted: false,
      userLevel: LearnerLevel.a1,
    );

    units.clear();

    expect(inputs.courseUnits, hasLength(1));
    expect(() => inputs.courseUnits.clear(), throwsUnsupportedError);
  });

  test('keeps the established in-progress pack destination', () {
    final snapshot = TodayLearningSnapshot.fromInputs(
      TodayLearningInputs(
        nowNode: node,
        dueCount: 20,
        scenario: scenario,
        scenarioCompleted: false,
        userLevel: LearnerLevel.a2,
      ),
    );

    final pick = snapshot.pick;
    expect(pick, isA<PackPick>());
    expect((pick as PackPick).pack.id, 'a2_cafe');
    expect(
      snapshot.destination,
      const TodayLearningDestination(
        route: '/vocab/pack',
        arguments: 'a2_cafe',
      ),
    );
  });

  test('keeps the established due-review destination', () {
    final snapshot = TodayLearningSnapshot.fromInputs(
      TodayLearningInputs(
        dueCount: 10,
        scenario: scenario,
        scenarioCompleted: false,
        userLevel: LearnerLevel.a1,
      ),
    );

    final pick = snapshot.pick;
    expect(pick, isA<ReviewPick>());
    expect((pick as ReviewPick).dueCount, 10);
    expect(
      snapshot.destination,
      const TodayLearningDestination(route: '/review'),
    );
  });

  test('carries the selected scenario and its existing destination', () {
    final snapshot = TodayLearningSnapshot.fromInputs(
      TodayLearningInputs(
        dueCount: 9,
        scenario: scenario,
        scenarioCompleted: false,
        userLevel: LearnerLevel.a1,
      ),
    );

    final pick = snapshot.pick;
    expect(pick, isA<ScenarioPick>());
    expect((pick as ScenarioPick).scenarioId, scenario.id);
    expect(identical(snapshot.scenario, scenario), isTrue);
    expect(
      snapshot.destination,
      const TodayLearningDestination(route: '/scenario', arguments: 'at_cafe'),
    );
  });

  test('does not invent a destination when the existing engine is done', () {
    final snapshot = TodayLearningSnapshot.fromInputs(
      TodayLearningInputs(
        dueCount: 9,
        scenario: scenario,
        scenarioCompleted: true,
        userLevel: LearnerLevel.a1,
      ),
    );

    expect(snapshot.pick, isNull);
    expect(snapshot.destination, isNull);
  });

  test('returns the same recommendation signature for the same inputs', () {
    final inputs = TodayLearningInputs(
      nowNode: node,
      dueCount: 10,
      scenario: scenario,
      scenarioCompleted: false,
      userLevel: LearnerLevel.a2,
    );

    final first = TodayLearningSnapshot.fromInputs(inputs, hardCount: 2);
    final second = TodayLearningSnapshot.fromInputs(inputs, hardCount: 2);

    expect(first.pick, isA<PackPick>());
    expect(second.pick, isA<PackPick>());
    expect((first.pick as PackPick).pack.id, (second.pick as PackPick).pack.id);
    expect(first.destination, second.destination);
    expect(first.dueCount, second.dueCount);
    expect(first.hardCount, second.hardCount);
  });

  test(
    'local source failure is unavailable but never mislabeled offline',
    () async {
      final snapshot = await TodayLearningSnapshotLoader.load(
        networkStatusReader: () async => TodayNetworkStatus.online,
        readers: TodayLearningSourceReaders(
          course: () async => throw StateError('course source unavailable'),
          nowNode: () async => null,
          scenario: () async => (
            current: scenario,
            completed: const <String>{},
            userLevel: LearnerLevel.a1,
          ),
          review: () async => (dueCount: 0, hardCount: 0),
        ),
      );

      expect(snapshot.isUnavailable, isTrue);
      expect(
        snapshot.unavailableReason,
        TodayLearningUnavailableReason.localData,
      );
      expect(snapshot.isOffline, isFalse);
      expect(snapshot.unavailableSources, {TodayLearningSource.course});
      expect(snapshot.pick, isA<ScenarioPick>());
    },
  );

  test(
    'production connectivity probe marks a healthy local snapshot offline',
    () async {
      final snapshot = await TodayLearningSnapshotLoader.load(
        networkStatusReader: () async => TodayNetworkStatus.offline,
        readers: TodayLearningSourceReaders(
          course: () async => (
            units: const <CourseUnit>[],
            snapshot: null as CourseMasterySnapshot?,
          ),
          nowNode: () async => null,
          scenario: () async => (
            current: null,
            completed: const <String>{},
            userLevel: LearnerLevel.a1,
          ),
          review: () async => (dueCount: 12, hardCount: 2),
        ),
      );

      expect(snapshot.isUnavailable, isTrue);
      expect(snapshot.isOffline, isTrue);
      expect(
        snapshot.unavailableReason,
        TodayLearningUnavailableReason.offline,
      );
      expect(snapshot.unavailableSources, isEmpty);
      expect(snapshot.pick, isA<ReviewPick>());
    },
  );

  test(
    'typed remote failure stays distinct from offline and local data',
    () async {
      final snapshot = await TodayLearningSnapshotLoader.load(
        networkStatusReader: () async => TodayNetworkStatus.online,
        readers: TodayLearningSourceReaders(
          course: () async => throw const TodayLearningSourceFailure.remote(),
          nowNode: () async => null,
          scenario: () async => (
            current: scenario,
            completed: const <String>{},
            userLevel: LearnerLevel.a1,
          ),
          review: () async => (dueCount: 0, hardCount: 0),
        ),
      );

      expect(
        snapshot.unavailableReason,
        TodayLearningUnavailableReason.remoteService,
      );
      expect(snapshot.isOffline, isFalse);
      expect(snapshot.unavailableSources, {TodayLearningSource.course});
    },
  );

  test('all healthy production readers keep the snapshot ready', () async {
    final snapshot = await TodayLearningSnapshotLoader.load(
      networkStatusReader: () async => TodayNetworkStatus.online,
      readers: TodayLearningSourceReaders(
        course: () async => (
          units: const <CourseUnit>[],
          snapshot: null as CourseMasterySnapshot?,
        ),
        nowNode: () async => null,
        scenario: () async => (
          current: null,
          completed: const <String>{},
          userLevel: LearnerLevel.a1,
        ),
        review: () async => (dueCount: 12, hardCount: 2),
      ),
    );

    expect(snapshot.isUnavailable, isFalse);
    expect(snapshot.unavailableSources, isEmpty);
    expect(snapshot.pick, isA<ReviewPick>());
  });
}
