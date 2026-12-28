import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ko_lernen_app/services/yeopjeon_service.dart';

import 'support/hanok_competence_fixture.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/models/course_mastery.dart';
import 'package:ko_lernen_app/models/course_practice_context.dart';
import 'package:ko_lernen_app/models/curriculum.dart';
import 'package:ko_lernen_app/models/learner_level.dart';
import 'package:ko_lernen_app/config/hanok_release.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/services/course_progress_service.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:ko_lernen_app/services/curriculum_catalog.dart';
import 'package:ko_lernen_app/services/course_study_legacy.dart';
import 'package:ko_lernen_app/services/course_study_progress.dart';
import 'package:ko_lernen_app/services/hangul_start_progress.dart';
import 'package:ko_lernen_app/services/local_data_lifetime.dart';
import 'package:ko_lernen_app/services/pack_completion_record.dart';
import 'package:ko_lernen_app/services/phase_task_catalog.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class _UncertainPreferences extends SharedPreferencesStorePlatform {
  final values = <String, Object>{};
  bool rejectNext = false;
  String? rejectKey;
  bool canRead = true;
  Completer<void>? writeAdmitted;
  Completer<void>? releaseWrite;

  @override
  Future<bool> remove(String key) async {
    values.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    values.clear();
    return true;
  }

  @override
  Future<Map<String, Object>> getAll() async {
    if (!canRead) {
      throw StateError('Storage offline');
    }
    return Map.of(values);
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    if (rejectKey != null && key.endsWith(rejectKey!)) {
      rejectKey = null;
      return false;
    }
    if (key.contains('kl_course_study_progress_') && releaseWrite != null) {
      writeAdmitted!.complete();
      await releaseWrite!.future;
    }
    if (rejectNext) {
      rejectNext = false;
      canRead = false;
      return false;
    }
    values[key] = value;
    return true;
  }
}

Map<String, dynamic> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

CourseStudyOutcome _success(CourseStudyItem item) => item.kind == 'selfCheck'
    ? CourseStudyOutcome.selfChecked
    : CourseStudyOutcome.correct;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CourseStudyCatalog catalog;
  late CourseStudyProgressStore store;
  late DateTime clock;
  final first = 'L00.U01';
  final second = 'L00.U02';

  setUpAll(() {
    catalog = CourseStudyCatalog.fromJson(
      _read(CourseStudyCatalog.assetPath),
      _read(CourseStudyCatalog.storyPath)['introduction']
          as Map<String, dynamic>,
    );
  });
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Storage.resetForTesting();
    await Storage.init();
    clock = DateTime.utc(2026, 12, 2);
    store = CourseStudyProgressStore(clock: () => clock);
  });

  Future<CourseStudyProgress> study(String unitId) async {
    var state = await store.introduce(catalog, unitId);
    for (final item in catalog.unit(unitId)!.items) {
      state = await store.recordCheck(catalog, unitId, item.id, _success(item));
    }
    return state;
  }

  test(
    'workbook receipts pay the earned day once across restart and replay',
    () async {
      await store.completeStory(catalog);
      expect(await store.confirmedRewardSources(), isEmpty);
      await study(first);
      await study(second);
      await study('L00.U03');
      final day = Storage.todayIsoFor(clock.toLocal());
      final tomorrow = clock.add(const Duration(days: 1));
      final next = CourseStudyProgressStore(clock: () => tomorrow);
      final sources = await next.confirmedRewardSources();
      expect(
        sources.keys,
        unorderedEquals(['unit:$first', 'unit:$second', 'unit:L00.U03']),
      );
      Future<YeopjeonTransactionResult> settle() =>
          YeopjeonService.recoverConfirmedLearningRewards(
            evidenceScanner: next.confirmedRewardSources,
            competenceLoader: () async => hanokCompetenceFixture(),
            clock: () => tomorrow,
          );
      final payments = await Future.wait([settle(), settle()]);
      expect(payments.map((p) => p.amount), unorderedEquals([30, 0]));
      final wallet = payments.last.wallet!;
      expect(wallet.claims['daily:$day:first'], 20);
      expect(wallet.claims['daily:$day:second'], 10);
      expect(
        wallet.claims.keys.where((id) => id.startsWith('daily:')),
        hasLength(2),
      );
      await next.recordGame(catalog, 'L00.U03', correct: true);
      expect((await settle()).amount, 0);
      expect(await next.confirmedRewardSources(), sources);
    },
  );

  test(
    'each workbook unit raises the house once, also on a restored device',
    () async {
      Future<YeopjeonWallet> settle() async =>
          (await YeopjeonService.recoverConfirmedLearningRewards()).wallet!;
      int milestones(YeopjeonWallet wallet) => wallet.claims.keys
          .where((id) => id.startsWith('milestone:s:'))
          .length;

      expect((await YeopjeonService.loadCurrent()).sarangchaeEligibleStage, 0);
      await store.completeStory(catalog);
      await study(first);
      var wallet = await settle();
      expect(wallet.sarangchaeEligibleStage, 1);
      expect(wallet.sarangchaeOwnedStage, 0);
      expect(milestones(wallet), 1);
      wallet = await settle();
      expect(milestones(wallet), 1);
      await study(second);
      wallet = await settle();
      expect(wallet.sarangchaeEligibleStage, 2);

      // The workbook itself is local; only the ledger reaches the new device.
      final cloud = wallet.encode();
      SharedPreferences.setMockInitialValues({});
      Storage.resetForTesting();
      await Storage.init();
      await YeopjeonService.restoreFromCloudJson(cloud);
      store = CourseStudyProgressStore(clock: () => clock);
      await store.completeStory(catalog);
      await study(first);
      await study(second);
      wallet = await settle();
      expect(wallet.sarangchaeEligibleStage, 2);
      expect(wallet.encode(), cloud);
      await study('L00.U03');
      wallet = await settle();
      expect(wallet.sarangchaeEligibleStage, 3);
      expect(milestones(wallet), 3);
    },
    skip: !workbookUnitsBuildHanok,
  );

  test(
    'workbook units finished before the first ledger are credited, not given',
    () async {
      await store.completeStory(catalog);
      await study(first);
      final wallet = await YeopjeonService.loadCurrent();
      expect(wallet.grandfatheredSarangchaeStage, 0);
      expect(wallet.sarangchaeOwnedStage, 0);
      expect(wallet.sarangchaeEligibleStage, 1);
      expect(wallet.claims['milestone:s:1'], 40);
    },
    skip: !workbookUnitsBuildHanok,
  );

  test(
    'old workbook records give navigation without a retroactive award',
    () async {
      await store.completeStory(catalog);
      await study(first);
      final pref = await SharedPreferences.getInstance();
      const key = 'kl_course_study_progress_v1_local';
      final json = jsonDecode(pref.getString(key)!) as Map;
      (json['units'][first] as Map).remove('firstFinishedAt');
      await pref.setString(key, jsonEncode(json));
      expect((await store.load(catalog)).studied(first), isTrue);
      await study(first);
      expect(await store.confirmedRewardSources(), isEmpty);
    },
  );

  test(
    'daily practice stays assigned through browsing and resets on the next day',
    () async {
      final initial = (await store.loadDailyPlan(catalog)).dailyPlan!;
      expect(initial.practice, 'wordChain');
      expect(initial.unitSlots, 2);
      await store.completeStory(catalog);
      await study(first);
      expect((await store.loadDailyPlan(catalog)).dailyPlan, initial);
      clock = clock.add(const Duration(days: 1));
      expect((await store.loadDailyPlan(catalog)).dailyPlan!.practice, first);
      await study(second);
      final plan = await store.loadDailyPlan(catalog);
      expect(plan.gameUnitIds, contains(first));
      expect(plan.practicedToday(first), false);
      await store.recordGame(catalog, first, correct: true, free: true);
      expect((await store.load(catalog)).practicedToday(first), false);
      expect(
        (await store.recordGame(
          catalog,
          first,
          correct: true,
        )).practicedToday(first),
        true,
      );
    },
  );

  test('preserves each legacy source without converting practice to course mastery', () {
    final oldUnits =
        (_read('assets/data/curriculum_manifest.json')['courseUnits'] as List)
            .map((unit) => unit['id'] as String)
            .toSet();
    final oldTasks = PhaseTaskCatalog.parse(_read(PhaseTaskCatalog.assetPath))
        .tasks;
    final oldLessons =
        (_read('assets/data/hangul_foundation.json')['lessons'] as List)
            .map((lesson) => lesson['id'] as String)
            .toSet();
    final evidence = CourseStudyLegacy(
      HangulStartProgress(completed: oldLessons),
      CourseMasterySnapshot(
        completedUnitIds: oldUnits.toList(),
        phaseTaskEvidence: [
          for (final task in oldTasks)
            task.evaluate({}, assessment: false).evidence(task.id, clock),
        ],
      ),
    );
    final links = evidence.relatedPractice(catalog);
    final projected = links.values.expand((values) => values).toSet();
    expect(oldLessons.length, 14);
    expect(oldUnits.length, 48);
    expect(oldTasks.length, 902);
    expect(legacyCourseStudyUnits.keys.toSet(), oldUnits);
    expect(projected, {
      ...oldLessons,
      ...oldUnits,
      ...oldTasks.map((task) => task.id),
    });
    for (final unit in links.keys) {
      expect(catalog.unit(unit), isNotNull);
    }
  });

  test(
    'reads real F storage and cursor repeatedly without mutating its bytes',
    () async {
      final old = HangulStartProgressStore();
      await old.complete('F01');
      await old.setCursor(const HangulStartCursor('F02', 2, 1));
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('kl_hangul_start_progress_v1_local');
      final state = await store.load(catalog);
      expect(state.currentUnitId, first);
      expect(state.legacyPractice(first), {'F01', 'F02'});
      expect(state.legacy.foundation.cursor!.item, 1);
      expect(state.studied(first), isFalse);
      expect(state.introduced(first), isFalse);
      expect(state.gameUnitIds, isEmpty);
      await store.load(catalog);
      expect(prefs.getString('kl_hangul_start_progress_v1_local'), raw);
      expect(
        prefs.getKeys().any(
          (key) => key.startsWith('kl_course_study_progress_'),
        ),
        isFalse,
      );
      await old.pass();
      final exempt = await store.load(catalog);
      expect(exempt.currentUnitId, 'L01.U01');
      expect(exempt.gateReviewed('L00'), isFalse);
      expect(exempt.studied('L00.U09'), isFalse);
      expect(exempt.gameUnitIds, isEmpty);
    },
  );

  test(
    'all actual F lessons preserve A1.1 access, IDs or placement alone do not',
    () async {
      final prior = HangulStartProgressStore();
      for (var n = 1; n <= 13; n++) {
        await prior.complete('F${n.toString().padLeft(2, '0')}');
      }
      await prior.complete('F15');
      expect((await store.load(catalog)).currentUnitId, first);
      await prior.complete('F14');
      final all = await store.load(catalog);
      expect(all.currentUnitId, 'L01.U01');
      expect(all.storyCompleted, isFalse);
      expect(all.gateReviewed('L00'), isFalse);

      final oldGraph = CourseStudyProgressStore(
        legacyLoader: () async => const CourseStudyLegacy(
          HangulStartProgress(),
          CourseMasterySnapshot(
            placementLevel: 'c2',
            currentCourseUnitId: 'c2_01_interpretation_institutions',
            completedUnitIds: ['L00.U01', 'L01.U01'],
            bypassedPrerequisiteUnitIds: ['a1_01_greetings_hangul'],
          ),
        ),
      );
      final unmatched = await oldGraph.load(catalog);
      expect(unmatched.currentUnitId, first);
      expect(unmatched.legacyPractice(first), isEmpty);
      expect(unmatched.legacyPractice('L01.U10'), isEmpty);
      expect(unmatched.gameUnitIds, isEmpty);
    },
  );

  test('explicit workbook starts preserve studied units, attempts, and browse level', () async {
    final oldCourse = CourseProgressService.shared;
    oldCourse.resetForTesting();
    await oldCourse.initializeForPlacement('a1');
    final graph = await CurriculumCatalog.load();
    final vocab = graph
        .linksForCourseUnit('a1_01_greetings_hangul')
        .firstWhere((link) => link.contentKind == CurriculumContentKind.vocab);
    await oldCourse.recordContentAttempt(
      vocab.contentKind,
      vocab.contentId,
      true,
      courseContext: CoursePracticeContext.fromLink(vocab),
      score: .70,
    );
    final oldEvidence = (await oldCourse.readForDisplay())!.evidence;
    expect(oldEvidence, isNotEmpty);
    await Storage.setBrowseLevelCode('c2');
    await store.completeStory(catalog);
    await study(first);
    await store.introduce(catalog, second);
    final recall = catalog.unit(second)!.items.first;
    await store.recordCheck(catalog, second, recall.id, _success(recall));
    final prefs = await SharedPreferences.getInstance();
    final prior = prefs.getString('kl_course_study_progress_v1_local');
    for (final (placement, expected) in const [
      (LearnerLevel.a2, 'L03.U01'),
      (LearnerLevel.b1, 'L05.U01'),
      (LearnerLevel.b2, 'L07.U01'),
      (LearnerLevel.c1, 'L09.U01'),
      (LearnerLevel.c2, 'L11.U01'),
      (LearnerLevel.a1, 'L00.U02'),
    ]) {
      await store.changeStartingLevel(placement);
      final state = await CourseStudyProgressStore().load(catalog);
      expect(state.currentUnitId, expected);
      expect(state.gateReviewed('L00'), isFalse);
      expect(state.check(second, recall.id), _success(recall));
      expect(state.studied(first), isTrue);
      expect(state.studied(second), isFalse);
      final scope = CourseActivityScope.fromProgress(catalog, state, {});
      expect(scope.units.map((unit) => unit.id).toSet(), {
        first,
        if (placement == LearnerLevel.a1) second,
      });
      expect(Storage.browseLevelCode, 'c2');
      expect(prefs.getString('kl_course_study_progress_v1_local'), prior);
      final restored = (await oldCourse.readForDisplay())!;
      expect(
        restored.evidence.map((e) => e.toJson()),
        oldEvidence.map((e) => e.toJson()),
      );
    }
    await HangulStartProgressStore().pass();
    expect((await store.load(catalog)).currentUnitId, 'L01.U01');
  });

  test(
    'a new learner returning from A2 to A1 can start the Hunminjeongeum story',
    () async {
      CourseProgressService.shared.resetForTesting();
      await Storage.setBrowseLevelCode('c2');
      expect((await store.load(catalog)).currentUnitId, first);
      await CourseProgressService.shared.initializeForPlacement('a2');
      expect((await store.load(catalog)).currentUnitId, first);
      expect(await store.hasChosenStartingLevel(LearnerLevel.a2), isFalse);
      await store.changeStartingLevel(LearnerLevel.a2);
      expect(await store.hasChosenStartingLevel(LearnerLevel.a2), isTrue);
      final higher = await store.load(catalog);
      expect(higher.currentUnitId, 'L03.U01');
      expect(higher.storyCompleted, isFalse);
      expect(higher.gameUnitIds, isEmpty);
      await store.changeStartingLevel(LearnerLevel.a1);
      final beginner = await store.load(catalog);
      expect(beginner.currentUnitId, first);
      expect(beginner.storyCompleted, isFalse);
      expect(beginner.gameUnitIds, isEmpty);
    },
  );

  test('a failed placement commit restores both the previous workbook start and library filter', () async {
    final original = SharedPreferencesStorePlatform.instance;
    final native = _UncertainPreferences();
    SharedPreferencesStorePlatform.instance = native;
    addTearDown(() => SharedPreferencesStorePlatform.instance = original);
    CourseProgressService.shared.resetForTesting();
    await store.changeStartingLevel(LearnerLevel.a2, syncBrowseLevel: true);
    native.rejectKey = Storage.courseMasterySnapshotPreferenceKey;
    await expectLater(
      store.changeStartingLevel(LearnerLevel.b2, syncBrowseLevel: true),
      throwsA(isA<PreferenceWriteException>()),
    );
    final restored = await store.load(catalog);
    expect(restored.currentUnitId, 'L03.U01');
    expect(Storage.dedicatedCoursePlacementLevelCode, 'a2');
    expect(Storage.browseLevelCode, 'a2');
    expect(restored.gameUnitIds, isEmpty);
    await store.changeStartingLevel(LearnerLevel.b2);
    expect((await store.load(catalog)).currentUnitId, 'L07.U01');
    expect(Storage.browseLevelCode, 'a2');
  });

  test(
    'free study, games and future gates cannot alter the ordered course',
    () async {
      final unit = catalog.unit(second)!;
      final item = unit.items.first;
      await store.completeStory(catalog, free: true);
      await store.introduce(catalog, unit.id, free: true);
      await store.recordCheck(
        catalog,
        unit.id,
        item.id,
        _success(item),
        free: true,
      );
      await store.finishGate(catalog, 'L12', free: true);
      final unchanged = await store.recordGame(
        catalog,
        unit.id,
        correct: true,
        free: true,
      );
      expect(unchanged.storyCompleted, isFalse);
      expect(unchanged.currentUnitId, first);
      expect(unchanged.check(unit.id, item.id), isNull);
      expect(unchanged.gameUnitIds, isEmpty);
      await expectLater(store.introduce(catalog, first), throwsStateError);
      await expectLater(store.introduce(catalog, second), throwsStateError);
      await expectLater(store.finishGate(catalog, 'L12'), throwsStateError);
      await expectLater(
        store.recordCheck(catalog, unit.id, item.id, _success(item)),
        throwsStateError,
      );
    },
  );

  test('relaunch, duplicate saves, concurrent writers, and stale account callbacks', () async {
    await store.completeStory(catalog);
    await store.introduce(catalog, first);
    final items = catalog.unit(first)!.items;
    final other = CourseStudyProgressStore(clock: () => clock);
    final results = await Future.wait([
      for (final (i, item) in items.indexed)
        (i.isEven ? store : other).recordCheck(
          catalog,
          first,
          item.id,
          _success(item),
        ),
    ]);
    expect(results.last.currentUnitId, second);
    expect((await other.load(catalog)).studied(first), isTrue);
    final prefs = await SharedPreferences.getInstance();
    final key = prefs.getKeys().singleWhere(
      (k) => k.startsWith('kl_course_study_progress_'),
    );
    final after = prefs.getString(key);
    await other.recordCheck(catalog, first, items[1].id, _success(items[1]));
    expect(prefs.getString(key), after);
    LocalDataLifetime.invalidate();
    await expectLater(other.introduce(catalog, second), throwsStateError);
    expect(prefs.getString(key), after);
  });

  test(
    'failed native save remains unconfirmed and retries from durable evidence',
    () async {
      final original = SharedPreferencesStorePlatform.instance;
      final native = _UncertainPreferences();
      SharedPreferencesStorePlatform.instance = native;
      addTearDown(() => SharedPreferencesStorePlatform.instance = original);
      native.rejectNext = true;
      await expectLater(store.completeStory(catalog), throwsStateError);
      await expectLater(store.load(catalog), throwsStateError);
      native.canRead = true;
      expect((await store.load(catalog)).storyCompleted, isFalse);
      expect((await store.completeStory(catalog)).storyCompleted, isTrue);
      expect(
        native.values.keys.any((key) => key.contains('course_study_progress')),
        isTrue,
      );
    },
  );

  test(
    'reset drains an issued study write before clearing native storage',
    () async {
      final original = SharedPreferencesStorePlatform.instance;
      final native = _UncertainPreferences()
        ..writeAdmitted = Completer<void>()
        ..releaseWrite = Completer<void>();
      SharedPreferencesStorePlatform.instance = native;
      addTearDown(() => SharedPreferencesStorePlatform.instance = original);
      final write = store.completeStory(catalog);
      await native.writeAdmitted!.future;
      final reset = Storage.resetAll();
      expect(
        () => store.introduce(catalog, first),
        throwsA(isA<PackCompletionPendingException>()),
      );
      native.releaseWrite!.complete();
      await write;
      await reset;
      expect(
        native.values.keys.any((key) => key.contains('course_study_progress')),
        isFalse,
      );
      expect(
        (await CourseStudyProgressStore().load(catalog)).storyCompleted,
        isFalse,
      );
    },
  );

  test('reads a real legacy KP practice receipt without rewriting the cloud snapshot', () async {
    final phase = await PhaseTaskCatalog.load();
    final task = phase.tasks.first;
    final old = CourseProgressService.shared;
    old.resetForTesting();
    await old.recordPhaseAttempt(
      result: task.evaluate({}, assessment: false),
      attemptId: 'legacy-kp-practice',
      occurredAt: clock,
    );
    final prior = Storage.courseMasterySnapshotRawJson;
    final state = await store.load(catalog);
    final linked = catalog.levels
        .expand((l) => l.units)
        .singleWhere((u) => u.legacyTaskIds.contains(task.id));
    expect(state.legacyPractice(linked.id), contains(task.id));
    expect(state.check(linked.id, linked.items.first.id), isNull);
    expect(state.studied(linked.id), isFalse);
    expect(state.gameUnitIds, isEmpty);
    expect(Storage.courseMasterySnapshotRawJson, prior);
  });

  test('games retain the latest lesson plus the introduced current, errors and due reviews', () async {
    await store.completeStory(catalog);
    expect((await store.load(catalog)).gameUnitIds, isEmpty);
    expect((await store.introduce(catalog, first)).gameUnitIds, [first]);
    var state = await study(first);
    expect(state.currentUnitId, second);
    expect(state.gameUnitIds, [first]);
    await store.recordGame(catalog, second, correct: true);
    expect((await store.introduce(catalog, second)).gameUnitIds, [
      second,
      first,
    ]);
    expect(
      (await store.recordGame(catalog, first, correct: true)).gameUnitIds,
      [second, first],
    );
    await study(second);
    final third = 'L00.U03';
    expect((await store.introduce(catalog, third)).gameUnitIds, [
      third,
      second,
    ]);
    clock = clock.add(const Duration(days: 1));
    state = await store.load(catalog);
    expect(state.gameUnitIds, containsAll([first, second, third]));
    state = await store.recordGame(catalog, second, correct: true);
    expect(state.gameUnitIds, containsAll([first, second, third]));
    state = await store.recordGame(catalog, first, correct: false);
    expect(state.gameUnitIds.first, first);
    state = await store.recordGame(catalog, first, correct: true);
    expect(state.gameUnitIds, [third, second]);
    expect(state.studied(third), isFalse);
    expect(state.currentUnitId, third);
  });

  test('every materialized unit and stage gate advances to its published successor', () async {
    var state = await store.completeStory(catalog);
    final studiedIds = <String>{};
    final words = await CourseActivityScope.loadWords();
    final completedCheckpoints = <String>[];
    for (final stage in catalog.levels) {
      for (final unit in stage.units) {
        expect(state.currentUnitId, unit.id);
        expect(state.currentGateId, isNull);
        state = await study(unit.id);
        expect(state.studied(unit.id), isTrue);
        final scope = CourseActivityScope.fromProgress(catalog, state, words);
        expect(scope.units.any((candidate) => candidate.id == unit.id), isTrue);
        expect(scope.wordsByUnit[unit.id], isNotEmpty);
        expect(state.gameUnitIds, contains(unit.id));
        studiedIds.add(unit.id);
      }
      expect(state.currentUnitId, isNull);
      expect(state.currentGateId, stage.id);
      if (stage.id.compareTo('L02') >= 0) {
        expect(stage.gate.items.where((item) => item.kind == 'choice'), isNotEmpty);
      }
      for (final item in stage.gate.items) {
        if (stage.id.compareTo('L02') >= 0 && item.kind == 'choice') {
          state = await store.recordGateItem(
            catalog,
            stage.id,
            item.id,
            CourseStudyOutcome.incorrect,
          );
          expect(state.gateReadyToFinish(stage.id), isFalse);
          await expectLater(store.finishGate(catalog, stage.id), throwsStateError);
          expect(Storage.pendingBoxes, completedCheckpoints);
          final resumed = await CourseStudyProgressStore(clock: () => clock).load(catalog);
          expect(resumed.currentGateId, stage.id);
          expect(resumed.gateCheck(stage.id, item.id), CourseStudyOutcome.incorrect);
        }
        state = await store.recordGateItem(
          catalog,
          stage.id,
          item.id,
          _success(item),
        );
      }
      state = await store.finishGate(catalog, stage.id);
      expect(state.gateReviewed(stage.id), isTrue);
      completedCheckpoints.add('workbook:${stage.id}');
      expect(Storage.pendingBoxes, completedCheckpoints);
    }
    expect(studiedIds.length, 110);
    expect(catalog.levels.length, 13);
    expect(state.currentUnitId, isNull);
    expect(state.currentGateId, isNull);
    expect(Storage.courseMasterySnapshotRawJson, isEmpty);
    final reopened = CourseStudyProgressStore(clock: () => clock);
    expect((await reopened.confirmedRewardSources()).keys.toSet(), {
      for (final id in studiedIds) 'unit:$id',
    });
    await reopened.recoverCheckpointRewards();
    expect(Storage.pendingBoxes, completedCheckpoints);
  });

  test('a previously finished gate stays complete without awarding its new question', () async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'kl_course_study_progress_v1_local';
    // Version 1 stored finished checkpoints before L02 gained scored questions.
    await prefs.setString(key, jsonEncode({
      'version': 1,
      'storyCompleted': true,
      'units': {},
      'gates': {
        for (final level in catalog.levels.take(3))
          level.id: {
            'introduced': false,
            'finished': true,
            'reviewError': false,
            'answers': {
              for (final item in level.gate.items.where((item) => item.kind == 'selfCheck'))
                item.id: ['selfChecked', 'selfChecked'],
            },
          },
      },
    }));
    final state = await store.load(catalog);
    expect(state.gateReviewed('L02'), isTrue);
    expect(state.currentUnitId, 'L03.U01');
    final newItem = catalog.level('L02')!.gate.items.firstWhere((item) => item.kind == 'choice');
    expect(state.gateCheck('L02', newItem.id), isNull);
    await store.finishGate(catalog, 'L02');
    expect(Storage.pendingBoxes, isEmpty);
  });

  test(
    'L00 checkpoint distinguishes retry and self-check from first-try evidence',
    () async {
      await store.completeStory(catalog);
      final stage = catalog.level('L00')!;
      for (final unit in stage.units) {
        await study(unit.id);
      }
      expect((await store.load(catalog)).currentGateId, stage.id);
      await expectLater(store.finishGate(catalog, stage.id), throwsStateError);
      final course = await SharedPreferences.getInstance();
      expect(
        course.getString(Storage.courseMasterySnapshotPreferenceKey),
        isNull,
      );
      var dictWrong = 0;
      for (final item in stage.gate.items) {
        final outcome = item.id.startsWith('L00.G.dict') && dictWrong++ < 3
            ? CourseStudyOutcome.incorrect
            : _success(item);
        await store.recordGateItem(catalog, stage.id, item.id, outcome);
      }
      expect((await store.load(catalog)).gateReadyToFinish(stage.id), isFalse);
      await store.recordGateItem(
        catalog,
        stage.id,
        'L00.G.dict1',
        CourseStudyOutcome.correct,
      );
      final finished = await store.finishGate(catalog, stage.id);
      expect(finished.currentUnitId, 'L01.U01');
      expect(finished.wasCorrectFirstTry('L00', 'L00.G.dict1'), isFalse);
      expect(finished.wasCorrectFirstTry('L00', 'L00.G.name1'), isFalse);
      expect(
        finished.gateCheck('L00', 'L00.G.name1'),
        CourseStudyOutcome.selfChecked,
      );
      await expectLater(
        store.recordGateItem(
          catalog,
          stage.id,
          'L00.G.name1',
          CourseStudyOutcome.correct,
        ),
        throwsArgumentError,
      );
      expect(
        course.getString(Storage.courseMasterySnapshotPreferenceKey),
        isNull,
      );
      expect(
        (await store.finishGate(catalog, stage.id)).currentUnitId,
        'L01.U01',
      );
    },
  );
}
