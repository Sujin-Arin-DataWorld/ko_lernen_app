import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/vocab.dart';
import 'package:ko_lernen_app/screens/kkeunmari_screen.dart';
import 'package:ko_lernen_app/screens/silben_kreuz_screen.dart';
import 'package:ko_lernen_app/services/kkeunmari_engine.dart';
import 'package:ko_lernen_app/services/course_crosswords.dart'
    show courseArcadeCrosswords, restoreCourseCrosswords;
import 'package:ko_lernen_app/services/hangul_util.dart';
import 'package:ko_lernen_app/widgets/sori/chosung_hint.dart';
import 'package:ko_lernen_app/services/practice_history_store.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/tts_canonical_manifest.dart';
import 'package:ko_lernen_app/services/tts_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/course_unit_words.dart';
import 'package:ko_lernen_app/widgets/course_word_puzzles.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/sori_speech_stubs.dart';
import 'support/sori_stage_pump.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, List<Vocab>> decks;
  late List<KkeunmariWord> dictionary;

  setUpAll(() async {
    final json = jsonDecode(
      File('assets/data/course_practice_words.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    decks = json.map(
      (id, words) => MapEntry(id, [
        for (final w in words as List)
          Vocab(
            korean: w['ko'],
            voice: w['voice'] ?? 'auto',
            german: w['de'],
            english: w['en'],
            romanization: '',
            level: 'C2',
            posDe: '',
            exampleKorean: '',
            exampleGerman: '',
            topic: id,
          ),
      ]),
    );
    dictionary = await KkeunmariEngine.load();
    expect(dictionary, isNotEmpty);
  });
  setUp(() async {
    stubSoriSpeech();
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({
      'kl_tut_kkeunmari': true,
      'kl_tut_silben_kreuz': true,
    });
    await Storage.init();
  });

  test('all published word decks use only legal crossings and verified noun links with known audio', () async {
    final puzzles = <String>{};
    final chains = <String>{};
    final spoken = <(String, String)>{};
    for (final entry in decks.entries) {
      final byKo = {for (final w in entry.value) w.korean: w};
      for (final word in entry.value) {
        spoken.add((word.korean, word.voice));
      }
      final crossword = courseCrossword(entry.key, entry.value);
      if (crossword != null) {
        puzzles.add(entry.key);
        expect(crossword.words.map((w) => w.answer).toSet(), byKo.keys.toSet());
        expect(
          crossword.memberships.values.where((group) => group.length == 2),
          hasLength(2),
        );
        expect(crossword.solution.values, unorderedEquals(crossword.pool));
        for (final w in crossword.words) {
          expect(w.meaningFor('en'), byKo[w.answer]!.english);
          expect(w.meaningFor('de'), byKo[w.answer]!.german);
          expect(w.exampleKoSpoken, isEmpty);
          expect(w.voice, byKo[w.answer]!.voice);
          spoken.add((w.answer, w.voice));
        }
      }
      final source = courseWordChainSource(entry.key, entry.value);
      final pool = source.wordChainPool(dictionary);
      if (KkeunmariEngine.hasChain(pool)) {
        chains.add(entry.key);
        for (final w in pool) {
          expect(source.meaningFor(w.word, 'en'), byKo[w.word]!.english);
          expect(source.meaningFor(w.word, 'de'), byKo[w.word]!.german);
          expect(source.voices[w.word], byKo[w.word]!.voice);
          spoken.add((w.word, source.voices[w.word]!));
        }
      }
    }
    expect(decks, hasLength(110));
    expect(puzzles, {'L11.U09'});
    expect(chains, {'L05.U06', 'L07.U03'});
    for (final (word, voice) in spoken) {
      final key = TtsCacheKey.forRequest(
        voice: TtsVoicePolicy.resolve(text: word, voice: voice),
        text: word,
      );
      expect(await TtsCanonicalManifest.contains(key), isTrue, reason: word);
    }
  });

  test('all 110 cumulative scopes use taught clues, legal crossings and verified noun links', () {
    final words = <Vocab>[];
    final chainUnits = <String>[];
    final crosswordUnits = <String>[];
    final initialsByClue = <(String, String, String), String>{};
    for (final entry in decks.entries) {
      words.insertAll(0, entry.value);
      final byKo = {for (final word in words.reversed) word.korean: word};
      for (final word in entry.value) {
        for (final mode in HintMode.values) {
          expect(
            buildChosungHintPlan(word.korean, mode).revealsAnswer,
            isFalse,
            reason: word.id,
          );
        }
        for (final lang in ['de', 'en']) {
          final clue = (
            lang,
            extractChosung(word.korean),
            word.translationFor(lang).trim().toLowerCase(),
          );
          expect(
            initialsByClue.putIfAbsent(clue, () => word.korean),
            word.korean,
            reason: '$clue',
          );
        }
      }
      final source = courseWordChainSource(entry.key, words);
      final pool = source.wordChainPool(dictionary);
      for (final w in pool) {
        expect(source.voices[w.word], byKo[w.word]!.voice);
      }
      if (KkeunmariEngine.hasChain(pool)) {
        chainUnits.add(entry.key);
        final start = KkeunmariEngine.pickStart(source: pool);
        expect(
          KkeunmariEngine.nextCountFor(start.last, {start.word}, source: pool),
          greaterThan(0),
        );
        expect(pool.every((word) => byKo.containsKey(word.word)), isTrue);
      }
      final puzzles = courseArcadeCrosswords(words);
      if (puzzles.isNotEmpty) {
        crosswordUnits.add(entry.key);
      }
      for (final p in puzzles) {
        expect(p.solution.values, unorderedEquals(p.pool));
        expect(
          p.memberships.values.where((group) => group.length == 2),
          hasLength(2),
        );
        for (final w in p.words) {
          expect(w.english, byKo[w.answer]!.english);
          expect(w.german, byKo[w.answer]!.german);
          expect(w.voice, byKo[w.answer]!.voice);
          for (final (i, cell) in w.cells.indexed) {
            expect(p.solution[cell], w.answer[i]);
          }
        }
      }
      if (puzzles.isNotEmpty) {
        final sample = puzzles.first;
        expect(
          restoreCourseCrosswords([sample.id], decks)[sample.id]?.solution,
          sample.solution,
        );
      }
    }
    expect(crosswordUnits, hasLength(103));
    expect(crosswordUnits.first, 'L00.U08');
    expect(chainUnits, hasLength(101));
    expect(chainUnits.first, 'L01.U01');
  });

  Future<void> openWords(
    WidgetTester tester,
    String unitId, {
    bool games = true,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: Scaffold(
          body: ListView(
            children: [CourseUnitWords(unitId: unitId, showGames: games)],
          ),
        ),
      ),
    );
    for (var n = 0; n < 12; n++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'word chain launches the native scoped game and grants no global record',
    (tester) async {
      await openWords(tester, 'L05.U06');
      final button = find.byKey(const ValueKey('course-kkeunmari'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await pumpSoriStage(tester);
      expect(find.byType(KkeunmariScreen), findsOneWidget);
      final input = find.byType(TextField);
      final t = AppL10n.of(tester.element(input));
      await tester.enterText(input, '환자');
      tester.widget<TextField>(input).onSubmitted!('환자');
      await tester.pump();
      expect(find.text(t.kkeunmariNotInSelection), findsOneWidget);
      await tester.enterText(input, '환불');
      tester.widget<TextField>(input).onSubmitted!('환불');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1600));
      await pumpSoriStage(tester);
      expect(find.text(t.kkeunmariResultTitle), findsOneWidget);
      expect(Storage.gameBest('kkeunmari'), 0);
      expect(Storage.xp, 0);
      expect(Storage.courseMasterySnapshotRawJson, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 500));
    },
  );

  testWidgets(
    'the native three-word crossword can finish without global history or awards',
    (tester) async {
      tester.view.physicalSize = const Size(950, 1250);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await openWords(tester, 'L11.U09');
      final button = find.byKey(const ValueKey('course-silben'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await pumpSoriStage(tester);
      final screen = tester.widget<SilbenKreuzScreen>(
        find.byType(SilbenKreuzScreen),
      );
      final puzzle = (await screen.puzzleLoader!()).values.single.single;
      final unused = puzzle.pool.asMap().keys.toSet();
      for (final cell in puzzle.solution.entries) {
        final field = tester.widget<Semantics>(
          find.byKey(ValueKey('silben-cell-${cell.key.$1}-${cell.key.$2}')),
        );
        field.properties.onTap!();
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
      expect(
        find.text(
          AppL10n.of(tester.element(find.byType(SilbenKreuzScreen)))
              .wordleResultWin,
        ),
        findsOneWidget,
      );
      expect(PracticeHistoryStore.load().items, isEmpty);
      expect(Storage.gameBest('skz_c2'), 0);
      expect(Storage.xp, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 500));
    },
  );

  testWidgets(
    'disconnected, non-dictionary and lesson-only decks expose no substitution',
    (tester) async {
      for (final entry in [
        ('L01.U03', true),
        ('L06.U03', true),
        ('L05.U06', false),
      ]) {
        await openWords(tester, entry.$1, games: entry.$2);
        expect(find.byKey(const ValueKey('course-silben')), findsNothing);
        expect(find.byKey(const ValueKey('course-kkeunmari')), findsNothing);
      }
    },
  );
}
