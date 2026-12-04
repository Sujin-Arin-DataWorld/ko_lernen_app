import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/screens/course_study_screen.dart';
import 'package:ko_lernen_app/services/course_study_progress.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/widgets/course_study_exercise.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StudyBundle extends CachingAssetBundle {
  final files = {
    for (final path in [
      CourseStudyCatalog.assetPath,
      CourseStudyCatalog.storyPath,
      'assets/data/course_practice_words.json',
    ])
      path: File(path).readAsStringSync(),
  };
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      files[key] ?? await rootBundle.loadString(key);
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final bundle = _StudyBundle();
  late CourseStudyCatalog catalog;
  late AppL10n t;

  setUpAll(() async {
    catalog = await CourseStudyCatalog.load(bundle);
    t = await AppL10n.delegate.load(const Locale('en'));
  });
  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  Future<void> render(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: DefaultAssetBundle(bundle: bundle, child: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.pump();
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'story, letter assembly, teaching, listening repair, resume and transfer',
    (tester) async {
      var playCount = 0;
      final rates = <bool>[];
      Future<bool> play(CourseStudyAudio line, bool slow) async {
        playCount++;
        rates.add(slow);
        return playCount != 1;
      }

      await render(tester, CourseStudyScreen(speak: play));
      final unit = catalog.levels.first.units.first;
      final recall = unit.items.first;
      final transfer = unit.items[1];
      expect(find.text(t.courseStudyStory), findsOneWidget);
      expect(find.text(unit.lesson.en), findsNothing);
      expect(find.text(catalog.story.example.en), findsNothing);
      await tester.enterText(
        find.byType(TextField),
        'Write down what they wanted to say.',
      );
      await tap(tester, t.courseStudyCompare);
      expect(find.text(catalog.story.example.en), findsOneWidget);
      await tap(tester, t.courseStudyAssemble);
      expect(find.text('Tap ㅁ first'), findsOneWidget);
      await tap(tester, catalog.story.letters.last);
      expect(find.text(t.hangulStartBeginLesson), findsNothing);
      expect(find.text('Tap ㅁ first'), findsOneWidget);
      await tap(tester, catalog.story.letters.first);
      expect(find.text('Put ㅏ to the right of ㅁ'), findsOneWidget);
      await tap(tester, catalog.story.letters.last);
      expect(find.text(catalog.story.afterPlacement.last.en), findsOneWidget);
      expect(find.text(catalog.story.firstSyllable), findsOneWidget);
      await tap(tester, t.hangulStartBeginLesson);
      expect(find.text(unit.lesson.en), findsOneWidget);
      expect(playCount, 0);
      await tap(tester, t.courseStudyStartExercise);
      expect(find.text(recall.prompt.en), findsOneWidget);
      expect(find.text(t.courseStudyTranscript), findsNothing);
      expect(find.text(recall.feedback.en), findsNothing);
      await tester.ensureVisible(find.text(t.btnSubmit));
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(t.btnSubmit))
            .getSemanticsData()
            .flagsCollection
            .isEnabled,
        ui.Tristate.isFalse,
      );
      await tap(tester, t.btnHoeren);
      expect(find.text(t.ttsUnavailableAudio), findsOneWidget);
      await tap(tester, t.diktatListenSlow);
      expect(rates, [false, true]);
      final wrong = recall.choices
          .asMap()
          .entries
          .firstWhere((entry) => entry.key != recall.answerIndex)
          .value;
      await tap(tester, wrong);
      await tap(tester, t.btnSubmit);
      await tester.pumpWidget(const SizedBox());
      await render(tester, CourseStudyScreen(speak: play));
      await tap(tester, t.courseStudyReview);
      expect(find.text(recall.feedback.en), findsOneWidget);
      expect(find.text(t.courseStudyTranscript), findsOneWidget);
      await tap(tester, t.courseStudyReturn);
      expect(find.text(t.courseStudyTranscript), findsNothing);
      await tap(tester, t.btnHoeren);
      await tap(tester, recall.choices[recall.answerIndex!]);
      await tap(tester, t.btnSubmit);
      await tap(tester, t.btnNext);
      expect(find.text(transfer.prompt.en), findsOneWidget);
      expect(find.text(transfer.feedback.en), findsNothing);
      final state = await CourseStudyProgressStore().load(catalog);
      expect(state.storyCompleted, isTrue);
      expect(state.introduced(unit.id), isTrue);
      expect(state.studied(unit.id), isFalse);
      expect(state.wasCorrectFirstTry(unit.id, recall.id), isFalse);
    },
  );

  testWidgets(
    'free study opens a later lesson and does not change the guided position',
    (tester) async {
      final unit = catalog.levels[1].units.first;
      await render(
        tester,
        CourseStudyScreen(freePractice: true, unitId: unit.id),
      );
      expect(find.text(unit.title.en), findsOneWidget);
      expect(find.text(unit.sentenceGame.first.targetKo), findsOneWidget);
      expect(find.byKey(const ValueKey('course-cloze-game')), findsOneWidget);
      await tap(tester, t.courseStudyStartExercise);
      expect(find.text(unit.items.first.prompt.en), findsOneWidget);
      final state = await CourseStudyProgressStore().load(catalog);
      expect(state.currentUnitId, 'L00.U01');
      expect(state.introduced(unit.id), isFalse);
      expect(state.gameUnitIds, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await render(tester, CourseStudyScreen(practice: true, unitId: unit.id));
      expect(find.text(t.courseStudyGamesEmpty), findsOneWidget);
      expect(find.byKey(const ValueKey('course-cloze-game')), findsNothing);
    },
  );

  testWidgets(
    'a spoken response reveals model only on request, and records self-review only',
    (tester) async {
      final outcomes = <CourseStudyOutcome>[];
      final item = catalog.levels[1].units.first.items[1];
      expect(item.kind, 'selfCheck');
      await render(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: CourseStudyExercise(
              item: item,
              onRecord: (outcome) async {
                outcomes.add(outcome);
                return true;
              },
              onNext: () {},
            ),
          ),
        ),
      );
      expect(find.text(item.modelKo), findsNothing);
      await tap(tester, t.courseStudySpoken);
      expect(find.text(item.modelKo), findsOneWidget);
      expect(find.text(item.feedback.en), findsOneWidget);
      expect(outcomes, isEmpty);
      await tap(tester, t.courseStudySelfChecked);
      expect(outcomes, [CourseStudyOutcome.selfChecked]);
      expect(find.text(t.questCorrect), findsNothing);
    },
  );

  testWidgets(
    'the final introduction checkpoint resumes its last item and opens 1-1',
    (tester) async {
      final service = CourseStudyProgressStore();
      final intro = catalog.levels.first;
      await service.completeStory(catalog);
      for (final unit in intro.units) {
        await service.introduce(catalog, unit.id);
        for (final item in unit.items) {
          await service.recordCheck(
            catalog,
            unit.id,
            item.id,
            item.kind == 'selfCheck'
                ? CourseStudyOutcome.selfChecked
                : CourseStudyOutcome.correct,
          );
        }
      }
      final tasks = intro.gate.items;
      for (final item in tasks.take(tasks.length - 1)) {
        await service.recordGateItem(
          catalog,
          intro.id,
          item.id,
          item.kind == 'selfCheck'
              ? CourseStudyOutcome.selfChecked
              : CourseStudyOutcome.correct,
        );
      }
      await render(tester, const CourseStudyScreen());
      await tap(tester, t.courseMissionBriefCheckpointCta);
      expect(find.text(tasks.last.prompt.en), findsOneWidget);
      expect(
        find.text(t.courseStudyCount(tasks.length, tasks.length)),
        findsOneWidget,
      );
      if (find.byType(TextField).evaluate().isNotEmpty) {
        await tester.enterText(find.byType(TextField), '마리');
      }
      await tap(tester, t.courseStudyCompare);
      await tap(tester, t.courseStudySelfChecked);
      await tap(tester, t.btnNext);
      expect(find.text(t.courseStudyGateDone), findsOneWidget);
      await tap(tester, t.courseStudyStartNext);
      expect(
        find.text(catalog.levels[1].units.first.lesson.en),
        findsOneWidget,
      );
      final state = await service.load(catalog);
      expect(state.gateReviewed(intro.id), isTrue);
      expect(state.currentUnitId, 'L01.U01');
      expect(Storage.courseMasterySnapshotRawJson, isEmpty);
    },
  );

  testWidgets(
    'the last level checkpoint can be opened freely on a narrow phone',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 620));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final level = catalog.levels.last;
      await render(tester, const CourseStudyScreen(freePractice: true));
      await tap(tester, level.title.en);
      await tap(tester, t.courseStudyGate);
      await tap(tester, t.courseMissionBriefCheckpointCta);
      expect(find.text(level.gate.items.first.prompt.en), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text(t.courseStudyBrowse), findsOneWidget);
      expect(
        (await CourseStudyProgressStore().load(catalog)).currentUnitId,
        'L00.U01',
      );
    },
  );

  test(
    'every published workbook and checkpoint can be reached from its manifest',
    () {
      final canonical = jsonDecode(
        File('assets/data/course_levels.json').readAsStringSync(),
      ) as Map;
      final levels = canonical['levels'] as List;
      expect(
        catalog.levels.map((level) => level.id),
        levels.map((level) => level['id']),
      );
      for (final source in levels) {
        final level = catalog.level(source['id'])!;
        expect(level.gate.items, isNotEmpty);
        expect(
          level.units.map((unit) => unit.id),
          (source['units'] as List).map((unit) => unit['id']),
        );
        for (final unit in level.units) {
          expect(unit.items.first.id, '${unit.id}.recall');
          expect(unit.items[1].id, '${unit.id}.transfer');
          expect(unit.lesson.de.trim(), isNotEmpty);
          expect(unit.lesson.en.trim(), isNotEmpty);
          if (level.id != 'L00') {
            expect(unit.clozeGame, isNotEmpty);
            final models = unit.sentenceGame.map((row) => row.targetKo);
            for (final item in unit.clozeGame) {
              expect(models, contains(item.fullKo));
            }
          }
        }
      }
    },
  );
}
