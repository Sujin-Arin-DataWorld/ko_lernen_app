import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/screens/cloze_game_screen.dart';
import 'package:ko_lernen_app/screens/chosung_quiz_screen.dart';
import 'package:ko_lernen_app/screens/quest_engines/quest_models.dart';
import 'package:ko_lernen_app/screens/quest_engines/quest_flow.dart';
import 'package:ko_lernen_app/screens/quest_engines/satz_bauen_quest.dart';
import 'package:ko_lernen_app/screens/speed_match_screen.dart';
import 'package:ko_lernen_app/services/satz_loader.dart';
import 'package:ko_lernen_app/services/cloze_loader.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/widgets/course_sentence_game_button.dart';
import 'package:ko_lernen_app/widgets/course_cloze_game_button.dart';
import 'package:ko_lernen_app/widgets/course_reading_cards.dart';
import 'package:ko_lernen_app/widgets/course_study_exercise.dart';
import 'package:ko_lernen_app/widgets/course_unit_words.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/sori_speech_stubs.dart';

class _WordBundle extends CachingAssetBundle {
  final words = File('assets/data/course_practice_words.json')
      .readAsStringSync();
  @override
  Future<String> loadString(String key, {bool cache = true}) async => words;
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    stubSoriSpeech();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });
  Future<void> render(WidgetTester tester, Widget content) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: Scaffold(
          body: DefaultAssetBundle(bundle: _WordBundle(), child: content),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('word meanings appear before either game is offered', (
    tester,
  ) async {
    final heard = <CourseStudyAudio>[];
    await render(
      tester,
      CourseUnitWords(
        unitId: 'L10.U02',
        showGames: false,
        speak: (line, _) async {
          heard.add(line);
          return true;
        },
      ),
    );
    expect(find.text('가구'), findsOneWidget);
    expect(find.text('household'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(ListTile, '가구'),
        matching: find.byIcon(Icons.volume_up_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(heard.single.textKo, '가구');
    expect(heard.single.voice, 'auto');
    expect(find.byKey(const ValueKey('course-word-pairs')), findsNothing);
    expect(find.byKey(const ValueKey('course-first-sounds')), findsNothing);
  });

  for (final pairs in [true, false]) {
    testWidgets(
      'a taught unit opens only its own words in ${pairs ? "pairs" : "initials"}',
      (tester) async {
        await render(
          tester,
          const CourseUnitWords(unitId: 'L10.U02', showGames: true),
        );
        final t = await AppL10n.delegate.load(const Locale('en'));
        expect(find.text(t.courseUnitWordGameScope), findsOneWidget);
        await tester.tap(
          find.byKey(
            ValueKey(pairs ? 'course-word-pairs' : 'course-first-sounds'),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        final words = pairs
            ? tester
                  .widget<SpeedMatchScreen>(find.byType(SpeedMatchScreen))
                  .items!
            : tester
                  .widget<ChosungQuizScreen>(find.byType(ChosungQuizScreen))
                  .deck!;
        expect(words.map((w) => w.korean), ['인구', '가구', '비율']);
        expect(words.map((w) => w.level), everyElement('C1'));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      },
    );
  }

  testWidgets('reading-first and model-first follow the selected card', (
    tester,
  ) async {
    final spoken = <String>[];
    final cards = [
      for (final (word, mode) in [('거미', 'read_first'), ('서울역', 'model_first')])
        CourseStudyReading.fromJson({
          'text': word,
          'mode': mode,
          'audio': [
            {'textKo': word, 'voice': 'female', 'speaker': '낭독', 'pauseMs': 0},
          ],
        }),
    ];
    await render(
      tester,
      CourseReadingCards(
        readings: cards,
        speak: (line, _) async {
          spoken.add(line.textKo);
          return true;
        },
      ),
    );
    expect(find.byType(CourseStudyAudioButtons), findsNothing);
    await tester.tap(find.text('Check the pronunciation'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CourseStudyAudioButtons>(find.byType(CourseStudyAudioButtons))
          .lines
          .single
          .textKo,
      '거미',
    );
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('Listen first, then say the word aloud.'), findsOneWidget);
    expect(
      tester
          .widget<CourseStudyAudioButtons>(find.byType(CourseStudyAudioButtons))
          .lines
          .single
          .textKo,
      '서울역',
    );
    expect(spoken, isEmpty);
  });

  testWidgets('the native cloze round receives only its taught example', (
    tester,
  ) async {
    const example = ClozeItem(
      id: 'L01.U03.cloze.expression',
      level: 'a1',
      fullKo: '지금 뭐 해요?',
      sentenceKo: '＿＿＿ 뭐 해요?',
      answer: '지금',
      de: 'Was machst du gerade?',
      en: 'What are you doing now?',
      distractors: ['뭐', '해요'],
    );
    await render(tester, const CourseClozeGameButton(items: [example]));
    await tester.tap(find.byKey(const ValueKey('course-cloze-game')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    final screen = tester.widget<ClozeGameScreen>(find.byType(ClozeGameScreen));
    expect(screen.items!.single.id, example.id);
    expect(screen.courseSentencePractice, isTrue);
    final t = await AppL10n.delegate.load(const Locale('en'));
    expect(find.text(t.courseClozeMeaningInstruction), findsOneWidget);
    expect(find.byKey(const Key('cloze-group-filter')), findsNothing);
  });

  testWidgets('a taught alternative order earns credit on the first attempt', (
    tester,
  ) async {
    final catalog = CourseStudyCatalog.fromJson(
      jsonDecode(File(CourseStudyCatalog.assetPath).readAsStringSync()),
      jsonDecode(
        File(CourseStudyCatalog.storyPath).readAsStringSync(),
      )['introduction'],
    );
    final example = catalog.unit('L01.U05')!.sentenceGame.first;
    final saved = <bool>[];
    await render(
      tester,
      CourseSentenceGameButton(
        items: [example],
        onResult: (ok) async => saved.add(ok),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('course-sentence-game')));
    await tester.pumpAndSettle();
    for (final tile in ['어디에', '지갑이', '있어요', '?']) {
      final target = find.byWidgetPredicate(
        (w) => w is SoriWordTile && w.label == tile,
      );
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pump();
    }
    final t = await AppL10n.delegate.load(const Locale('en'));
    final submit = find.text(t.questCheckAnswer);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    expect(saved, [true]);
  });

  testWidgets('a miss on the first sentence survives a correct last sentence', (
    tester,
  ) async {
    final saved = <bool>[];
    final items = [
      for (final ko in ['지금 뭐 해요?', '영화를 봐요.'])
        SatzSentence(
          id: ko,
          level: 'a1',
          targetKo: ko,
          promptDe: 'Was machst du?',
          promptEn: 'What are you doing?',
          distractors: const [],
        ),
    ];
    await render(
      tester,
      CourseSentenceGameButton(
        items: items,
        onResult: (ok) async => saved.add(ok),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('course-sentence-game')));
    await tester.pumpAndSettle();
    for (final passed in [false, true]) {
      final quest = tester.widget<SatzBauenQuest>(find.byType(SatzBauenQuest));
      quest.onComplete(QuestResult(passed: passed, firstTry: passed));
      await tester.pump();
      tester.widget<SatzBauenQuest>(find.byType(SatzBauenQuest)).onContinue!();
      await tester.pump();
    }
    expect(saved, isNotEmpty);
    expect(saved, everyElement(false));
    expect(find.byType(SatzBauenQuest), findsNothing);
  });
}
