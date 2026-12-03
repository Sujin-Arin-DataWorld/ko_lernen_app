import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/content_learning/course_listening_tasks.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/screens/course_listening_screen.dart';
import 'package:ko_lernen_app/screens/course_pronunciation_screen.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:ko_lernen_app/services/course_study_progress.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/tts_service.dart';
import 'package:ko_lernen_app/widgets/course_spoken_response.dart';
import 'package:ko_lernen_app/widgets/sori/button.dart';
import 'package:ko_lernen_app/widgets/sori/quiz_choice.dart';
import 'package:ko_lernen_app/widgets/sori/speakable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/sori_speech_stubs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late CourseStudyCatalog catalog;
  late AppL10n t;

  setUpAll(() async {
    Map<String, dynamic> read(String path) =>
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    catalog = CourseStudyCatalog.fromJson(
      read(CourseStudyCatalog.assetPath),
      read(CourseStudyCatalog.storyPath)['introduction']
          as Map<String, dynamic>,
    );
    t = await AppL10n.delegate.load(const Locale('en'));
  });
  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
    stubSoriSpeech();
  });
  tearDown(SoriSpeech.resetForTesting);

  Future<CourseActivityScope> introduced(
    String stage, {
    int unitIndex = 0,
  }) async {
    final selected = CourseStudyCatalog([catalog.level(stage)!], catalog.story);
    final store = CourseStudyProgressStore();
    await store.completeStory(selected);
    final units = selected.levels.first.units;
    for (final previous in units.take(unitIndex)) {
      await store.introduce(selected, previous.id);
      for (final item in previous.items) {
        await store.recordCheck(
          selected,
          previous.id,
          item.id,
          item.kind == 'selfCheck'
              ? CourseStudyOutcome.selfChecked
              : CourseStudyOutcome.correct,
        );
      }
    }
    final progress = await store.introduce(selected, units[unitIndex].id);
    return CourseActivityScope.fromProgress(selected, progress, {});
  }

  Future<void> render(
    WidgetTester tester,
    Widget screen, {
    String language = 'en',
    Size viewport = const Size(393, 852),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = viewport;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.pump();
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'intro listening plays the lesson and its authored recall, retaining path progress',
    (tester) async {
      final scope = await introduced('L00');
      final unit = scope.units.single;
      final heard = <CourseStudyAudio>[];
      await render(
        tester,
        CourseListeningScreen(
          scope: scope,
          speak: (line, slow) async {
            heard.add(line);
            return true;
          },
        ),
      );
      expect(find.text(t.courseActivityFree), findsOneWidget);
      expect(find.byKey(const ValueKey('L00.U02')), findsNothing);
      await tap(tester, find.byKey(ValueKey(unit.id)));
      await tap(tester, find.text(t.btnHoeren));
      for (final line in unit.lessonAudio) {
        await tester.pump(Duration(milliseconds: line.pauseMs));
      }
      expect(heard, unit.lessonAudio);
      await tap(tester, find.text(t.courseStudyStartExercise));
      final recall = unit.items.first;
      expect(find.text(recall.prompt.en), findsOneWidget);
      await tap(tester, find.text(t.btnHoeren));
      expect(heard.last, same(recall.audio.single));
      await tap(tester, find.text(recall.choices[recall.answerIndex!]));
      await tap(tester, find.text(t.btnSubmit));
      expect(find.text(t.questCorrect), findsOneWidget);
      final progress = await CourseStudyProgressStore().load(scope.catalog);
      expect(progress.check(unit.id, recall.id), isNull);
    },
  );

  for (final language in ['de', 'en']) {
    testWidgets(
      'L01.U06 $language types a spoken book price without seeing the amount first',
      (tester) async {
        final scope = await introduced('L01', unitIndex: 5);
        final unit = scope.units.first;
        final labels = await AppL10n.delegate.load(Locale(language));
        final heard = <CourseStudyAudio>[];
        await render(
          tester,
          CourseListeningScreen(
            scope: scope,
            speak: (line, _) async {
              heard.add(line);
              return true;
            },
          ),
          language: language,
        );
        await tap(tester, find.byKey(ValueKey(unit.id)));
        final tasks = courseListeningTasks(unit);
        final item = tasks.singleWhere(
          (item) => item.id == 'L01.U06.listening.book_price',
        );
        if (tasks.length > 1) {
          await tap(tester, find.text(labels.courseStudyGames));
          await tap(tester, find.byKey(ValueKey(item.id)));
        } else {
          await tap(tester, find.text(labels.courseStudyStartExercise));
        }
        expect(find.text(item.prompt.pick(language)), findsOneWidget);
        expect(find.text('5,000원'), findsNothing);
        expect(find.text('오천 원이에요.'), findsNothing);
        expect(tester.widget<TextField>(find.byType(TextField)).enabled, false);
        await tap(tester, find.widgetWithText(SoriButton, labels.btnHoeren));
        expect(heard.single.textKo, '오천 원이에요.');
        expect(heard.single.voice, 'female');
        await tester.enterText(
          find.byType(TextField),
          language == 'de' ? '5.000 원' : '5,000원',
        );
        if (language == 'de') {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          await tap(tester, find.text(labels.homeActionConfirmStay));
          expect(
            tester.widget<TextField>(find.byType(TextField)).controller!.text,
            '5.000 원',
          );
        }
        await tap(tester, find.text(labels.btnSubmit));
        expect(find.text(labels.questCorrect), findsOneWidget);
        expect(find.text(item.feedback.pick(language)), findsOneWidget);
      },
    );

    testWidgets(
      'L01.U01 $language identifies the speaker’s name and occupation from the recording',
      (tester) async {
        final scope = await introduced('L01');
        final unit = scope.units.single;
        final labels = await AppL10n.delegate.load(Locale(language));
        final heard = <CourseStudyAudio>[];
        await render(
          tester,
          CourseListeningScreen(
            scope: scope,
            speak: (line, _) async {
              heard.add(line);
              return true;
            },
          ),
          language: language,
        );
        await tap(tester, find.text(unit.title.pick(language)));
        await tap(tester, find.text(labels.courseStudyStartExercise));
        final recall = unit.items.first;
        expect(find.text(recall.prompt.pick(language)), findsOneWidget);
        expect(find.text(labels.courseStudyTranscript), findsNothing);
        expect(find.text(recall.audio.single.textKo), findsNothing);
        await tap(tester, find.widgetWithText(SoriButton, labels.btnHoeren));
        expect(heard.single.textKo, '안녕하세요. 저는 마리아예요. 회사원이에요.');
        expect(heard.single.voice, recall.audio.single.voice);
        await tap(tester, find.text('마리아 · 회사원'));
        await tap(tester, find.text(labels.btnSubmit));
        expect(find.text(labels.questCorrect), findsOneWidget);
        expect(find.text(recall.feedback.pick(language)), findsOneWidget);
        expect(find.text(recall.audio.single.textKo), findsOneWidget);
      },
    );

    testWidgets('L00.U02 $language rehearses 나무 after the first vowel unit', (
      tester,
    ) async {
      final scope = await introduced('L00', unitIndex: 1);
      final unit = scope.units.first;
      expect(unit.id, 'L00.U02');
      final heard = <(String, String)>[];
      SoriSpeech.speakImpl = (text, voice) async {
        heard.add((text, voice));
        return true;
      };
      await render(
        tester,
        CoursePronunciationScreen(scope: scope),
        language: language,
      );
      expect(find.byKey(const ValueKey('L00.U03')), findsNothing);
      await tap(tester, find.text(unit.title.pick(language)));
      final lines = coursePronunciationLines(unit, []);
      final index = lines.indexWhere((line) => line.ko == '나무');
      expect(index, greaterThan(0));
      for (var i = 0; i < index; i++) {
        await tap(
          tester,
          find.byKey(const ValueKey('pronunciation-next-action')),
        );
      }
      await tap(
        tester,
        find.byKey(const ValueKey('pronunciation-model-action')),
      );
      final model = unit.reading
          .singleWhere((card) => card.text == '나무')
          .audio
          .single;
      expect(heard.single, ('나무', model.voice));
    });
  }

  test('book price uses its canonical spoken answer, native female audio and no checkpoint prompt', () {
    final unit = catalog.unit('L01.U06')!;
    final price = courseListeningTasks(unit)
        .singleWhere((item) => item.id == 'L01.U06.listening.book_price');
    final transfer = unit.items.singleWhere(
      (item) => item.id == 'L01.U06.transfer',
    );
    expect(price.audio.single.textKo, transfer.modelKo);
    expect(transfer.sourceKo, contains(price.modelKo));
    final clip = TtsCacheKey.forRequest(
      voice: price.audio.single.voice,
      text: price.audio.single.textKo,
    );
    final data = jsonDecode(
      File('assets/data/tts_canonical_manifest.json').readAsStringSync(),
    );
    expect(data['voices']['female'], contains(clip.hash));
    expect(price.accepted, isNot(contains('2,500원')));
    expect(
      catalog
          .level('L01')!
          .gate
          .items
          .any(
            (item) => item.audio.any(
              (line) => line.textKo == price.audio.single.textKo,
            ),
          ),
      isFalse,
    );
  });

  testWidgets(
    'reported speech must be heard before the source-check reply can be recorded',
    (tester) async {
      final scope = await introduced('L07', unitIndex: 6);
      final unit = scope.units.first;
      final heard = <CourseStudyAudio>[];
      await render(
        tester,
        CourseListeningScreen(
          scope: scope,
          speak: (line, _) async {
            heard.add(line);
            return true;
          },
        ),
      );
      await tap(tester, find.byKey(ValueKey(unit.id)));
      await tap(tester, find.text(t.courseStudyStartExercise));
      final objective = courseListeningTasks(unit).first;
      expect(objective.id, 'L07.U07.objective1');
      expect(find.byType(CourseSpokenResponse), findsNothing);
      await tap(tester, find.widgetWithText(SoriButton, t.btnHoeren));
      expect(heard.single, same(objective.partnerAudio.single));
      expect(find.byType(CourseSpokenResponse), findsOneWidget);
      expect(find.text(objective.modelKo), findsNothing);
    },
  );

  for (final (language, stage, unitIndex, taskId) in [
    ('de', 'L04', 1, 'L04.U02.depth.invite-supplies'),
    ('en', 'L12', 6, 'L12.U07.depth.poll-headline'),
  ]) {
    testWidgets('$taskId in $language plays both cues before scoring', (
      tester,
    ) async {
      final scope = await introduced(stage, unitIndex: unitIndex);
      final unit = scope.units.first;
      final labels = await AppL10n.delegate.load(Locale(language));
      final item = courseListeningTasks(unit)
          .singleWhere((task) => task.id == taskId);
      final heard = <CourseStudyAudio>[];
      await render(
        tester,
        CourseListeningScreen(
          scope: scope,
          speak: (line, _) async {
            heard.add(line);
            return true;
          },
        ),
        language: language,
        viewport: const Size(320, 640),
      );
      await tap(tester, find.byKey(ValueKey(unit.id)));
      if (courseListeningTasks(unit).length > 1) {
        await tap(tester, find.text(labels.courseStudyGames));
        await tap(tester, find.byKey(ValueKey(taskId)));
      } else {
        await tap(tester, find.text(labels.courseStudyStartExercise));
      }
      expect(find.text(item.prompt.pick(language)), findsOneWidget);
      expect(find.text(item.audio.first.textKo), findsNothing);
      final answer = find.text(item.choices[item.answerIndex!]);
      final option = find.ancestor(
        of: answer,
        matching: find.byType(QuizChoice),
      );
      expect(tester.widget<QuizChoice>(option).onSelected, isNull);
      expect(
        tester
            .widget<SoriButton>(
              find.widgetWithText(SoriButton, labels.btnSubmit),
            )
            .onTap,
        isNull,
      );
      await tap(tester, find.widgetWithText(SoriButton, labels.btnHoeren));
      await tester.pump(Duration(milliseconds: item.audio.first.pauseMs));
      await tester.pumpAndSettle();
      expect(heard, item.audio);
      await tap(tester, answer);
      await tap(tester, find.text(labels.btnSubmit));
      expect(find.text(labels.questCorrect), findsOneWidget);
      expect(find.text(item.feedback.pick(language)), findsOneWidget);
    });
  }

  testWidgets(
    'L03.U01 presents its listening task before taught-sentence dictation',
    (tester) async {
      final scope = await introduced('L03');
      final unit = scope.units.single;
      final speech = stubSoriSpeech();
      final item = courseListeningTasks(unit).single;
      expect(item.id, 'L03.U01.listening.phase2');
      final heard = <CourseStudyAudio>[];
      await render(
        tester,
        CourseListeningScreen(
          scope: scope,
          speak: (line, _) async {
            heard.add(line);
            return true;
          },
        ),
      );
      await tap(tester, find.byKey(ValueKey(unit.id)));
      await tap(tester, find.text(t.courseStudyStartExercise));
      expect(find.text(item.prompt.en), findsOneWidget);
      expect(find.text(t.courseStudyTranscript), findsNothing);
      await tap(tester, find.text(t.btnHoeren));
      for (final line in item.audio) {
        await tester.pump(Duration(milliseconds: line.pauseMs));
      }
      await tester.pumpAndSettle();
      expect(heard, item.audio);
      await tap(tester, find.text(item.choices[item.answerIndex!]));
      await tap(tester, find.text(t.btnSubmit));
      expect(find.text(t.questCorrect), findsOneWidget);
      await tap(tester, find.text(t.btnNext));
      expect(find.text(t.diktatInstruction), findsOneWidget);
      expect(speech.spoken, [unit.sentenceGame.first.targetKo]);
    },
  );

  testWidgets(
    'L12.U08 keeps the evidence and criteria hidden until comparison',
    (tester) async {
      final scope = await introduced('L12', unitIndex: 7);
      final unit = scope.units.first;
      final labels = await AppL10n.delegate.load(const Locale('de'));
      final item = courseListeningTasks(unit).single;
      expect(item.id, 'L12.U08.listening.phase2');
      final heard = <CourseStudyAudio>[];
      await render(
        tester,
        CourseListeningScreen(
          scope: scope,
          speak: (line, _) async {
            heard.add(line);
            return true;
          },
        ),
        language: 'de',
      );
      await tap(tester, find.byKey(ValueKey(unit.id)));
      await tap(tester, find.text(labels.courseStudyStartExercise));
      final response = find.byType(TextField);
      expect(tester.widget<TextField>(response).enabled, isFalse);
      expect(find.text(labels.courseStudyTranscript), findsNothing);
      final criterion = find.text('• ${item.criteriaFor('de').first}');
      expect(criterion, findsNothing);

      await tap(tester, find.widgetWithText(SoriButton, labels.btnHoeren));
      for (final line in item.audio) {
        await tester.pump(Duration(milliseconds: line.pauseMs));
      }
      await tester.pumpAndSettle();
      expect(heard, item.audio);
      expect(tester.widget<TextField>(response).enabled, isTrue);
      await tester.enterText(response, '마리아가 야학을 제안했어요.');
      await tester.pumpAndSettle();
      await tap(
        tester,
        find.widgetWithText(SoriButton, labels.courseStudyCompare),
      );
      expect(find.text(labels.courseStudyTranscript), findsOneWidget);
      expect(criterion, findsOneWidget);
    },
  );

  testWidgets(
    'intro pronunciation uses the native studio and the course model voice',
    (tester) async {
      final scope = await introduced('L00');
      final unit = scope.units.single;
      final heard = <(String, String)>[];
      SoriSpeech.speakImpl = (text, voice) async {
        heard.add((text, voice));
        return true;
      };
      await render(tester, CoursePronunciationScreen(scope: scope));
      await tap(tester, find.byKey(ValueKey(unit.id)));
      expect(find.byKey(const ValueKey('pronunciation-level')), findsNothing);
      expect(
        find.byKey(const ValueKey('pronunciation-record-action')),
        findsOneWidget,
      );
      await tap(
        tester,
        find.byKey(const ValueKey('pronunciation-model-action')),
      );
      final first = unit.lessonAudio.first;
      expect(heard, [(first.textKo, first.voice)]);
      await tap(
        tester,
        find.byKey(const ValueKey('pronunciation-next-action')),
      );
      await tap(
        tester,
        find.byKey(const ValueKey('pronunciation-model-action')),
      );
      final second = unit.lessonAudio[1];
      expect(heard.last, (second.textKo, second.voice));
    },
  );

  test('each shipped unit has playable listening exercises and its own pronunciation targets', () {
    for (final level in catalog.levels) {
      for (final unit in level.units) {
        expect(unit.lessonAudio, isNotEmpty, reason: unit.id);
        expect(
          courseListeningTasks(
            unit,
          ).any((item) => item.skill == 'listening' && item.audio.isNotEmpty),
          isTrue,
          reason: unit.id,
        );
        final lines = coursePronunciationLines(unit, []);
        expect(lines.first.ko, unit.lessonAudio.first.textKo, reason: unit.id);
        expect(
          lines.every((line) => line.id.startsWith('${unit.id}.')),
          isTrue,
        );
        expect(lines.map((line) => line.ko).toSet().length, lines.length);
        for (final example in unit.sentenceGame) {
          final line = lines.singleWhere((item) => item.ko == example.targetKo);
          expect(line.en, example.promptEn);
          expect(line.de, example.promptDe);
        }
      }
    }
  });
}
