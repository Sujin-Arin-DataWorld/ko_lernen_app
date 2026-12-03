import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ko_lernen_app/config/tester_feedback_feature.dart';
import 'package:ko_lernen_app/data/milestone.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/feedback_completion.dart';
import 'package:ko_lernen_app/models/hanok_competence.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/screens/sori_stage/sori_stage_today_screen.dart';

import 'package:ko_lernen_app/services/content_feedback_service.dart';
import 'package:ko_lernen_app/services/decoration_reward_service.dart';
import 'package:ko_lernen_app/services/mission_recommender.dart';
import 'package:ko_lernen_app/services/sound_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/today_learning_snapshot.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/button.dart';
import 'package:ko_lernen_app/widgets/sori/content_feedback_card.dart';
import 'package:ko_lernen_app/widgets/sori/milestone_celebration.dart';
import 'package:ko_lernen_app/widgets/sori/progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Storage.resetForTesting();
    DecorationRewardService.resetForTesting();
    await Storage.init();
  });

  testWidgets(
    'milestone celebration renders optional feedback before Continue',
    (tester) async {
      const sensitiveVocabularyId = 'private-vocabulary-id-42';
      const sensitiveHistory = 'all seven earlier streak dates';
      final completion = FeedbackCompletion.milestone(
        createId: () => 'milestone-widget-completion',
        milestoneId: 'streak_7',
        milestoneType: 'streak',
        value: 7,
      );

      await tester.pumpWidget(
        _feedbackHost(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  key: const Key('open-milestone-celebration'),
                  onPressed: () => showMilestoneCelebration(
                    context,
                    const Milestone(MilestoneType.streak, 7),
                    feedbackContext: completion.context,
                  ),
                  child: const Text('Open milestone'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('open-milestone-celebration')));
      await tester.pump();

      expect(find.byType(ContentFeedbackCard), findsOneWidget);
      expect(find.byType(SoriProgressBar), findsNothing);
      final context = tester
          .widget<ContentFeedbackCard>(find.byType(ContentFeedbackCard))
          .feedbackContext;
      expect(context.contentType, 'milestone');
      expect(context.contentId, 'streak_7');
      expect(context.contentLabel, 'milestone');
      expect(context.scoreSummary, 'type:streak; value:7');
      expect(
        context.toWire().values.whereType<String>(),
        isNot(contains(sensitiveVocabularyId)),
      );
      expect(
        context.toWire().values.whereType<String>(),
        isNot(contains(sensitiveHistory)),
      );

      final continueButton = tester.widget<SoriButton>(
        find.byKey(const Key('milestone-celebration-continue')),
      );
      expect(continueButton.onTap, isNotNull);
      continueButton.onTap!();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(ContentFeedbackCard), findsNothing);
    },
  );

  testWidgets(
    'Home persists only the displayed top milestone and presents the next one later',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'kl_tut_home_tour': true,
        'kl_motivation_asked': true,
        'kl_streak_days': 3,
        'kl_xp': 400,
      });
      Storage.resetForTesting();
      await Storage.init();

      await tester.pumpWidget(_feedbackHost(_today()));
      await _pumpUntilMilestoneIsStored(tester);

      expect(Storage.celebratedMilestones.toSet(), {'streak_3'});
      expect(find.byType(ContentFeedbackCard), findsOneWidget);
      expect(
        tester
            .widget<ContentFeedbackCard>(find.byType(ContentFeedbackCard))
            .feedbackContext
            .scoreSummary,
        'type:streak; value:3',
      );

      tester
          .widget<SoriButton>(
            find.byKey(const Key('milestone-celebration-continue')),
          )
          .onTap!();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      await tester.pumpWidget(_feedbackHost(_today()));
      await _pumpUntilMilestoneIsStored(tester, expectedCount: 2);

      expect(Storage.celebratedMilestones.toSet(), {'streak_3', 'level_5'});
      await tester.tap(find.byKey(const Key('milestone-seal-feedback')));
      await tester.pumpAndSettle();
      expect(find.byType(ContentFeedbackCard), findsOneWidget);
      expect(
        tester
            .widget<ContentFeedbackCard>(find.byType(ContentFeedbackCard))
            .feedbackContext
            .scoreSummary,
        'type:level; value:5',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('hidden Today never consumes or presents a loaded milestone', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'kl_tut_home_tour': true,
      'kl_streak_days': 3,
    });
    Storage.resetForTesting();
    await Storage.init();
    final firstLoad = Completer<SoriStageProgressionSnapshot>();
    var loads = 0;
    Future<SoriStageProgressionSnapshot> load() {
      loads++;
      return loads == 1 ? firstLoad.future : Future.value(_snapshot());
    }

    final active = ValueNotifier<bool>(true);
    addTearDown(active.dispose);
    await tester.pumpWidget(
      _feedbackHost(
        ValueListenableBuilder<bool>(
          valueListenable: active,
          builder: (context, isActive, _) => SoriStageTodayScreen(
            loadSnapshot: load,
            now: () => DateTime(2026, 8, 14, 9),
            enableMilestoneCelebrations: true,
            active: isActive,
          ),
        ),
      ),
    );

    await tester.pump();
    active.value = false;
    await tester.pump();
    firstLoad.complete(_snapshot());
    await tester.pump(const Duration(milliseconds: 500));

    expect(Storage.celebratedMilestones, isEmpty);
    expect(Storage.pendingBoxes, isEmpty);
    expect(find.byType(ContentFeedbackCard), findsNothing);

    active.value = true;
    await tester.pump();
    await _pumpUntilMilestoneIsStored(tester);
    expect(loads, 2);
    expect(Storage.celebratedMilestones, ['streak_3']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });

  Future<void> openMilestone(
    WidgetTester tester,
    Milestone milestone,
    Key key,
  ) async {
    final completion = FeedbackCompletion.milestone(
      createId: () => 'w-${milestone.id}',
      milestoneId: milestone.id,
      milestoneType: milestone.type.name,
      value: milestone.value,
    );
    await tester.pumpWidget(
      _feedbackHost(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                key: key,
                onPressed: () => showMilestoneCelebration(
                  context,
                  milestone,
                  feedbackContext: completion.context,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(key));
    await tester.pump();
  }

  testWidgets('SoundService.levelUp은 level 마일스톤에서만 불린다', (tester) async {
    final played = <String>[];
    SoundService.playImpl = played.add;
    addTearDown(SoundService.resetForTesting);
    await openMilestone(
      tester,
      const Milestone(MilestoneType.level, 5),
      const Key('open-level-celebration'),
    );
    expect(played, ['sfx/levelup.wav']);
    played.clear();
    // 첫 축하 시트가 남아 두 번째 버튼 탭을 가리지 않도록 트리를 완전히 갈아치운다.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await openMilestone(
      tester,
      const Milestone(MilestoneType.streak, 7),
      const Key('open-streak-celebration'),
    );
    expect(played, isEmpty, reason: 'streak 마일스톤은 levelUp SFX를 내면 안 된다');
  });
}

Future<void> _pumpUntilMilestoneIsStored(
  WidgetTester tester, {
  int expectedCount = 1,
}) async {
  for (var attempt = 0; attempt < 30; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (Storage.celebratedMilestones.length == expectedCount &&
        (find.byType(ContentFeedbackCard).evaluate().isNotEmpty ||
            find
                .byKey(const Key('milestone-seal-close'))
                .evaluate()
                .isNotEmpty)) {
      return;
    }
  }
  expect(Storage.celebratedMilestones, hasLength(expectedCount));
  expect(find.byType(ContentFeedbackCard), findsOneWidget);
}

Widget _feedbackHost(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light,
  locale: const Locale('en'),
  supportedLocales: AppL10n.supportedLocales,
  localizationsDelegates: AppL10n.localizationsDelegates,
  builder: (context, routeChild) => ContentFeedbackControllerScope(
    featureGate: const TesterFeedbackFeatureGate(enabled: true),
    submitFeedback: (_, __) async => const ContentFeedbackSubmitResult(
      status: ContentFeedbackSubmitStatus.accepted,
    ),
    resumePending: () async => const ContentFeedbackResumeResult(),
    child: routeChild ?? const SizedBox.shrink(),
  ),
  home: child,
);

Widget _today() => SoriStageTodayScreen(
  loadSnapshot: () async => _snapshot(),
  now: () => DateTime(2026, 8, 14, 9),
  enableMilestoneCelebrations: true,
);

SoriStageProgressionSnapshot _snapshot() => SoriStageProgressionSnapshot(
  today: const TodayLearningSnapshot(
    pick: ReviewPick(dueCount: 1),
    destination: TodayLearningDestination(route: '/review'),
    dueCount: 1,
  ),
  hanokCompetence: const HanokCompetenceProjection.empty(),
  quests: const [],
  pendingBojagiCount: 0,
  stampCount: 0,
  xp: 400,
  streakDays: 3,
  todayReward: null,
);
