import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_catalog.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_models.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_service.dart';
import 'package:ko_lernen_app/features/content_learning/content_lesson_screen.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/screens/quest_engines/hoerverstehen_quest.dart';
import 'package:ko_lernen_app/screens/quest_engines/uebersetzen_quest.dart';
import 'package:ko_lernen_app/screens/quest_engines/quest_models.dart';
import 'package:ko_lernen_app/screens/quest_engines/luecken_quest.dart';
import 'package:ko_lernen_app/screens/quest_engines/particle_pop_quest.dart';
import 'package:ko_lernen_app/screens/quest_engines/satz_bauen_quest.dart';
import 'package:ko_lernen_app/screens/quest_engines/quest_flow.dart';
import 'package:ko_lernen_app/screens/quest_engines/quest_text.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/smalltalk_loader.dart';
import 'package:ko_lernen_app/services/curriculum_catalog.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/button.dart';

import 'support/sori_speech_stubs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final airport =
      (jsonDecode(
                    File('assets/data/scenarios_a1.json').readAsStringSync(),
                  )['scenarios']
                  as List)
              .first
          as Map;
  final scenarioData = [
    for (final level in ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'])
      ...jsonDecode(
            File('assets/data/scenarios_$level.json').readAsStringSync(),
          )['scenarios']
          as List,
  ];
  final quests = {
    for (final scenario in scenarioData)
      for (final q in scenario['quests'])
        q['id'] as String: q['data'] as Map<String, dynamic>,
  };
  test('every source answer is mapped intact and appears across all four display positions', () {
    for (final kind in ['hoerverstehen', 'uebersetzen']) {
      final slots = <int>{};
      for (final scenario in scenarioData) {
        final data = (scenario['quests'] as List).singleWhere(
          (q) => q['type'] == kind,
        )['data'];
        final n = (data['options'] as List).length;
        final cue = kind == 'hoerverstehen'
            ? data['audioKo'] as String
            : questTranslationPrompt(
                Map<String, dynamic>.from(data as Map),
                'de',
              );
        final order = questDisplayOrder(n, cue);
        expect(order.toSet(), {for (var i = 0; i < n; i++) i});
        slots.add(order.indexOf(data['correctIndex'] as int));
      }
      expect(slots, {0, 1, 2, 3});
    }
  });
  setUpAll(() async {
    await SmalltalkLoader.load();
    await CurriculumCatalog.load();
    await ContentLearningCatalog.load(LearningContentKind.smalltalk);
  });
  setUp(() async {
    stubSoriSpeech();
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });
  Future<void> render(WidgetTester t, String lang, Widget child) async {
    t.view.physicalSize = const Size(540, 1120);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: Locale(lang),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Scaffold(body: child),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  for (final lang in ['de', 'en']) {
    for (final kind in ['hoerverstehen', 'uebersetzen']) {
      testWidgets(
        '$lang airport_arrival $kind grades the source answer at its shuffled position',
        (t) async {
          final spec = (airport['quests'] as List).firstWhere(
            (q) => q['type'] == kind,
          );
          final data = spec['data'] as Map<String, dynamic>;
          final judged = <QuestResult>[];
          final w = kind == 'hoerverstehen'
              ? HoerverstehenQuest(data: data, onComplete: judged.add)
              : UebersetzenQuest(data: data, onComplete: judged.add);
          await render(t, lang, SingleChildScrollView(child: w));
          final labels = (data['options'] as List)
              .map((o) => o[kind == 'hoerverstehen' ? lang : 'ko'] as String)
              .toList();
          final positions = [
            for (var i = 0; i < labels.length; i++)
              t.getTopLeft(find.byKey(ValueKey('answer-$i'))).dy,
          ];
          final order = questDisplayOrder(
            labels.length,
            kind == 'hoerverstehen'
                ? data['audioKo']
                : questTranslationPrompt(data, 'de'),
          );
          expect([
            for (final id in order) positions[id],
          ], [...positions]..sort());
          final correct = find.byKey(const ValueKey('answer-0'));
          expect(
            find.descendant(of: correct, matching: find.text(labels[0])),
            findsOneWidget,
          );
          expect(judged, isEmpty);
          await tap(t, correct);
          expect(judged.single.passed, isTrue);
          expect(judged.single.firstTry, isTrue);
        },
      );
    }
    testWidgets(
      '$lang smalltalk situation listen action keeps the answer audio for feedback',
      (t) async {
        final lessons = await ContentLearningCatalog.load(
          LearningContentKind.smalltalk,
        );
        final lesson = lessons.singleWhere(
          (l) => l.id == 'smalltalk.a1.weather.outside',
        );
        final i = lesson.questions.indexWhere((q) => q.skill == 'situation');
        final q = lesson.questions[i];
        final calls = <String>[];
        await ContentLearningService.startLesson(lesson, [lesson]);
        await ContentLearningService.savePosition(
          lesson,
          ContentLessonPhase.practice,
          i,
        );
        await render(
          t,
          lang,
          ContentLessonScreen(
            lesson: lesson,
            scope: [lesson],
            speak: (value, {String voice = 'auto'}) async {
              calls.add(value);
              return true;
            },
          ),
        );
        final stage = find.byKey(const ValueKey('content-practice-question'));
        final audio = find.descendant(
          of: stage,
          matching: find.byWidgetPredicate(
            (w) =>
                w is SoriButton &&
                (w.semanticLabel?.endsWith(q.audioKo) ?? false),
          ),
        );
        expect(q.audioKo, '날씨 좋네요.');
        expect(q.options[q.correctIndex].pick(lang), q.audioKo);
        expect(
          ContentLearningService.progress(lesson.id).answers.containsKey(q.id),
          isFalse,
        );
        expect(audio, findsNothing);
        expect(calls, isEmpty);
        expect(
          ContentLearningService.progress(lesson.id).answers.containsKey(q.id),
          isFalse,
        );
        await tap(t, find.byKey(ValueKey('content-option-${q.correctIndex}')));
        await tap(t, find.byKey(const ValueKey('content-check')));
        expect(
          ContentLearningService.progress(lesson.id).answers[q.id],
          isTrue,
        );
      },
    );
    testWidgets(
      '$lang accepts either boarding particle and voices the chosen sentence',
      (t) async {
        final data = quests['quest_a1_theme_park_date_choices_particle']!;
        final speech = stubSoriSpeech();
        for (final index in [0, 4]) {
          final results = <QuestResult>[];
          await render(
            t,
            lang,
            ParticlePopQuest(
              key: ValueKey(index),
              data: data,
              onComplete: results.add,
            ),
          );
          await tap(t, find.byKey(ValueKey('answer-$index')));
          expect(results.single.firstTry, isTrue);
          expect(speech.spoken.last, '롤러코스터${data['options'][index]} 타고 싶어.');
        }
      },
    );
    testWidgets('$lang displays the cooking clue before the first guess', (
      t,
    ) async {
      final data = quests['quest_a2_minho_weekend_cooking_plan_06']!;
      final results = <QuestResult>[];
      await render(t, lang, LueckenQuest(data: data, onComplete: results.add));
      expect(find.text(questTranslationPrompt(data, lang)), findsOneWidget);
      await tap(t, find.text('김치볶음밥'));
      expect(results.single.firstTry, isTrue);
    });
    testWidgets(
      '$lang sentence tiles share a shape and allow the alternative word order',
      (t) async {
        final data = quests['quest_a2_w10_money_build']!;
        final results = <QuestResult>[];
        await render(
          t,
          lang,
          SatzBauenQuest(data: data, onComplete: results.add),
        );
        final tiles = t.widgetList<SoriWordTile>(find.byType(SoriWordTile));
        expect(tiles.every((tile) => !tile.label.contains(' ')), isTrue);
        for (final token in ['네', '제', '번호', '여기', '적을게요']) {
          await tap(
            t,
            find
                .descendant(
                  of: find.byType(SoriWordTile),
                  matching: find.text(token),
                )
                .first,
          );
        }
        await tap(t, find.byKey(const ValueKey('quest-submit')));
        expect(results.single.firstTry, isTrue);
      },
    );
  }
}
