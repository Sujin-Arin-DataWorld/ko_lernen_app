import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/silben_practice.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/models/vocab.dart';
import 'package:ko_lernen_app/services/course_study_progress.dart';
import 'package:ko_lernen_app/services/data_loader.dart';
import 'package:ko_lernen_app/screens/chosung_quiz_screen.dart';
import 'package:ko_lernen_app/screens/cloze_game_screen.dart';
import 'package:ko_lernen_app/screens/daily_challenge_screen.dart';
import 'package:ko_lernen_app/screens/kkeunmari_screen.dart';
import 'package:ko_lernen_app/screens/satz_arcade_screen.dart';
import 'package:ko_lernen_app/screens/silben_kreuz_screen.dart';
import 'package:ko_lernen_app/screens/speed_match_screen.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:ko_lernen_app/services/course_crosswords.dart';
import 'package:ko_lernen_app/services/kkeunmari_engine.dart';
import 'package:ko_lernen_app/services/practice_history_store.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/course_activity_unavailable.dart';
import 'package:ko_lernen_app/widgets/course_game_activity.dart';
import 'package:ko_lernen_app/widgets/sori/game_reward.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/sori_speech_stubs.dart';
import 'support/sori_stage_pump.dart';

class _CourseCursor extends Fake implements CourseStudyProgress {
  _CourseCursor(this.currentUnitId, this.finished);
  @override
  final String currentUnitId;
  final Set<String> finished;
  @override
  List<String> get gameUnitIds => [currentUnitId];
  @override
  bool introduced(String id) => id == currentUnitId || finished.contains(id);
  @override
  bool studied(String id) => finished.contains(id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CourseStudyCatalog catalog;
  late Map<String, List<Vocab>> wordsByUnit;
  setUpAll(() async {
    catalog = await CourseStudyCatalog.load();
    wordsByUnit = await CourseActivityScope.loadWords();
    await KkeunmariEngine.load();
    await DataLoader.loadVocab();
  });

  Future<CourseActivityScope> restored(List<String> studied) async {
    Storage.resetForTesting();
    stubSoriSpeech();
    SharedPreferences.setMockInitialValues({
      'kl_tut_chosung': true,
      'kl_tut_silben_kreuz': true,
      'kl_tut_kkeunmari': true,
      'kl_course_study_progress_v1_local': jsonEncode({
        'version': 1,
        'storyCompleted': true,
        'units': {
          for (final id in studied)
            id: {
              'introduced': true,
              'finished': true,
              'reviewError': false,
              'answers': {},
            },
        },
        'gates': {},
      }),
    });
    await Storage.init();
    return CourseActivityScope.fromProgress(
      catalog,
      await CourseStudyProgressStore().load(catalog),
      wordsByUnit,
    );
  }

  Future<void> render(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: screen,
      ),
    );
    await pumpSoriStage(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets(
    'empty scope and incompatible L00 material never start a global game',
    (tester) async {
      final empty = await restored([]);
      for (final route in [
        '/speed_match',
        '/chosung',
        '/daily',
        '/cloze',
        '/satz_arcade',
        '/wordle',
        '/kkeunmari',
      ]) {
        await render(tester, CourseGameActivity(route: route, scope: empty));
        expect(
          find.byType(CourseActivityUnavailable),
          findsOneWidget,
          reason: route,
        );
      }
      final firstLesson = await restored(['L00.U01']);
      for (final route in [
        '/speed_match',
        '/daily',
        '/cloze',
        '/satz_arcade',
        '/wordle',
        '/kkeunmari',
      ]) {
        await render(
          tester,
          CourseGameActivity(route: route, scope: firstLesson),
        );
        expect(
          find.byType(CourseActivityUnavailable),
          findsOneWidget,
          reason: route,
        );
      }
      await render(
        tester,
        CourseGameActivity(route: '/chosung', scope: firstLesson),
      );
      final quiz = tester.widget<ChosungQuizScreen>(
        find.byType(ChosungQuizScreen),
      );
      expect(quiz.deck!.map((w) => w.korean), ['아이']);
      expect(quiz.courseArcade, isTrue);
      await close(tester);
    },
  );

  testWidgets(
    'word and sentence games receive only their taught bilingual rows',
    (tester) async {
      final scope = await restored(['L01.U01', 'L01.U02']);
      final words = scope.wordsByUnit.values
          .expand((deck) => deck)
          .map((w) => w.korean);
      await render(
        tester,
        CourseGameActivity(route: '/speed_match', scope: scope),
      );
      expect(
        tester
            .widget<SpeedMatchScreen>(find.byType(SpeedMatchScreen))
            .items!
            .map((w) => w.korean),
        unorderedEquals(words),
      );
      await render(tester, CourseGameActivity(route: '/chosung', scope: scope));
      expect(
        tester
            .widget<ChosungQuizScreen>(find.byType(ChosungQuizScreen))
            .deck!
            .map((w) => w.korean),
        unorderedEquals(words),
      );
      await render(
        tester,
        CourseGameActivity(route: '/satz_arcade', scope: scope),
      );
      expect(
        tester
            .widget<SatzArcadeScreen>(find.byType(SatzArcadeScreen))
            .items!
            .map((s) => s.id),
        scope.units.expand((u) => u.sentenceGame).map((s) => s.id),
      );
      await close(tester);
    },
  );

  for (final lang in ['de', 'en']) {
    testWidgets(
      'all 110 $lang unit boundaries retain exact word, sentence, blank and daily sources',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(lang),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: const SizedBox(key: ValueKey('context')),
          ),
        );
        final context = tester.element(find.byKey(const ValueKey('context')));
        final finished = <String>{};
        int matches = 0, sentenceUnits = 0;
        for (final unit in catalog.levels.expand((l) => l.units)) {
          final scope = CourseActivityScope.fromProgress(
            catalog,
            _CourseCursor(unit.id, finished),
            wordsByUnit,
          );
          Widget game(String route) =>
              CourseGameActivity(route: route, scope: scope).build(context);
          final allowedWords = scope.wordsByUnit.values
              .expand((deck) => deck)
              .toSet();
          final quiz = game('/chosung') as ChosungQuizScreen;
          expect(quiz.deck, isNotEmpty);
          expect(quiz.deck!.every(allowedWords.contains), isTrue);
          expect(quiz.deck!.first.id, startsWith(unit.id));
          final match = game('/speed_match');
          if (match is SpeedMatchScreen) {
            matches++;
            expect(match.items!.every(allowedWords.contains), isTrue);
            expect(
              match.items!.map((w) => w.translationFor(lang)).toSet().length,
              match.items!.length,
            );
          } else {
            expect(unit.id, 'L00.U01');
          }
          final sentence = game('/satz_arcade');
          final cloze = game('/cloze');
          final daily = game('/daily');
          if (unit.sentenceGame.isEmpty) {
            for (final screen in [sentence, cloze, daily]) {
              expect(screen, isA<CourseActivityUnavailable>());
            }
          } else {
            sentenceUnits++;
            final sentences = (sentence as SatzArcadeScreen).items!;
            final allowedSentences = scope.units
                .expand((u) => u.sentenceGame)
                .toSet();
            expect(sentences.every(allowedSentences.contains), isTrue);
            expect(sentences, containsAll(unit.sentenceGame));
            final allowedBlanks = scope.units
                .expand((u) => u.clozeGame)
                .toSet();
            final blanks = (cloze as ClozeGameScreen).items!;
            expect((daily as DailyChallengeScreen).items!, blanks);
            expect(blanks.every(allowedBlanks.contains), isTrue);
            expect(blanks, containsAll(unit.clozeGame));
            for (final item in unit.clozeGame) {
              expect(item.options(7).where(item.accepts), [item.answer]);
              expect(
                item.sentenceKo.replaceFirst(RegExp('＿+'), item.answer),
                item.fullKo,
              );
              expect(item.meaning(lang), isNotEmpty);
            }
          }
          finished.add(unit.id);
        }
        expect(finished, hasLength(110));
        expect(matches, 109);
        expect(sentenceUnits, 101);
      },
    );
  }

  for (final daily in [false, true]) {
    testWidgets(
      'guided ${daily ? 'daily' : 'cloze'} scores and rewards without scheduling a conjugated tile',
      (tester) async {
        final scope = await restored(['L01.U01']);
        final audio = stubSoriSpeech();
        final srsBefore = Storage.srsRawJson;
        final courseBefore = Storage.courseMasterySnapshotRawJson;
        await render(
          tester,
          CourseGameActivity(route: daily ? '/daily' : '/cloze', scope: scope),
        );
        final items = daily
            ? tester
                  .widget<DailyChallengeScreen>(
                    find.byType(DailyChallengeScreen),
                  )
                  .items
            : tester
                  .widget<ClozeGameScreen>(find.byType(ClozeGameScreen))
                  .items;
        expect(items!.map((item) => item.id), [
          'L01.U01.cloze.expression',
          'L01.U01.cloze.context_2',
        ]);
        expect(audio.spoken, isEmpty);
        expect(find.byKey(const Key('cloze-prompt-speak')), findsNothing);
        final remaining = [...items];
        while (remaining.isNotEmpty) {
          final item = remaining.singleWhere(
            (item) => find.text(item.answer).evaluate().isNotEmpty,
          );
          remaining.remove(item);
          await tester.tap(find.text(item.answer));
          for (var n = 0; n < 20; n++) {
            await tester.pump(const Duration(milliseconds: 150));
          }
        }
        expect(find.byType(GameOverCard), findsOneWidget);
        expect(Storage.xp, items.length * 5 + (daily ? 20 : 0));
        expect(Storage.dailyChallengeDoneToday(), daily);
        expect(Storage.srsRawJson, srsBefore);
        expect(Storage.courseMasterySnapshotRawJson, courseBefore);
        await close(tester);
      },
    );
  }

  testWidgets(
    'a wrong workbook cloze choice keeps the missing word hidden for the retry',
    (tester) async {
      final scope = await restored(['L01.U01']);
      final audio = stubSoriSpeech();
      await render(tester, CourseGameActivity(route: '/cloze', scope: scope));
      final item = scope.units.single.clozeGame.singleWhere(
        (item) => find.text(item.answer).evaluate().isNotEmpty,
      );
      await tester.tap(find.text(item.distractors.first));
      await tester.pump();
      expect(audio.spoken, isEmpty);
      expect(find.byKey(const Key('cloze-prompt-speak')), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(item.answer));
      await tester.pump();
      expect(audio.spoken, [item.fullKo]);
      await tester.pump(const Duration(seconds: 2));
      expect(Storage.xp, 0);
      await close(tester);
    },
  );

  testWidgets(
    'word chain enforces the verified course subset and retains its game reward',
    (tester) async {
      final scope = await restored(['L05.U06']);
      await render(
        tester,
        CourseGameActivity(route: '/kkeunmari', scope: scope),
      );
      final game = tester.widget<KkeunmariScreen>(find.byType(KkeunmariScreen));
      final pool = await game.poolLoader!();
      expect(KkeunmariEngine.hasChain(pool), isTrue);
      expect(
        pool.map((w) => w.word),
        everyElement(
          isIn(scope.wordsByUnit.values.single.map((w) => w.korean)),
        ),
      );
      final input = find.byType(TextField);
      await tester.enterText(input, '환자');
      tester.widget<TextField>(input).onSubmitted!('환자');
      await tester.pump();
      expect(
        find.text(AppL10n.of(tester.element(input)).kkeunmariNotInSelection),
        findsOneWidget,
      );
      await tester.enterText(input, '환불');
      tester.widget<TextField>(input).onSubmitted!('환불');
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await pumpSoriStage(tester);
      expect(Storage.gameBest('kkeunmari'), 2);
      expect(Storage.xp, 20);
      await close(tester);
    },
  );

  testWidgets(
    'guided crosswords persist replayable geometry without advancing the free puzzle index',
    (tester) async {
      tester.view.physicalSize = const Size(950, 1250);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final scope = await restored(['L11.U09']);
      await render(tester, CourseGameActivity(route: '/wordle', scope: scope));
      final game = tester.widget<SilbenKreuzScreen>(
        find.byType(SilbenKreuzScreen),
      );
      final puzzle = (await game.puzzleLoader!()).values.single.single;
      final restoredBoard = (await loadCourseCrosswordHistory([
        puzzle.id,
      ]))[puzzle.id]!;
      expect(restoredBoard.solution, puzzle.solution);
      final unused = puzzle.pool.asMap().keys.toSet();
      for (final cell in puzzle.solution.entries) {
        tester
            .widget<Semantics>(
              find.byKey(ValueKey('silben-cell-${cell.key.$1}-${cell.key.$2}')),
            )
            .properties
            .onTap!();
        await tester.pump();
        final index = unused.firstWhere((i) => puzzle.pool[i] == cell.value);
        unused.remove(index);
        tester
            .widget<Semantics>(find.byKey(ValueKey('silben-pool-$index')))
            .properties
            .onTap!();
        await tester.pump();
      }
      await pumpSoriStage(tester);
      expect(PracticeHistoryStore.load().items.single.independent, isNotNull);
      expect(Storage.gameBest('skz_c2'), 0);
      expect(Storage.xp, 30);
      await close(tester);
      final source = PracticeHistoryStore.load().items.single.source;
      await render(
        tester,
        SilbenKreuzScreen(
          review: SilbenReviewRequest(level: source.level, puzzleId: source.id),
        ),
      );
      expect(find.byKey(const ValueKey('silben-pool-0')), findsOneWidget);
      expect(Storage.xp, 30);
      await close(tester);
    },
  );
}
