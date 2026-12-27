import 'dart:async';
import 'dart:convert';

import 'package:ko_lernen_app/services/sound_service.dart';
import 'package:ko_lernen_app/models/quest.dart';
import 'package:ko_lernen_app/models/course_mastery.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/screens/course_study_screen.dart';
import 'package:ko_lernen_app/models/course_mission_brief.dart';
import 'package:ko_lernen_app/models/course_practice_context.dart';
import 'package:ko_lernen_app/services/onboarding_companion_service.dart';
import 'package:ko_lernen_app/models/curriculum.dart';
import 'package:ko_lernen_app/services/course_attempt_companion.dart';
import 'package:ko_lernen_app/services/course_progress_service.dart';
import 'package:ko_lernen_app/services/curriculum_catalog.dart';
import 'package:ko_lernen_app/services/learning_focus.dart';
import 'package:ko_lernen_app/services/mission_recommender.dart';
import 'package:ko_lernen_app/services/auth_service.dart';
import 'package:ko_lernen_app/screens/settings_screen.dart';
import 'package:ko_lernen_app/screens/first_voice_success_screen.dart';
import 'package:ko_lernen_app/screens/sori_stage/sori_stage_reward_receipt_sheet.dart';
import 'package:ko_lernen_app/widgets/sori/game_reward.dart';
import 'package:ko_lernen_app/widgets/sori/route_observer.dart';

import 'support/sori_stage_pump.dart';

import 'package:ko_lernen_app/services/learning_journey.dart';
import 'package:ko_lernen_app/services/today_learning_snapshot.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/models/hanok_competence.dart';
import 'package:ko_lernen_app/widgets/sori/learning_focus.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';
import 'package:ko_lernen_app/features/dancheong/dancheong_screens.dart';
import 'package:ko_lernen_app/features/spielprofil/spielprofil_draft.dart';
import 'package:ko_lernen_app/services/local_data_lifetime.dart';
import 'package:ko_lernen_app/widgets/sori/profile_hopae.dart';
import 'package:ko_lernen_app/screens/sori_stage/sori_stage_five_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/screens/app_shell.dart';
import 'package:ko_lernen_app/screens/sori_stage/sori_stage_shell.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/real_fonts.dart';
import 'support/sori_speech_stubs.dart';

void main() {
  setUpAll(() async {
    await loadSoriRealFonts(materialIcons: true);
    await rootBundle.loadString('assets/five_tabs/scenes.json');
    // Today and the reward receipt read the same bundled workbook. Load it
    // before any single widget test owns the asset bundle's cached future.
    await CourseStudyCatalog.load();
  });
  setUp(() async {
    LearningJourneyObserver.shared.cancel();
    CourseProgressService.shared.resetForTesting();
    Storage.resetForTesting();
    AppShell.requestedStageTab.value = -1;
    SharedPreferences.setMockInitialValues(<String, Object>{
      'kl_tut_home_tour': true,
    });
    await Storage.init();
  });

  for (final baselineState in [
    'failed',
    'missing',
    'pending',
    'historical',
    'fresh',
  ]) {
    testWidgets(
      '$baselineState companion baseline never gates ready learning or invents fresh evidence',
      (tester) async {
        final nav = GlobalKey<NavigatorState>();
        final replay = ValueNotifier(0);
        addTearDown(replay.dispose);
        final pending = Completer<CourseMasterySnapshot?>();
        late CourseUnit unit;
        late ContentLink link;
        late CourseMasterySnapshot before;
        Future<void> writeSuccess() async {
          await CourseProgressService.shared.recordContentAttempt(
            link.contentKind,
            link.contentId,
            true,
            courseContext: CoursePracticeContext.fromLink(link),
            conceptId: link.conceptIds.first,
            score: 1,
          );
        }

        await tester.runAsync(() async {
          final catalog = await CurriculumCatalog.load();
          final initialized = await CourseProgressService.shared
              .initializeForPlacement('a1');
          unit = catalog.courseUnits.singleWhere(
            (candidate) => candidate.id == initialized.currentCourseUnitId,
          );
          link = catalog
              .linksForCourseUnit(unit.id)
              .firstWhere(
                (candidate) =>
                    candidate.role == ContentLinkRole.assess &&
                    candidate.contentKind == CurriculumContentKind.scenario,
              );
          if (baselineState != 'fresh') {
            await writeSuccess();
          }
          before = (await CourseProgressService.shared.readForDisplay())!;
        });
        // The setup ran in runAsync; let the widget's zone own the subsequent
        // serialization queue while keeping the actual persisted evidence.
        CourseProgressService.shared.resetForTesting();
        if (baselineState != 'fresh') {
          expect(
            OnboardingCompanionService.shouldOfferAfterAttempt(
              introPreviewSeen: false,
              activeCourseUnitId: unit.id,
              activeCourseLevel: unit.level,
              evidenceIdsBefore: {},
              evidenceAfter: before.evidence,
              contentLinks: [link],
            ),
            isTrue,
            reason: 'An empty fallback would incorrectly count this persisted historical success.',
          );
        }
        final events = <String>[];
        final focus = LearningFocus(
          today: const TodayLearningSnapshot(pick: null),
          destination: const TodayLearningDestination(route: '/ready/activity'),
          brief: CourseMissionBrief.from(
            unit: unit,
            links: [link],
            scenarios: [],
            isCurrent: true,
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: nav,
            navigatorObservers: [LearningJourneyObserver.shared],
            locale: const Locale('en'),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: SoriStageShell(
              replayHomeTour: replay,
              loadTodaySnapshot: () async =>
                  _snapshot(const TodayLearningSnapshot(pick: null)),
              loadReceiptNetworkBefore: () async =>
                  throw StateError('optional receipt unavailable'),
              loadCompanionBefore: () {
                events.add('capture');
                if (baselineState == 'failed') {
                  throw StateError('optional evidence unavailable');
                }
                if (baselineState == 'missing') {
                  return Future<CourseMasterySnapshot?>.value();
                }
                if (baselineState == 'pending') {
                  return pending.future;
                }
                return CourseProgressService.shared.readForDisplay();
              },
            ),
            onGenerateRoute: (_) {
              events.add('route');
              return MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: Text('ready activity')),
              );
            },
          ),
        );
        await pumpSoriStage(tester);
        final caller = tester.element(find.byType(SoriStageFiveTabs));
        final scope = LearningFocusScope.maybeOf(caller)!;
        final returned = scope.open(
          caller,
          focus.destination!,
          focus: focus,
          activityId: 'grammar',
        );
        await pumpSoriStage(tester);
        expect(events, ['capture', 'route']);
        expect(find.text('ready activity'), findsOneWidget);
        if (baselineState == 'fresh') {
          var written = false;
          Object? writeError;
          unawaited(
            writeSuccess().then<void>(
              (_) => written = true,
              onError: (Object error, StackTrace _) {
                writeError = error;
                written = true;
              },
            ),
          );
          for (var frame = 0; frame < 50 && !written; frame++) {
            await pumpSoriStage(tester, frames: 1);
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 1)),
            );
          }
          expect(
            written,
            isTrue,
            reason: 'The queued course write must settle after the pre-attempt read.',
          );
          expect(writeError, isNull);
        }
        nav.currentState!.pop();
        await pumpSoriStage(tester);
        if (baselineState == 'fresh') {
          await pumpUntilFound(tester, find.byType(FirstVoiceSuccessScreen));
          expect(find.byType(FirstVoiceSuccessScreen), findsOneWidget);
          nav.currentState!.pop();
          await pumpSoriStage(tester);
        }
        await returned;
        expect(find.byType(FirstVoiceSuccessScreen), findsNothing);
        expect(scope.notifier!.launching, isFalse);
        expect(tester.takeException(), isNull);
        if (baselineState == 'pending') {
          expect(
            pending.isCompleted,
            isFalse,
            reason: 'Returning must not wait for optional evidence.',
          );
          pending.complete(before);
          await pumpSoriStage(tester);
          expect(find.byType(FirstVoiceSuccessScreen), findsNothing);
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'actual shell return releases launch after stalled ancillary baseline expires',
    (tester) async {
      final nav = GlobalKey<NavigatorState>();
      final baseline = Completer<SoriStageNetworkBeforeFields>();
      final replay = ValueNotifier(0);
      var opened = 0;
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [LearningJourneyObserver.shared],
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: SoriStageShell(
            replayHomeTour: replay,
            loadReceiptNetworkBefore: () => baseline.future,
            loadTodaySnapshot: () async => SoriStageProgressionSnapshot(
              today: const TodayLearningSnapshot(pick: null),
              hanokCompetence: const HanokCompetenceProjection.empty(),
              quests: [],
              pendingBojagiCount: 0,
              stampCount: 0,
              xp: 0,
              streakDays: 0,
              todayReward: null,
            ),
          ),
          onGenerateRoute: (settings) {
            if (settings.name == '/failed/activity') {
              throw StateError('route unavailable');
            }
            opened++;
            return MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('real activity')),
            );
          },
        ),
      );
      await tester.pump();
      final context = tester.element(find.byType(SoriStageFiveTabs));
      final scope = LearningFocusScope.maybeOf(context)!;
      final first = scope.open(
        context,
        const TodayLearningDestination(route: '/test/activity'),
        activityId: 'chosung',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(opened, 1);
      await scope.open(
        context,
        const TodayLearningDestination(route: '/my_words'),
        activityId: 'my_words',
      );
      expect(
        opened,
        1,
        reason: 'rapid second tap is rejected by the shared guard',
      );
      expect(Storage.recentCatalogActivityId(SoriStageTab.games), 'chosung');
      expect(Storage.recentCatalogActivityId(SoriStageTab.learn), isNull);
      nav.currentState!.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(scope.notifier!.lastJourneyResult?.abandoned, isTrue);
      expect(baseline.isCompleted, isFalse);
      await tester.pump(const Duration(seconds: 5));
      await first;
      expect(scope.notifier!.launching, isFalse);
      final second = scope.open(
        context,
        const TodayLearningDestination(route: '/my_words'),
        activityId: 'custom_practice',
      );
      await tester.pump();
      expect(opened, 2);
      nav.currentState!.pop();
      await tester.pump(const Duration(seconds: 5));
      await second;
      expect(scope.notifier!.launching, isFalse);
      expect(
        Storage.recentCatalogActivityId(SoriStageTab.games),
        'custom_practice',
      );
      expect(Storage.recentCatalogActivityId(SoriStageTab.learn), isNull);
      final rejected = scope.open(
        context,
        const TodayLearningDestination(route: '/failed/activity'),
        activityId: 'listening',
      );
      await tester.pump(const Duration(seconds: 5));
      await rejected;
      expect(Storage.recentCatalogActivityId(SoriStageTab.learn), isNull);
      await tester.pumpWidget(const SizedBox());
      replay.dispose();
    },
  );
  testWidgets(
    'delayed Today aggregate replaces caller but unshown receipt and qualifying queued companion survive',
    (tester) async {
      SoundService.playImpl = (_) {};
      addTearDown(SoundService.resetForTesting);
      final nav = GlobalKey<NavigatorState>();
      final replay = ValueNotifier(0);
      addTearDown(replay.dispose);
      final aggregate = Completer<SoriStageProgressionSnapshot>();
      var loads = 0;
      final snapshot = _snapshot(
        const TodayLearningSnapshot(
          pick: null,
          destination: TodayLearningDestination(route: '/grammar'),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [
            LearningJourneyObserver.shared,
            soriRouteObserver,
          ],
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: SoriStageShell(
            replayHomeTour: replay,
            loadTodaySnapshot: () =>
                ++loads == 2 ? aggregate.future : Future.value(snapshot),
            loadReceiptNetworkBefore: () async => (
              hanokCompetence: const HanokCompetenceProjection.empty(),
              quests: <QuestProgress>[],
              gyeLanternCount: 0,
            ),
          ),
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('owned activity')),
          ),
        ),
      );
      await pumpSoriStage(tester);
      final shell = tester.element(find.byType(SoriStageFiveTabs));
      final scope = LearningFocusScope.maybeOf(shell)!;
      final transient = OverlayEntry(
        builder: (_) =>
            const SizedBox(key: ValueKey('transient-launch-control')),
      );
      Overlay.of(shell).insert(transient);
      await tester.pump();
      final caller = tester.element(
        find.byKey(const ValueKey('transient-launch-control')),
      );
      expect(scope.notifier!.value!.ready, isTrue);
      expect(aggregate.isCompleted, isFalse);
      final returned = scope.open(
        caller,
        scope.notifier!.value!.destination!,
        activityId: 'grammar',
      );
      await pumpSoriStage(tester);
      final journey = LearningJourneyObserver.shared.active!;
      final generation = scope.notifier!.generation;
      // Nested native sheets are not returns to the shell.
      nav.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Text('internal result details'),
        ),
      );
      await pumpSoriStage(tester);
      nav.currentState!.pop();
      await pumpSoriStage(tester);
      expect(scope.notifier!.generation, generation);
      expect(LearningJourneyObserver.shared.active, same(journey));
      aggregate.complete(snapshot);
      transient.remove();
      transient.dispose();
      await pumpSoriStage(tester);
      expect(caller.mounted, isFalse);
      // The real persistence boundary awards XP; no native row presents it.
      await tester.runAsync(() => recordGameResult(gameId: 'grammar', xp: 25));
      expect(Storage.xp, 25);
      const unit = CourseUnit(
        id: 'a1-01',
        level: 'a1',
        order: 0,
        title: CurriculumText(ko: '인사', de: 'Gruß', en: 'Greeting'),
        canDo: CurriculumText(ko: '인사해요', de: 'Ich grüße.', en: 'I greet.'),
      );
      final link = ContentLink(
        id: 'assess-grammar',
        contentKind: CurriculumContentKind.grammar,
        contentId: 'grammar-a',
        courseUnitId: unit.id,
        conceptIds: ['greeting'],
        role: ContentLinkRole.assess,
      );
      final evidence = MasteryEvidence(
        conceptId: 'greeting',
        contentKind: link.contentKind,
        contentId: link.contentId,
        courseUnitId: unit.id,
        missionContentLinkId: link.id,
        isCorrect: true,
        occurredAt: DateTime.utc(2026, 9, 14),
        courseEligible: true,
      );
      journey.afterReturn['qualifying-companion'] = (context) =>
          CourseAttemptCompanion.offer(
            context,
            unit: unit,
            evidenceIdsBefore: {},
            links: [link],
            after: CourseMasterySnapshot(evidence: [evidence]),
          );
      nav.currentState!.pop();
      await pumpUntilFound(tester, find.byType(SoriStageRewardReceiptSheet));
      await pumpSoriStage(tester);
      final receipt = tester
          .widget<SoriStageRewardReceiptSheet>(
            find.byType(SoriStageRewardReceiptSheet),
          )
          .receipt;
      expect(
        receipt.items.where((i) => i.kind == SoriRewardKind.xp).single.amount,
        25,
      );
      final refreshed = scope.notifier!.generation;
      await tester.tap(find.byKey(const Key('receipt-close')));
      await pumpSoriStage(tester);
      expect(find.byType(FirstVoiceSuccessScreen), findsOneWidget);
      expect(
        scope.notifier!.generation,
        refreshed,
        reason: 'receipt dismissal must not trigger a second focus load',
      );
      nav.currentState!.pop();
      await pumpSoriStage(tester);
      await returned;
      expect(scope.notifier!.launching, isFalse);
      expect(scope.notifier!.generation, refreshed);
      expect(Storage.xp, 25, reason: 'presentation cannot award twice');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'queued companion for the focused unit is not offered again after Back',
    (tester) async {
      SoundService.playImpl = (_) {};
      addTearDown(SoundService.resetForTesting);
      final nav = GlobalKey<NavigatorState>();
      final replay = ValueNotifier(0);
      addTearDown(replay.dispose);
      const unit = CourseUnit(
        id: 'a1-01',
        level: 'a1',
        order: 0,
        title: CurriculumText(ko: '인사', de: 'Gruß', en: 'Greeting'),
        canDo: CurriculumText(ko: '인사해요', de: 'Ich grüße.', en: 'I greet.'),
      );
      final snapshot = _snapshot(
        const TodayLearningSnapshot(
          pick: null,
          destination: TodayLearningDestination(route: '/owned'),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [
            LearningJourneyObserver.shared,
            soriRouteObserver,
          ],
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: SoriStageShell(
            replayHomeTour: replay,
            loadTodaySnapshot: () async => snapshot,
            loadLearningFocus: () async => LearningFocus(
              today: snapshot.today,
              brief: CourseMissionBrief.from(
                unit: unit,
                links: const <ContentLink>[],
                scenarios: const [],
                isCurrent: true,
              ),
              destination: const TodayLearningDestination(route: '/owned'),
            ),
            loadReceiptNetworkBefore: () async => (
              hanokCompetence: const HanokCompetenceProjection.empty(),
              quests: <QuestProgress>[],
              gyeLanternCount: 0,
            ),
          ),
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('owned activity')),
          ),
        ),
      );
      await pumpSoriStage(tester);
      final caller = tester.element(find.byType(SoriStageFiveTabs));
      final scope = LearningFocusScope.maybeOf(caller)!;
      expect(scope.notifier!.value!.ready, isTrue);
      final returned = scope.open(
        caller,
        scope.notifier!.value!.destination!,
        activityId: 'grammar',
      );
      await pumpUntilFound(tester, find.text('owned activity'));
      expect(find.text('owned activity'), findsOneWidget);
      final journey = LearningJourneyObserver.shared.active!;
      final link = ContentLink(
        id: 'assess-grammar',
        contentKind: CurriculumContentKind.grammar,
        contentId: 'grammar-a',
        courseUnitId: unit.id,
        conceptIds: ['greeting'],
        role: ContentLinkRole.assess,
      );
      final evidence = MasteryEvidence(
        conceptId: 'greeting',
        contentKind: link.contentKind,
        contentId: link.contentId,
        courseUnitId: unit.id,
        missionContentLinkId: link.id,
        isCorrect: true,
        occurredAt: DateTime.utc(2026, 9, 14),
        courseEligible: true,
      );
      journey.afterReturn[unit.id] = (context) => CourseAttemptCompanion.offer(
        context,
        unit: unit,
        evidenceIdsBefore: {},
        links: [link],
        after: CourseMasterySnapshot(evidence: [evidence]),
      );
      nav.currentState!.pop();
      // The return waits for optional reward measurements, each bounded by
      // five seconds. Let those timers run on the widget test's clock.
      await pumpSoriStage(tester, settle: const Duration(seconds: 5));
      await pumpUntilFound(tester, find.byType(FirstVoiceSuccessScreen));
      expect(find.byType(FirstVoiceSuccessScreen), findsOneWidget);
      nav.currentState!.pop();
      await pumpSoriStage(tester);
      expect(find.byType(FirstVoiceSuccessScreen), findsNothing);
      expect(scope.notifier!.launching, isFalse);
      await returned;
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'Settings course-start return refreshes the exact shared destination before entering Learn',
    (tester) async {
      final nav = GlobalKey<NavigatorState>();
      final replay = ValueNotifier(0);
      addTearDown(replay.dispose);
      stubSoriSpeech();
      final t = lookupAppL10n(const Locale('en'));
      final prefs = await SharedPreferences.getInstance();
      final catalog = (await tester.runAsync(() async {
        await CurriculumCatalog.load();
        await CourseProgressService.shared.initializeForPlacement('a1');
        return CourseStudyCatalog.load();
      }))!;
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          navigatorObservers: [
            LearningJourneyObserver.shared,
            soriRouteObserver,
          ],
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: SoriStageShell(replayHomeTour: replay),
          routes: {'/course/study': (_) => const CourseStudyScreen()},
        ),
      );
      await pumpUntilFound(
        tester,
        find.byWidgetPredicate(
          (w) => w is FiveTabArtwork && w.values['unitLevel'] == 'A1',
        ),
      );
      final caller = tester.element(find.byType(SoriStageFiveTabs));
      final controller = LearningFocusScope.maybeOf(caller)!.notifier!;
      WorkbookPick currentPick() =>
          controller.value!.today.pick as WorkbookPick;
      expect(currentPick().id, 'L00.U01');
      expect(controller.value!.destination!.route, '/course/study');
      final todayStart = find.byKey(const ValueKey('five-tab-action-continue'));
      await tester.ensureVisible(todayStart);
      await tester.tap(todayStart);
      final story = find.text(catalog.story.recall.en);
      await pumpUntilFound(tester, story);
      expect(story, findsOneWidget);
      nav.currentState!.pop();
      await pumpSoriStage(tester);
      nav.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const SettingsScreen(
            account: AuthAccountSnapshot(
              providers: AuthProviderState(
                isGoogleLinked: false,
                isAppleLinked: false,
              ),
            ),
          ),
        ),
      );
      await pumpSoriStage(tester);
      final start = find.text(t.settingsCourseStartTitle);
      await tester.scrollUntilVisible(
        start,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(start), alignment: .5);
      await pumpSoriStage(tester);
      await tester.tap(start);
      await pumpSoriStage(tester);
      await tester.tap(
        find
            .descendant(
              of: find.byType(SimpleDialogOption),
              matching: find.textContaining('A2'),
            )
            .first,
      );
      await pumpSoriStage(tester);
      await tester.tap(find.text(t.settingsCourseStartConfirmAction));
      await pumpSoriStage(tester);
      await pumpUntilFound(tester, find.textContaining('A2 ·'));
      expect(Storage.dedicatedCoursePlacementLevelCode, 'a2');
      nav.currentState!.pop();
      await pumpSoriStage(tester);
      await pumpUntilFound(
        tester,
        find.byWidgetPredicate(
          (w) => w is FiveTabArtwork && w.values['unitLevel'] == 'A2',
        ),
      );
      await pumpSoriStage(tester);
      final unit = catalog.unit('L03.U01')!;
      expect(currentPick().id, unit.id);
      expect(currentPick().title.en, unit.title.en);
      expect(controller.value!.destination!.route, '/course/study');
      final saved = prefs.getString('kl_course_study_progress_v1_local');
      // Loading Today's plan may persist the plan before any study is recorded.
      final progress = saved == null ? null : jsonDecode(saved) as Map;
      expect(progress?['storyCompleted'] ?? false, isFalse);
      expect(progress?['units'] ?? const {}, isEmpty);
      expect(progress?['gates'] ?? const {}, isEmpty);
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('five-tab-nav-1')),
      );
      await tester.tap(find.byKey(const ValueKey('five-tab-nav-1')));
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('five-tab-action-continue')),
      );
      await pumpSoriStage(tester);
      final learnContext = tester.element(
        find.byKey(const ValueKey('five-tab-action-continue')),
      );
      expect(
        LearningFocusScope.maybeOf(learnContext)!.notifier,
        same(controller),
      );
      final learnStart = find.byKey(const ValueKey('five-tab-action-continue'));
      await tester.ensureVisible(learnStart);
      await tester.tap(learnStart);
      final lesson = find.descendant(
        of: find.byType(CourseStudyScreen),
        matching: find.text(unit.title.en),
      );
      await pumpUntilFound(tester, lesson);
      expect(lesson, findsOneWidget);
      expect(
        ModalRoute.of(tester.element(lesson))!.settings.name,
        '/course/study',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  // Phase 4: SoriStageFeatureGate 제거 — AppShell은 항상 SoriStageShell.

  testWidgets('390dp shell exposes five roots and profile outside navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await const SpielprofilDraft(
      name: 'Christian',
      step: SpielprofilStep.complete,
    ).save(LocalDataLifetime.capture());
    await tester.pumpWidget(_app(const AppShell()));
    await pumpUntilFound(tester, find.byKey(const ValueKey('five-tab-nav-0')));

    expect(find.byType(SoriStageShell), findsOneWidget);
    expect(
      tester.widget<ProfileHopae>(find.byType(ProfileHopae)).name,
      'Christian',
    );
    for (var index = 0; index < 5; index++) {
      expect(find.byKey(ValueKey('five-tab-nav-$index')), findsOneWidget);
    }
    expect(
      find.byKey(const ValueKey('five-tab-action-profile')),
      findsOneWidget,
    );
  });

  testWidgets('720dp shell keeps all artwork navigation targets at 48dp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(const AppShell()));
    await pumpUntilFound(tester, find.byKey(const ValueKey('five-tab-nav-0')));

    for (var index = 0; index < 5; index++) {
      final size = tester.getSize(find.byKey(ValueKey('five-tab-nav-$index')));
      expect(size.shortestSide, greaterThanOrEqualTo(48));
    }
    final profile = tester.getSize(
      find.byKey(const ValueKey('five-tab-action-profile')),
    );
    expect(profile.width, greaterThanOrEqualTo(48));
    expect(profile.height, greaterThanOrEqualTo(48));
  });

  testWidgets(
    'Hanok sections keep Gye, artwork and physical Back on their real routes',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final opened = <RouteSettings>[];
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const AppShell(),
          onGenerateRoute: (settings) {
            opened.add(settings);
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) =>
                  Scaffold(appBar: AppBar(), body: Text(settings.name!)),
            );
          },
        ),
      );
      Future<void> tap(String id) async {
        final target = find.byKey(ValueKey(id));
        await pumpUntilFound(tester, target);
        await tester.tap(target);
        await pumpSoriStage(tester);
      }

      await tap('five-tab-nav-3');
      await tap('five-tab-action-sectionGye');
      await tap('five-tab-action-gye');
      expect(opened.last.name, '/gye/hub');
      nav.currentState!.pop();
      await pumpSoriStage(tester);
      expect(find.byKey(const ValueKey('five-tab-action-gye')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await pumpSoriStage(tester);
      expect(
        find.byKey(const ValueKey('five-tab-hanok-home')),
        findsOneWidget,
      );
      // The live ruin replaces every painted finished building in this tab.
      expect(find.byKey(const ValueKey('five-tab-action-room')), findsNothing);
      expect(
        find.byKey(const ValueKey('five-tab-layer-hanok-hanok-plate')),
        findsNothing,
      );
      await tap('five-tab-action-sectionDancheong');
      await tap('five-tab-action-dancheongArtworks');
      expect(opened.last.name, '/dancheong-studio');
      expect(
        (opened.last.arguments! as DancheongStudioArgs).tab,
        DancheongStudioTab.artwork,
      );
      nav.currentState!.pop();
      await pumpSoriStage(tester);
      await tap('five-tab-nav-4');
      await tap('five-tab-action-dailyQuests');
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('five-tab-grant-20')),
      );
      expect(find.byKey(const ValueKey('five-tab-grant-20')), findsOneWidget);
      expect(Storage.pendingBoxes, isEmpty);
      await tap('five-tab-hanok-quests');
      expect(
        find.byKey(const PageStorageKey('five-tab-quest-q_punggyeong')),
        findsOneWidget,
      );
      await tap('five-tab-detail-nav-0');
      expect(
        tester.widget<FiveTabArtwork>(find.byType(FiveTabArtwork)).tabIndex,
        0,
      );
      expect(Storage.pendingBoxes, isEmpty);
      expect(Storage.xp, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Learn and Games share the confirmed CEFR filter and preserve course, rewards and personal study',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.runAsync(() async {
        await CourseProgressService.shared.initializeForPlacement('a1');
        await Storage.addCompletedScenario('mart_grocery');
        await Storage.setPendingBoxes(['q_punggyeong']);
      });
      final before = Storage.courseMasterySnapshotRawJson;
      final xp = Storage.xp;
      await tester.pumpWidget(_app(const AppShell()));
      Future<void> tap(Finder finder) async {
        await pumpUntilFound(tester, finder);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await pumpSoriStage(tester);
      }

      await tap(find.byKey(const ValueKey('five-tab-nav-1')));
      final badge = find.byKey(const ValueKey('five-tab-action-level'));
      final choice = find.byKey(const ValueKey('five-tab-level-B2'));
      await tap(badge);
      await tap(choice);
      await tap(find.text('Cancel'));
      expect(Storage.browseLevelCode, isNot('b2'));
      await tap(badge);
      await tap(choice);
      await tap(find.text('Apply'));
      expect(Storage.browseLevelCode, 'b2');
      await tap(find.byKey(const ValueKey('five-tab-nav-2')));
      final art = tester.widget<FiveTabArtwork>(find.byType(FiveTabArtwork));
      expect(art.values['selectedLevel'], 'B2');
      await tap(badge);
      await tester.binding.handlePopRoute();
      await pumpSoriStage(tester);
      expect(choice, findsNothing);
      expect(Storage.courseMasterySnapshotRawJson, before);
      expect(Storage.completedScenarios, contains('mart_grocery'));
      expect(Storage.pendingBoxes, ['q_punggyeong']);
      expect(Storage.xp, xp);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('tutorial replay returns the new shell to Today', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(const AppShell()));
    await pumpUntilFound(tester, find.byKey(const ValueKey('five-tab-nav-0')));
    await tester.tap(find.byKey(const ValueKey('five-tab-nav-2')));
    await tester.pump();
    expect(
      tester.widget<FiveTabArtwork>(find.byType(FiveTabArtwork)).tabIndex,
      2,
    );

    AppShell.replayHomeTour.value++;
    await tester.pump();
    expect(
      tester.widget<FiveTabArtwork>(find.byType(FiveTabArtwork)).tabIndex,
      0,
    );
  });

  testWidgets('typed stage-tab request opens Games and consumes the intent', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_app(const AppShell()));
    await pumpUntilFound(tester, find.byKey(const ValueKey('five-tab-nav-0')));

    AppShell.openStageTab(2);
    await tester.pump();

    expect(
      tester.widget<FiveTabArtwork>(find.byType(FiveTabArtwork)).tabIndex,
      2,
    );
    expect(
      AppShell.requestedStageTab.value,
      -1,
      reason: 'Typed guide intents must be consumed exactly once by the shell.',
    );
  });
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: AppL10n.supportedLocales,
  localizationsDelegates: AppL10n.localizationsDelegates,
  home: home,
  onGenerateRoute: (_) => MaterialPageRoute<void>(
    builder: (_) => const Scaffold(body: Text('route')),
  ),
);

SoriStageProgressionSnapshot _snapshot(TodayLearningSnapshot today) =>
    SoriStageProgressionSnapshot(
      today: today,
      hanokCompetence: const HanokCompetenceProjection.empty(),
      quests: [],
      pendingBojagiCount: 0,
      stampCount: 0,
      xp: 0,
      streakDays: 0,
      todayReward: null,
    );
