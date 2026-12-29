import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_hub.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_catalog.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_models.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_service.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_widgets.dart';
import 'package:ko_lernen_app/features/content_learning/content_lesson_screen.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/scenario.dart';
import 'package:ko_lernen_app/models/smalltalk.dart';
import 'package:ko_lernen_app/models/smalltalk_context_case.dart';
import 'package:ko_lernen_app/screens/smalltalk_context_screen.dart';
import 'package:ko_lernen_app/services/audio_policy.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/curriculum_catalog.dart';
import 'package:ko_lernen_app/services/smalltalk_loader.dart';
import 'package:ko_lernen_app/services/smalltalk_context_catalog.dart';
import 'package:ko_lernen_app/services/local_data_lifetime.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/app_loading.dart';
import 'package:ko_lernen_app/widgets/sori/button.dart';
import 'package:ko_lernen_app/data/canonical_companion_art.dart';
import 'package:ko_lernen_app/widgets/sori/character_clip.dart';
import 'package:ko_lernen_app/widgets/sori/card.dart';
import 'package:ko_lernen_app/widgets/sori/mascot.dart';
import 'package:ko_lernen_app/widgets/sori/mascot_preference.dart';
import 'package:ko_lernen_app/widgets/sori/motion.dart';
import 'package:ko_lernen_app/widgets/sori/progress_meter.dart';
import 'package:ko_lernen_app/widgets/sori/persona_portrait.dart';
import 'support/real_fonts.dart';
import 'support/reward_preferences_platform.dart';
import 'support/sori_speech_stubs.dart';

const _title = LocalizedText(
  ko: '기분',
  de: 'Wie geht es dir heute?',
  en: 'How are you today?',
);
const _intro = LocalizedText(
  ko: '오늘 기분을 물어보세요.',
  de: 'Frage nach dem Befinden und lerne eine passende Antwort kennen.',
  en: 'Ask how someone is feeling and learn a useful response.',
);
const _phrases = [
  SmalltalkPhrase(
    id: 'p1',
    category: 'mood',
    level: 'a1',
    kind: 'question',
    ko: '오늘 기분이 어때요?',
    de: 'Wie geht es dir heute?',
    en: 'How are you feeling today?',
  ),
  SmalltalkPhrase(
    id: 'p2',
    category: 'mood',
    level: 'a1',
    kind: 'reaction',
    ko: '기분이 좋아요.',
    de: 'Mir geht es gut.',
    en: 'I feel good.',
  ),
];
const _lesson = ContentLesson(
  id: 'ui.lesson',
  kind: LearningContentKind.smalltalk,
  level: 'a1',
  topicId: 'mood',
  title: _title,
  intro: _intro,
  contentIds: ['p1', 'p2'],
  questions: [
    ContentLessonQuestion(
      id: 'q1',
      type: 'choice',
      skill: 'meaning',
      prompt: LocalizedText(
        ko: '무슨 뜻이에요?',
        de: 'Was bedeutet die Frage?',
        en: 'What does the question mean?',
      ),
      explanation: _intro,
      sourceIds: ['p1'],
      evidenceKo: '오늘 기분이 어때요?',
      options: [
        LocalizedText(
          ko: '기분',
          de: 'Nach dem Befinden fragen',
          en: 'Ask how someone feels',
        ),
        LocalizedText(
          ko: '시간',
          de: 'Nach der Uhrzeit fragen',
          en: 'Ask for the time',
        ),
      ],
    ),
    ContentLessonQuestion(
      id: 'q2',
      type: 'order',
      skill: 'sentence',
      prompt: _title,
      explanation: _intro,
      sourceIds: ['p2'],
      targetKo: '기분이 좋아요.',
    ),
  ],
);
const _listening = ContentLesson(
  id: 'ui.listening',
  kind: LearningContentKind.listening,
  level: 'a1',
  topicId: 'a1_greet',
  title: _title,
  intro: _intro,
  contentIds: ['scene'],
  questions: [
    ContentLessonQuestion(
      id: 'listen.q',
      type: 'choice',
      skill: 'situation',
      prompt: _title,
      explanation: _intro,
      sourceIds: ['scene'],
      options: [_title, _intro],
      evidenceKo: '안녕하세요.',
    ),
  ],
);
final _scenario = Scenario.fromJson({
  'id': 'scene',
  'level': 'a1',
  'title': {'ko': '인사', 'de': 'Begrüßung', 'en': 'Greetings'},
  'dialog': [
    {'speaker': 'user', 'ko': '안녕하세요.', 'de': 'Hallo.', 'en': 'Hello.'},
    {
      'speaker': 'minsu',
      'ko': '반가워요.',
      'de': 'Freut mich.',
      'en': 'Nice to meet you.',
    },
    {
      'speaker': 'user',
      'ko': '잘 지내세요?',
      'de': 'Wie geht es Ihnen?',
      'en': 'How are you?',
    },
  ],
});
const _capture = bool.fromEnvironment('CAPTURE_CONTENT_LEARNING_EVIDENCE');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await loadSoriRealFonts(materialIcons: true);
    await SmalltalkLoader.load();
    // Production boot loads these before routes are opened. Keep asset I/O
    // outside widget fakeAsync; pumpAndSettle only waits for scheduled frames.
    await CurriculumCatalog.load();
    for (final kind in LearningContentKind.values) {
      await ContentLearningCatalog.load(kind);
    }
  });
  setUp(() async {
    stubSoriSpeech();
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
    await AudioPolicy.instance.setChannelOn(SoundChannel.companion, false);
    MascotPreference.load();
  });
  testWidgets(
    'linked Small Talk expression opens its authored scene and returns',
    (tester) async {
      const sourceId = 'smalltalk_a1_0059';
      final cases = (await tester.runAsync(SmalltalkContextCatalog.load))!;
      final linked = cases.singleWhere(
        (scene) => scene.sourcePhraseIds.contains(sourceId),
      );
      final lessons = await ContentLearningCatalog.load(
        LearningContentKind.smalltalk,
      );
      final lesson = lessons.singleWhere(
        (lesson) => lesson.contentIds.contains(sourceId),
      );
      final position = lesson.contentIds.indexOf(sourceId);
      await ContentLearningService.savePosition(
        lesson,
        ContentLessonPhase.learn,
        position,
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: ContentLessonScreen(lesson: lesson, scope: [lesson]),
          onGenerateRoute: (settings) {
            expect(settings.name, '/smalltalk/context');
            final request = settings.arguments! as SmalltalkContextRequest;
            expect(request.caseId, linked.id);
            expect(request.level, linked.level);
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => SmalltalkContextScreen(
                request: request,
                loadCases: () async => cases,
              ),
            );
          },
        ),
      );
      final action = find.byKey(const ValueKey('smalltalk-linked-context'));
      await tester.pumpAndSettle();
      await _tap(tester, action);
      final contextScreen = find.byType(SmalltalkContextScreen);
      expect(contextScreen, findsOneWidget);
      Navigator.of(tester.element(contextScreen)).pop();
      await tester.pumpAndSettle();
      expect(action, findsOneWidget);
      expect(ContentLearningService.progress(lesson.id).position, position);
    },
  );
  testWidgets('goals are per level and read-only hub does not start a day', (
    tester,
  ) async {
    await _pump(
      tester,
      const ContentGoalEditor(kind: LearningContentKind.smalltalk, level: 'a1'),
    );
    await tester.tap(find.byKey(const ValueKey('content-goal-2')));
    await tester.pumpAndSettle();
    expect(ContentLearningService.goal(LearningContentKind.smalltalk, 'a1'), 2);
    expect(
      tester
          .widget<SoriButton>(find.byKey(const ValueKey('content-goal-2')))
          .variant,
      SoriButtonVariant.filled,
    );
    expect(
      tester
          .widget<SoriButton>(find.byKey(const ValueKey('content-goal-1')))
          .variant,
      SoriButtonVariant.outlined,
    );
    expect(
      ContentLearningService.goal(LearningContentKind.smalltalk, 'a2'),
      isNull,
    );
    expect(ContentLearningService.activeDaily(), isEmpty);
    await _pump(
      tester,
      ContentLearningHub(
        kind: LearningContentKind.smalltalk,
        loadLessons: () async => [_lesson],
      ),
    );
    await tester.pumpAndSettle();
    expect(ContentLearningService.activeDaily(), isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets('open today card clears yesterday at midnight without writing', (
    tester,
  ) async {
    var now = DateTime(2026, 9, 22, 23, 59, 59);
    ContentLearningService.clock = () => now;
    addTearDown(() => ContentLearningService.clock = DateTime.now);
    await ContentLearningService.setGoal(_lesson.kind, 'a1', 1);
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    final before = Storage.contentLearningRawJson;
    await _pump(tester, const ContentDailyGoals());
    expect(find.byType(ListTile), findsOneWidget);
    now = DateTime(2026, 9, 23, 0, 0, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(ListTile), findsNothing);
    expect(Storage.contentLearningRawJson, before);
  });
  testWidgets('corrupt progress shows retry instead of fresh progress', (
    tester,
  ) async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({
      Storage.contentLearningPreferenceKey: '{broken',
    });
    await Storage.init();
    await _pump(tester, const ContentDailyGoals());
    await tester.pumpAndSettle();
    expect(find.byType(ContentLearningFailure), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _pump(
      tester,
      const ContentGoalEditor(kind: LearningContentKind.smalltalk, level: 'a1'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ContentLearningFailure), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  for (final committed in [false, true]) {
    testWidgets(
      'unknown native write can retry on screen committed=$committed',
      (tester) async {
        final originalPlatform = SharedPreferencesStorePlatform.instance;
        Storage.resetForTesting();
        SharedPreferences.setMockInitialValues({});
        final platform = RewardPreferencesPlatform();
        SharedPreferencesStorePlatform.instance = platform;
        addTearDown(() {
          Storage.resetForTesting();
          SharedPreferences.setMockInitialValues({});
          SharedPreferencesStorePlatform.instance = originalPlatform;
        });
        await Storage.init();
        await ContentLearningService.startLesson(_lesson, [_lesson]);
        await _pump(
          tester,
          const ContentLessonScreen(
            lesson: _lesson,
            scope: [_lesson],
            phrases: _phrases,
          ),
        );
        await tester.pumpAndSettle();
        platform
          ..rejectKey = Storage.contentLearningPreferenceKey
          ..throwReply = true
          ..commitBeforeFailure = committed
          ..failReloadAfterWrite = true;
        await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
        expect(find.byType(ContentLearningFailure), findsOneWidget);
        expect(
          () => ContentLearningService.progress(_lesson.id),
          throwsA(isA<PreferenceOutcomeUnknownException>()),
        );
        platform
          ..unavailable = false
          ..rejectKey = null;
        await _tap(tester, find.text('Try again'));
        expect(ContentLearningService.progress(_lesson.id).position, 1);
        expect(find.text('기분이 좋아요.'), findsOneWidget);
        expect(find.byType(ContentLearningFailure), findsNothing);
        expect(ContentLearningService.progress(_lesson.id).completed, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('an old screen cannot write into a new account lifetime', (
    tester,
  ) async {
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    await _pump(
      tester,
      const ContentLessonScreen(
        lesson: _lesson,
        scope: [_lesson],
        phrases: _phrases,
      ),
    );
    await tester.pumpAndSettle();
    LocalDataLifetime.invalidate();
    await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
    expect(ContentLearningService.progress(_lesson.id).position, 0);
    expect(find.byType(ContentLearningFailure), findsOneWidget);
  });
  testWidgets('finish for today leaves study and preserves its credit', (
    tester,
  ) async {
    await ContentLearningService.setGoal(_lesson.kind, 'a1', 1);
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    await ContentLearningService.savePosition(
      _lesson,
      ContentLessonPhase.practice,
      0,
    );
    for (final question in _lesson.questions) {
      await ContentLearningService.answer(_lesson, question.id, true);
    }
    await ContentLearningService.finish(_lesson);
    final before = Storage.contentLearningRawJson;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en'),
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ContentLessonScreen(
                    lesson: _lesson,
                    scope: [_lesson],
                    phrases: _phrases,
                  ),
                ),
              ),
              child: const Text('Home fixture'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Home fixture'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Finish for today'));
    expect(find.byType(ContentLessonScreen), findsNothing);
    expect(find.text('Home fixture'), findsOneWidget);
    expect(Storage.contentLearningRawJson, before);
  });
  testWidgets(
    'source resume, wrong choice, order, result and mistake-only review',
    (tester) async {
      await ContentLearningService.setGoal(
        LearningContentKind.smalltalk,
        'a1',
        1,
      );
      await ContentLearningService.startLesson(_lesson, [_lesson]);
      await _pump(
        tester,
        const ContentLessonScreen(
          lesson: _lesson,
          scope: [_lesson],
          phrases: _phrases,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('오늘 기분이 어때요?'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
      expect(
        ContentLearningService.progress(_lesson.id).seenIds,
        contains('p1'),
      );
      await _pump(
        tester,
        const ContentLessonScreen(
          key: ValueKey('resume'),
          lesson: _lesson,
          scope: [_lesson],
          phrases: _phrases,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('기분이 좋아요.'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
      await _tap(tester, find.text('Ask for the time'));
      await _tap(tester, find.byKey(const ValueKey('content-check')));
      expect(
        ContentLearningService.progress(_lesson.id).missedQuestionIds,
        contains('q1'),
      );
      expect(
        find.byKey(const ValueKey('content-feedback-stage')),
        findsOneWidget,
      );
      expect(find.byType(Mascot), findsOneWidget);
      expect(find.text('Source passage'), findsOneWidget);
      await _tap(tester, find.byKey(const ValueKey('content-feedback-next')));
      await _tap(tester, find.text('기분이'));
      await _tap(tester, find.text('좋아요.'));
      await _tap(tester, find.byKey(const ValueKey('content-check')));
      await _tap(tester, find.byKey(const ValueKey('content-feedback-next')));
      expect(ContentLearningService.progress(_lesson.id).completed, isTrue);
      expect(
        ContentLearningService.daily(
          LearningContentKind.smalltalk,
          'a1',
        ).completedCount,
        1,
      );
      expect(find.text('Your daily goal is complete'), findsOneWidget);
      await _tap(tester, find.text('Review mistakes'));
      expect(ContentLearningService.progress(_lesson.id).practiceQuestionIds, [
        'q1',
      ]);
      await _tap(tester, find.text('Ask how someone feels'));
      await _tap(tester, find.byKey(const ValueKey('content-check')));
      await _tap(tester, find.byKey(const ValueKey('content-feedback-next')));
      expect(
        ContentLearningService.progress(_lesson.id).missedQuestionIds,
        isEmpty,
      );
      expect(
        ContentLearningService.daily(
          LearningContentKind.smalltalk,
          'a1',
        ).completedCount,
        1,
      );
    },
  );
  testWidgets(
    'listening resumes exact dialogue line and listening alone never completes',
    (tester) async {
      final spoken = <String>[];
      final voices = <String>[];
      await ContentLearningService.setGoal(
        LearningContentKind.listening,
        'a1',
        1,
      );
      await ContentLearningService.startLesson(_listening, [_listening]);
      await ContentLearningService.savePosition(
        _listening,
        ContentLessonPhase.learn,
        1,
      );
      await _pump(
        tester,
        ContentLessonScreen(
          lesson: _listening,
          scope: const [_listening],
          scenario: _scenario,
          speak: (text, {voice = 'auto'}) async {
            spoken.add(text);
            voices.add(voice);
            return true;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('반가워요.'), findsOneWidget);
      expect(
        tester.widget<SoriProgressMeter>(find.byType(SoriProgressMeter)).filled,
        2,
      );
      await _tap(tester, find.byKey(const ValueKey('listening-replay-1')));
      expect(spoken, ['반가워요.']);
      expect(voices, [_scenario.voiceForSpeaker('minsu')]);
      expect(ContentLearningService.progress(_listening.id).completed, isFalse);
      await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
      expect(ContentLearningService.progress(_listening.id).position, 2);
      expect(
        tester.widget<SoriProgressMeter>(find.byType(SoriProgressMeter)).filled,
        3,
      );
      await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
      expect(find.text('Key expressions'), findsWidgets);
      await _tap(
        tester,
        find.byKey(const ValueKey('content-listening-meaning')),
      );
      expect(
        ContentLearningService.progress(_listening.id).seenIds,
        contains('scene'),
      );
      await _tap(tester, find.byKey(const ValueKey('content-start-practice')));
      expect(
        ContentLearningService.progress(_listening.id).phase,
        ContentLessonPhase.practice,
      );
      expect(ContentLearningService.progress(_listening.id).completed, isFalse);
    },
  );
  testWidgets('learn step introduces the companion and reveals usage on tap', (
    tester,
  ) async {
    final spoken = <String>[];
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    await _pump(
      tester,
      ContentLessonScreen(
        lesson: _lesson,
        scope: const [_lesson],
        phrases: _phrases,
        speak: (text, {voice = 'auto'}) async {
          spoken.add(text);
          return true;
        },
      ),
      size: const Size(390, 844),
    );
    await tester.pumpAndSettle();
    final coach = find.byKey(const ValueKey('content-coach-tiger'));
    final player = tester.widget<CharacterClipPlayer>(coach);
    expect(player.asset, CharacterClips.tigerSitting2);
    expect(player.fallbackKind, MascotKind.tiger);
    expect(
      find.descendant(
        of: coach,
        matching: find.image(
          const AssetImage(CanonicalCompanionArt.baekhoSeated),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('그렇군요.'), findsOneWidget);
    expect(find.text('오늘 기분이 어때요?'), findsOneWidget);
    final alternative = find.text('요즘 어떻게 지내세요?');
    expect(alternative, findsNothing);
    final beforeUsage = Storage.contentLearningRawJson;
    await _tap(tester, find.text('Usage and alternatives'));
    expect(alternative, findsOneWidget);
    expect(spoken, isEmpty);
    await _tap(tester, alternative);
    expect(spoken, ['요즘 어떻게 지내세요?']);
    expect(Storage.contentLearningRawJson, beforeUsage);
    final progress = ContentLearningService.progress(_lesson.id);
    expect(progress.phase, ContentLessonPhase.learn);
    expect(progress.position, 0);
    expect(progress.answers, isEmpty);
    expect(progress.completed, isFalse);
    expect(tester.takeException(), isNull);
  });
  testWidgets('sentence card reacts while its Korean audio is playing', (
    tester,
  ) async {
    final playback = Completer<bool>();
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    await _pump(
      tester,
      ContentLessonScreen(
        lesson: _lesson,
        scope: const [_lesson],
        phrases: _phrases,
        speak: (text, {voice = 'auto'}) => playback.future,
      ),
      size: const Size(390, 844),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('content-learn-sentence')));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(SoriPulse), findsOneWidget);
    playback.complete(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(SoriPulse), findsNothing);
  });
  testWidgets('practice question stays in a visible stage near the top', (
    tester,
  ) async {
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    await _pump(
      tester,
      const ContentLessonScreen(
        lesson: _lesson,
        scope: [_lesson],
        phrases: _phrases,
      ),
      size: const Size(390, 844),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
    await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
    final stage = find.byKey(const ValueKey('content-practice-question'));
    expect(stage, findsOneWidget);
    final question = _lesson.questions.first;
    expect(
      find.descendant(of: stage, matching: find.text(question.prompt.en)),
      findsOneWidget,
    );
    final stageBounds = tester.getRect(stage);
    expect(stageBounds.top, inInclusiveRange(0, 280));
    expect(stageBounds.bottom, lessThanOrEqualTo(844));
    final meter = tester.widget<SoriProgressMeter>(
      find.byType(SoriProgressMeter),
    );
    expect(meter.filled, 1);
    expect(meter.total, _lesson.questions.length);
    final thinking = find.byKey(const ValueKey('content-thinking-tiger'));
    final player = tester.widget<CharacterClipPlayer>(thinking);
    expect(player.asset, CharacterClips.tigerThinking);
    expect(player.fallbackKind, MascotKind.tiger);
    expect(player.fallbackEmotion, MascotEmotion.thinking);
    expect(
      find.descendant(
        of: thinking,
        matching: find.image(
          const AssetImage(CanonicalCompanionArt.baekhoGuide),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Your turn'), findsOneWidget);
    final check = find.byKey(const ValueKey('content-check'));
    expect(tester.widget<SoriButton>(check).onTap, isNull);
    expect(
      ContentLearningService.progress(_lesson.id).phase,
      ContentLessonPhase.practice,
    );
    final beforeSelection = Storage.contentLearningRawJson;
    final option = find.byKey(
      ValueKey('content-option-${question.correctIndex}'),
    );
    expect(tester.widget<SoriCard>(option).selected, isFalse);
    await _tap(tester, option);
    expect(tester.widget<SoriCard>(option).selected, isTrue);
    expect(tester.widget<SoriButton>(check).onTap, isNotNull);
    expect(Storage.contentLearningRawJson, beforeSelection);
    expect(ContentLearningService.progress(_lesson.id).answers, isEmpty);
    expect(
      find.descendant(of: stage, matching: find.text(question.prompt.en)),
      findsOneWidget,
    );
    await _tap(tester, check);
    expect(
      find.byKey(const ValueKey('content-feedback-stage')),
      findsOneWidget,
    );
    expect(
      ContentLearningService.progress(_lesson.id).answers[question.id],
      isTrue,
    );
    expect(ContentLearningService.progress(_lesson.id).completed, isFalse);
    expect(tester.takeException(), isNull);
  });
  testWidgets('autoplay ignores a late completion after pause', (tester) async {
    await ContentLearningService.startLesson(_listening, [_listening]);
    final playback = Completer<bool>();
    await _pump(
      tester,
      ContentLessonScreen(
        lesson: _listening,
        scope: const [_listening],
        scenario: _scenario,
        speak: (text, {voice = 'auto'}) => playback.future,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play from here'));
    await tester.pump();
    expect(find.text('Pause'), findsWidgets);
    await tester.tap(find.text('Pause').first);
    await tester.pump();
    playback.complete(true);
    await tester.pumpAndSettle();
    expect(ContentLearningService.progress(_listening.id).position, 0);
    expect(ContentLearningService.progress(_listening.id).completed, isFalse);
  });
  for (final lesson in [_lesson, _listening]) {
    testWidgets(
      'completed ${lesson.kind.name} can replay sources without new credit',
      (tester) async {
        await ContentLearningService.setGoal(lesson.kind, lesson.level, 1);
        await ContentLearningService.startLesson(lesson, [lesson]);
        await ContentLearningService.savePosition(
          lesson,
          ContentLessonPhase.practice,
          0,
        );
        for (final question in lesson.questions) {
          await ContentLearningService.answer(lesson, question.id, false);
        }
        await ContentLearningService.finish(lesson);
        final before = ContentLearningService.progress(lesson.id);
        await _pump(
          tester,
          ContentLessonScreen(
            lesson: lesson,
            scope: [lesson],
            phrases: _phrases,
            scenario: lesson.kind == LearningContentKind.listening
                ? _scenario
                : null,
          ),
        );
        await tester.pumpAndSettle();
        await _tap(tester, find.byKey(const ValueKey('content-learn-again')));
        expect(
          find.text(
            lesson.kind == LearningContentKind.listening
                ? '안녕하세요.'
                : '오늘 기분이 어때요?',
          ),
          findsOneWidget,
        );
        final after = ContentLearningService.progress(lesson.id);
        expect(after.phase, ContentLessonPhase.learn);
        expect(after.position, 0);
        expect(after.completedAt, before.completedAt);
        expect(after.missedQuestionIds, before.missedQuestionIds);
        expect(
          ContentLearningService.daily(
            lesson.kind,
            lesson.level,
          ).completedCount,
          1,
        );
      },
    );
  }
  testWidgets('next card starts at the heading after a long accessible card', (
    tester,
  ) async {
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    await _pump(
      tester,
      const ContentLessonScreen(
        lesson: _lesson,
        scope: [_lesson],
        phrases: _phrases,
      ),
      locale: 'de',
      size: const Size(320, 640),
      scale: 2,
    );
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('content-learn-next'));
    final translation = find.text('Übersetzung zeigen');
    await tester.ensureVisible(translation);
    await tester.pumpAndSettle();
    final beforeTranslation = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .pixels;
    await tester.tap(translation);
    await tester.pumpAndSettle();
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      beforeTranslation,
    );
    await tester.scrollUntilVisible(
      next,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      greaterThan(100),
    );
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels,
      0,
    );
    final heading = tester.getRect(find.text('Lernen'));
    expect(heading.top, greaterThanOrEqualTo(0));
    expect(heading.bottom, lessThan(640));
    expect(tester.takeException(), isNull);
  });
  testWidgets('feedback next stops pending source audio', (tester) async {
    await ContentLearningService.startLesson(_lesson, [_lesson]);
    await ContentLearningService.savePosition(
      _lesson,
      ContentLessonPhase.practice,
      0,
    );
    final playback = Completer<bool>();
    await _pump(
      tester,
      ContentLessonScreen(
        lesson: _lesson,
        scope: const [_lesson],
        phrases: _phrases,
        speak: (text, {voice = 'auto'}) => playback.future,
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Ask how someone feels'));
    await _tap(tester, find.byKey(const ValueKey('content-check')));
    await _tap(tester, find.text('Listen'));
    expect(find.text('Pause'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('content-feedback-next')));
    playback.complete(false);
    await tester.pumpAndSettle();
    expect(find.text('Pause'), findsNothing);
    expect(find.text('Source passage'), findsNothing);
    expect(
      find.text('The audio could not be played. Tap Listen to try again.'),
      findsNothing,
    );
    expect(ContentLearningService.progress(_lesson.id).position, 1);
  });
  testWidgets(
    'late listening completion cannot repopulate reset account data',
    (tester) async {
      await ContentLearningService.startLesson(_listening, [_listening]);
      final playback = Completer<bool>();
      await _pump(
        tester,
        ContentLessonScreen(
          lesson: _listening,
          scope: const [_listening],
          scenario: _scenario,
          speak: (text, {voice = 'auto'}) => playback.future,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play from here'));
      await tester.pump();
      await Storage.resetAll();
      expect(Storage.contentLearningRawJson, isEmpty);
      playback.complete(true);
      await tester.pumpAndSettle();
      expect(Storage.contentLearningRawJson, isEmpty);
      expect(
        ContentLearningService.progress(_listening.id).lastUpdatedAt,
        isNull,
      );
      expect(ContentLearningService.activeDaily(), isEmpty);
    },
  );
  testWidgets('whole dialogue opens expressions without completing practice', (
    tester,
  ) async {
    await ContentLearningService.startLesson(_listening, [_listening]);
    final spoken = <String>[];
    await _pump(
      tester,
      ContentLessonScreen(
        lesson: _listening,
        scope: const [_listening],
        scenario: _scenario,
        speak: (text, {voice = 'auto'}) async {
          spoken.add(text);
          return true;
        },
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Play from here'));
    expect(spoken, _scenario.dialog.map((line) => line.ko).toList());
    expect(find.text('Key expressions'), findsOneWidget);
    expect(ContentLearningService.progress(_listening.id).position, 3);
    expect(ContentLearningService.progress(_listening.id).completed, isFalse);
  });
  for (final chatCase in const [
    (size: Size(390, 844), scale: 1.0, locale: 'en'),
    (size: Size(320, 640), scale: 2.0, locale: 'de'),
    (size: Size(720, 1024), scale: 1.3, locale: 'de'),
  ]) {
    testWidgets(
      'chat retains earlier turns, partner portrait and neutral learner through pause and resume ${chatCase.size} ${chatCase.scale}',
      (tester) async {
        final scene = Scenario.fromJson({
          'id': 'scene',
          'level': 'a1',
          'playerCharacterId': 'andrea',
          'title': {'ko': '주말', 'de': 'Wochenende', 'en': 'Weekend'},
          'dialog': [
            {'speaker': 'minho', 'ko': '이번 토요일에 같이 요리할까?'},
            {'speaker': 'user', 'ko': '좋아. 뭐 만들까?'},
            {'speaker': 'minho', 'ko': '김치볶음밥은 어때?'},
          ],
        });
        final playback = <Completer<bool>>[];
        final voices = <String>[];
        await ContentLearningService.startLesson(_listening, [_listening]);
        await _pump(
          tester,
          ContentLessonScreen(
            lesson: _listening,
            scope: const [_listening],
            scenario: scene,
            speak: (text, {voice = 'auto'}) {
              voices.add(voice);
              final result = Completer<bool>();
              playback.add(result);
              return result.future;
            },
          ),
          size: chatCase.size,
          scale: chatCase.scale,
          locale: chatCase.locale,
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('content-listening-autoplay')),
        );
        await tester.pumpAndSettle();
        expect(find.text(scene.dialog[0].ko), findsOneWidget);
        playback[0].complete(true);
        await tester.pumpAndSettle();
        expect(find.text(scene.dialog[0].ko), findsOneWidget);
        expect(find.text(scene.dialog[1].ko), findsOneWidget);
        expect(find.text('Andrea'), findsNothing);
        expect(
          find.text(chatCase.locale == 'en' ? 'You' : 'Du'),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('listening-learner-role-1')),
          findsOneWidget,
        );
        expect(
          tester
              .widgetList<SoriPersonaPortrait>(find.byType(SoriPersonaPortrait))
              .map((p) => p.characterId),
          allOf(contains('minho'), isNot(contains('andrea'))),
        );
        await tester.tap(
          find.byKey(const ValueKey('content-listening-autoplay')),
        );
        await tester.pumpAndSettle();
        playback[1].complete(true);
        await tester.pumpAndSettle();
        expect(ContentLearningService.progress(_listening.id).position, 1);
        expect(find.text(scene.dialog[0].ko), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('content-listening-autoplay')),
        );
        await tester.pumpAndSettle();
        playback[2].complete(true);
        await tester.pumpAndSettle();
        playback[3].complete(true);
        await tester.pumpAndSettle();
        expect(voices, ['minho', 'andrea', 'andrea', 'minho']);
        for (final line in scene.dialog) {
          expect(find.text(line.ko), findsWidgets);
        }
        expect(ContentLearningService.progress(_listening.id).position, 3);
        expect(
          ContentLearningService.progress(_listening.id).completed,
          isFalse,
        );
        await _tap(
          tester,
          find.byKey(const ValueKey('content-listening-meaning')),
        );
        expect(
          find.byKey(const ValueKey('content-start-practice')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('loading, failure retry and empty are distinct', (tester) async {
    final pending = Completer<List<ContentLesson>>();
    await _pump(
      tester,
      ContentLearningHub(
        kind: LearningContentKind.listening,
        loadLessons: () => pending.future,
      ),
    );
    await tester.pump();
    expect(find.byType(AppLoading), findsOneWidget);
    pending.completeError(StateError('load failure'));
    await tester.pumpAndSettle();
    expect(find.byType(ContentLearningFailure), findsOneWidget);
    var attempts = 0;
    await _pump(
      tester,
      ContentLearningHub(
        key: const ValueKey('retry'),
        kind: LearningContentKind.listening,
        loadLessons: () async {
          attempts++;
          if (attempts == 1) {
            throw StateError('once');
          }
          return [];
        },
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Try again'));
    expect(attempts, 2);
    expect(
      find.text('No lessons are available for this level yet.'),
      findsOneWidget,
    );
  });
  for (final language in ['de', 'en']) {
    for (final size in [
      const Size(390, 844),
      const Size(1024, 768),
      const Size(1024, 1366),
    ]) {
      testWidgets(
        'goal layout and evidence $language ${size.width}x${size.height}',
        (tester) async {
          await _pump(
            tester,
            ContentLearningHub(
              kind: LearningContentKind.smalltalk,
              loadLessons: () async => [_lesson],
            ),
            locale: language,
            size: size,
          );
          await tester.pumpAndSettle();
          _expectBalancedAction(tester, 'content-goal-2', size);
          expect(tester.takeException(), isNull);
          if (_capture) {
            await _save(
              tester,
              'content-first-goal-$language-${_evidenceSize(size)}.png',
            );
          }
          await _pump(
            tester,
            const ContentGoalSettingsScreen(),
            locale: language,
            size: size,
          );
          await tester.pumpAndSettle();
          _expectBalancedAction(tester, 'content-goal-2', size);
          expect(tester.takeException(), isNull);
          if (_capture) {
            await _save(
              tester,
              'content-goal-settings-$language-${_evidenceSize(size)}.png',
            );
          }
        },
      );
      testWidgets('layout and evidence $language ${size.width}x${size.height}', (
        tester,
      ) async {
        await ContentLearningService.setGoal(
          LearningContentKind.smalltalk,
          'a1',
          2,
        );
        await ContentLearningService.startLesson(_lesson, [_lesson]);
        await _pump(
          tester,
          const ContentLessonScreen(
            lesson: _lesson,
            scope: [_lesson],
            phrases: _phrases,
          ),
          locale: language,
          size: size,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        _expectBalancedAction(tester, 'content-learn-next', size);
        if (_capture) {
          await tester.runAsync(
            () => precacheImage(
              const AssetImage(Mascot.kTigerAsset),
              tester.element(find.byType(ContentLessonScreen)),
            ),
          );
          await tester.pump();
          await _save(
            tester,
            'content-learning-$language-${_evidenceSize(size)}.png',
          );
        }
        await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
        await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
        expect(tester.takeException(), isNull);
        _expectBalancedAction(tester, 'content-check', size);
        if (_capture) {
          await _save(
            tester,
            'content-practice-$language-${_evidenceSize(size)}.png',
          );
        }
        await _tap(
          tester,
          find.text(_lesson.questions.first.options[1].pick(language)),
        );
        await _tap(tester, find.byKey(const ValueKey('content-check')));
        if (_capture) {
          await _save(
            tester,
            'content-feedback-$language-${_evidenceSize(size)}.png',
          );
        }
        await _tap(tester, find.byKey(const ValueKey('content-feedback-next')));
        await _tap(tester, find.text('기분이'));
        await _tap(tester, find.text('좋아요.'));
        await _tap(tester, find.byKey(const ValueKey('content-check')));
        await _tap(tester, find.byKey(const ValueKey('content-feedback-next')));
        expect(ContentLearningService.progress(_lesson.id).completed, isTrue);
        final strings = AppL10n.of(
          tester.element(find.byType(ContentLessonScreen)),
        );
        expect(find.text(strings.contentLearningTodayDone), findsOneWidget);
        expect(find.text(strings.contentLearningEndToday), findsOneWidget);
        expect(
          find.text(strings.contentLearningReviewMistakes),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('content-result-stage')),
          findsOneWidget,
        );
        expect(find.byType(SoriProgressMeter), findsOneWidget);
        expect(tester.takeException(), isNull);
        _expectBalancedAction(tester, 'content-result-exit', size);
        final heading = tester.getRect(
          find.text(strings.contentLearningTodayDone),
        );
        expect(
          heading.center.dy,
          greaterThan(size.height * .25),
          reason:
              'Result text must use the body instead of clustering at the top.',
        );
        expect(heading.center.dy, lessThan(size.height * .65));
        if (_capture) {
          await _save(
            tester,
            'content-result-$language-${_evidenceSize(size)}.png',
          );
          await _pump(
            tester,
            ContentLearningHub(
              kind: LearningContentKind.smalltalk,
              loadLessons: () async => [_lesson],
            ),
            locale: language,
            size: size,
          );
          await tester.pumpAndSettle();
          await _save(
            tester,
            'content-hub-$language-${_evidenceSize(size)}.png',
          );
        }
        await ContentLearningService.startLesson(_listening, [_listening]);
        await _pump(
          tester,
          ContentLessonScreen(
            lesson: _listening,
            scope: const [_listening],
            scenario: _scenario,
          ),
          locale: language,
          size: size,
        );
        await tester.pumpAndSettle();
        _expectBalancedAction(tester, 'content-learn-next', size);
        expect(tester.takeException(), isNull);
        if (_capture) {
          await _save(
            tester,
            'content-listening-$language-${_evidenceSize(size)}.png',
          );
        }
      });
    }
  }
  testWidgets(
    'large German text keeps source actions reachable on narrow display',
    (tester) async {
      await ContentLearningService.startLesson(_lesson, [_lesson]);
      await _pump(
        tester,
        const ContentLessonScreen(
          lesson: _lesson,
          scope: [_lesson],
          phrases: _phrases,
        ),
        locale: 'de',
        size: const Size(320, 640),
        scale: 2,
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(const ValueKey('content-learn-next')));
      expect(ContentLearningService.progress(_lesson.id).position, 1);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('goal choices remain reachable in narrow large-text layouts', (
    tester,
  ) async {
    await _pump(
      tester,
      const ContentGoalSettingsScreen(),
      locale: 'de',
      size: const Size(320, 640),
      scale: 2,
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('content-goal-0')));
    expect(ContentLearningService.goal(_lesson.kind, 'a1'), 0);
    expect(tester.takeException(), isNull);
  });
}

String _evidenceSize(Size size) => size.height == 1366
    ? '${size.width.toInt()}x${size.height.toInt()}'
    : '${size.width.toInt()}';

void _expectBalancedAction(WidgetTester tester, String key, Size size) {
  final action = tester.getRect(find.byKey(ValueKey(key)));
  expect(
    action.center.dy,
    greaterThan(size.height * .55),
    reason:
        'The primary action should follow the learning content in the lower viewport.',
  );
  expect(action.bottom, lessThanOrEqualTo(size.height - 8));
  for (final scroll in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  )) {
    expect(
      scroll.position.maxScrollExtent,
      lessThanOrEqualTo(1),
      reason:
          'Short normal-size content should fit in one viewport. ${scroll.position}',
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  String locale = 'en',
  Size size = const Size(390, 844),
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: Locale(locale),
      localizationsDelegates: AppL10n.localizationsDelegates,
      supportedLocales: AppL10n.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: RepaintBoundary(
        key: const ValueKey('evidence'),
        // Distinct lessons enter distinct routes in the app. Do not retain the
        // previous lesson State when replacing this test route.
        child: Scaffold(
          body: child is ContentLessonScreen
              ? KeyedSubtree(key: ValueKey(child.lesson.id), child: child)
              : child,
        ),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('evidence')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('docs/screenshots/content-learning/$name');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}
