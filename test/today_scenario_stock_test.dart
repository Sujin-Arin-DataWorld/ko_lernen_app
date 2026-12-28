import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ko_lernen_app/features/content_learning/content_learning_catalog.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_models.dart';
import 'package:ko_lernen_app/features/scenarios/course_conversation_links.dart';
import 'package:ko_lernen_app/features/scenarios/scenario_quest_stock.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/models/scenario.dart';
import 'package:ko_lernen_app/services/course_study_progress.dart';
import 'package:ko_lernen_app/services/hangul_start_progress.dart';
import 'package:ko_lernen_app/services/mission_recommender.dart';
import 'package:ko_lernen_app/services/scenario_loader.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/today_learning_snapshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CourseStudyCatalog catalog;
  late List<Scenario> corpus;
  late ScenarioQuestStock stock;
  setUpAll(() async {
    catalog = await CourseStudyCatalog.load();
    corpus = await ScenarioLoader.load();
    expect(ScenarioLoader.fullCorpusError, isNull);
    stock = ScenarioQuestStock.fromCorpus(corpus);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({'kl_user_level': 'c2'});
    Storage.resetForTesting();
    await Storage.init();
  });

  Future<TodayLearningSnapshot> today() => TodayLearningSnapshotLoader.load(
    networkStatusReader: () async => TodayNetworkStatus.online,
  );

  test(
    'authored partner turns and advanced exercises reuse canonical voice keys',
    () {
      Map<String, dynamic> data(String path) =>
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      final voices =
          data('assets/data/tts_canonical_manifest.json')['voices'] as Map;
      final cues = data('assets/data/course_scenario_cues.json');
      final introduction = data('assets/data/course_intro_roleplay.json');
      final spoken = <CourseStudyAudio>[
        ...CourseStudyItem.fromJson(introduction).partnerAudio,
        for (final entry in cues.entries)
          for (final line
              in ((entry.value as Map)['audio'] as List? ?? const []))
            CourseStudyAudio.fromJson(line as Map<String, dynamic>),
      ];
      for (final key in cues.keys) {
        expect(courseScenarioTask(catalog.unit(key)!)!.skill, 'speaking');
      }
      final units = catalog.levels.skip(9).expand((level) => level.units);
      final advanced = units.expand((unit) => unit.objectivePractice).toList();
      Set<String> authoredIds(String path) {
        final source = data(path);
        return {
          for (final unit in units)
            for (final row in (source[unit.id] as List? ?? const []))
              row['id'] as String,
        };
      }

      const lessons = 'docs/curriculum/level_canon/lessons';
      final originalIds = authoredIds('$lessons/goal_practice_advanced.json');
      expect(originalIds, hasLength(11));
      final goalSources = Directory(lessons).listSync().whereType<File>().where(
        (file) =>
            RegExp(r'^goal_practice_.*\.json$')
                .hasMatch(file.uri.pathSegments.last),
      );
      expect(
        advanced.map((item) => item.id),
        unorderedEquals({
          for (final file in goalSources) ...authoredIds(file.path),
        }),
      );
      for (final item in advanced) {
        spoken.addAll([
          ...item.audio,
          ...item.partnerAudio,
          ...item.modelAudio,
        ]);
      }
      for (final line in spoken) {
        final hash = sha1
            .convert(utf8.encode('${line.voice}|${line.textKo.trim()}'))
            .toString();
        expect(voices[line.voice], contains(hash), reason: line.textKo);
      }
      final interview = advanced.singleWhere(
        (item) => item.id == 'L10.U06.objective1',
      );
      expect(
        interview.audio
            .map((line) => (line.speaker, line.rateMultiplier))
            .toSet(),
        {('크리스티안', 0.9), ('소피', 1.12)},
      );
    },
  );

  test(
    'all regular units have a source situation and a spoken or written answer',
    () {
      final units = catalog.levels.expand((level) => level.units);
      final regular = units.map(courseScenarioTask).nonNulls.toList();
      expect(units, hasLength(110));
      expect(
        units.where((u) => u.id.startsWith('L00.')).map(courseScenarioTask),
        everyElement(isNull),
      );
      expect(regular.where((item) => item.skill == 'speaking'), hasLength(56));
      expect(regular.where((item) => item.skill == 'writing'), hasLength(45));
      for (final item in regular) {
        expect(item.id, endsWith('.transfer'));
        expect(item.modelKo, isNotEmpty, reason: item.id);
        for (final lang in ['ko', 'de', 'en']) {
          expect(item.prompt.pick(lang), isNotEmpty, reason: item.id);
          expect(item.feedback.pick(lang), isNotEmpty, reason: item.id);
        }
      }
    },
  );

  test('every workbook link resolves to a stocked real lesson at an accessible level', () async {
    final scenarios = {for (final scene in corpus) scene.id: scene};
    final lessons = await ContentLearningCatalog.load(
      LearningContentKind.smalltalk,
    );
    final smalltalk = {for (final lesson in lessons) lesson.id: lesson};
    final anchors = File(
      'docs/curriculum/level_canon/validation/conversation_evidence.tsv',
    ).readAsLinesSync().skip(1).map((line) => line.split('\t')).toList();
    final expectedPairs = {
      for (final map in [courseScenarioIds, courseSmalltalkLessonIds])
        for (final unit in map.entries)
          for (final id in unit.value) (unit.key, id),
    };
    expect(anchors.map((row) => (row[0], row[1])).toSet(), expectedPairs);
    expect(anchors.length, expectedPairs.length);
    for (final row in anchors) {
      final item = catalog
          .unit(row[0])!
          .items
          .singleWhere((item) => item.id == row[2]);
      expect(item.modelKo, contains(row[3]));
      if (scenarios[row[1]] case final scene?) {
        final index = int.parse(row[4].split('/').last) - 1;
        expect(scene.dialog[index].speaker, 'user');
        expect(scene.dialog[index].ko, row[5]);
      } else {
        final question = smalltalk[row[1]]!.questions.singleWhere(
          (q) => q.id == row[4],
        );
        expect(question.evidenceKo, row[5]);
      }
    }
    for (final entry in courseScenarioIds.entries) {
      expect(catalog.unit(entry.key), isNotNull);
      final maxRank = (int.parse(entry.key.substring(1, 3)) - 1) ~/ 2;
      for (final id in entry.value) {
        final scene = scenarios[id]!;
        expect(scene.level.rank, lessThanOrEqualTo(maxRank), reason: id);
        expect(stock.allowsScenario(scene), isTrue, reason: id);
      }
    }
    for (final entry in courseSmalltalkLessonIds.entries) {
      expect(catalog.unit(entry.key), isNotNull);
      final maxRank = (int.parse(entry.key.substring(1, 3)) - 1) ~/ 2;
      for (final id in entry.value) {
        final lesson = smalltalk[id]!;
        expect(
          LearnerLevel.fromCode(lesson.level)!.rank,
          lessThanOrEqualTo(maxRank),
          reason: id,
        );
        expect(lesson.contentIds, isNotEmpty);
      }
    }
  });

  test(
    'placement and beginning Hangul grant no conversation recommendation',
    () async {
      final snapshot = await today();
      expect(
        snapshot.unavailableSources,
        isNot(contains(TodayLearningSource.scenario)),
      );
      expect(snapshot.scenario, isNull);
      expect(snapshot.scenarioDestination, isNull);
      expect((snapshot.pick as WorkbookPick).id, 'L00.U01');
      expect(snapshot.destination?.route, '/course/study');
      final store = CourseStudyProgressStore();
      await store.completeStory(catalog);
      await store.introduce(catalog, 'L00.U01');
      expect((await today()).scenario, isNull);
    },
  );

  test(
    'Today uses the first unfinished earned scene and preserves both records',
    () async {
      await HangulStartProgressStore().pass();
      final store = CourseStudyProgressStore();
      await store.introduce(catalog, 'L01.U01');
      final prefs = await SharedPreferences.getInstance();
      const studyKey = 'kl_course_study_progress_v1_local';
      final before = prefs.getString(studyKey);
      for (final id in courseScenarioIds['L01.U01']!) {
        final snapshot = await today();
        expect(
          snapshot.unavailableSources,
          isNot(contains(TodayLearningSource.scenario)),
        );
        expect(snapshot.scenario?.id, id);
        expect((snapshot.pick as WorkbookPick).id, 'L01.U01');
        expect(
          snapshot.scenarioDestination,
          const TodayLearningDestination(
            route: '/course/scenario',
            arguments: 'L01.U01',
          ),
        );
        expect(Storage.completedScenarios, isNot(contains(id)));
        expect(prefs.getString(studyKey), before);
        await Storage.addCompletedScenario(id);
      }
      expect((await today()).scenario, isNull);
      expect(prefs.getString(studyKey), before);
    },
  );
}
