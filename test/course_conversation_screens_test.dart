import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_catalog.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_models.dart';
import 'package:ko_lernen_app/features/content_learning/content_learning_service.dart';
import 'package:ko_lernen_app/features/content_learning/content_lesson_screen.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/hanok_competence.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/screens/course_scenario_screen.dart';
import 'package:ko_lernen_app/screens/sori_stage/sori_stage_today_screen.dart';
import 'package:ko_lernen_app/screens/course_smalltalk_screen.dart';
import 'package:ko_lernen_app/screens/scenario_player_screen.dart';
import 'package:ko_lernen_app/screens/smalltalk_context_screen.dart';
import 'package:ko_lernen_app/screens/scenarios_list_screen.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:ko_lernen_app/services/account/cloud_write_session.dart';
import 'package:ko_lernen_app/services/catalog_history_lease.dart';
import 'package:ko_lernen_app/services/local_data_lifetime.dart';
import 'package:ko_lernen_app/services/pronunciation_recorder.dart';
import 'package:ko_lernen_app/services/today_learning_snapshot.dart';
import 'package:ko_lernen_app/services/scenario_loader.dart';
import 'package:ko_lernen_app/services/smalltalk_loader.dart';
import 'package:ko_lernen_app/services/smalltalk_context_catalog.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/course_study_exercise.dart';
import 'package:ko_lernen_app/widgets/course_activity_detail.dart';
import 'package:ko_lernen_app/widgets/course_activity_unavailable.dart';
import 'package:ko_lernen_app/widgets/course_spoken_response.dart';
import 'package:ko_lernen_app/widgets/sori/button.dart';
import 'package:ko_lernen_app/widgets/sori/study_frame.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/sori_speech_stubs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => stubSoriSpeech());
  setUpAll(() async {
    await ScenarioLoader.load();
    await SmalltalkLoader.load();
    await SmalltalkContextCatalog.load();
    await ContentLearningCatalog.load(LearningContentKind.smalltalk);
  });

  Future<CourseActivityScope> scopeWithCompleted(String unit) async {
    SharedPreferences.setMockInitialValues({
      'kl_user_level': 'c2',
      'kl_tut_scenarios': true,
      'kl_course_study_progress_v1_local': jsonEncode({
        'version': 1,
        'storyCompleted': true,
        'units': {
          unit: {
            'introduced': true,
            'finished': true,
            'reviewError': false,
            'answers': {},
          },
        },
        'gates': {},
      }),
    });
    Storage.resetForTesting();
    await Storage.init();
    return CourseActivityScope.load();
  }

  Widget app(Widget screen, {String lang = 'en', RouteFactory? routes}) =>
      MaterialApp(
        locale: Locale(lang),
        onGenerateRoute: routes,
        theme: AppTheme.light,
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: screen,
      );

  testWidgets('a direct URL cannot open an unstudied scenario', (tester) async {
    final scope = (await tester.runAsync(() => scopeWithCompleted('L00.U01')))!;
    await tester.pumpWidget(
      app(CourseScenarioScreen(unitId: 'L01.U01', scope: scope)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CourseActivityUnavailable), findsOneWidget);
    expect(find.byType(CourseStudyExercise), findsNothing);
  });

  for (final lang in ['de', 'en']) {
    testWidgets(
      '$lang Today opens the exact introduction, then records an answer to Maria',
      (tester) async {
        final scope = (await tester.runAsync(
          () => scopeWithCompleted('L01.U01'),
        ))!;
        final t = await AppL10n.delegate.load(Locale(lang));
        final today = TodayLearningSnapshot(
          pick: null,
          scenarioUnit: scope.units.single,
        );
        final dashboard = SoriStageProgressionSnapshot(
          today: today,
          hanokCompetence: const HanokCompetenceProjection.empty(),
          quests: const [],
          pendingBojagiCount: 0,
          stampCount: 0,
          xp: 0,
          streakDays: 0,
          todayReward: null,
        );
        final spoken = <(String, String)>[];
        final recorder = _Recorder();
        final history = Storage.completedScenarios.toSet();
        final prefs = await SharedPreferences.getInstance();
        final workbook = prefs.getString('kl_course_study_progress_v1_local');
        RouteSettings? opened;
        await tester.pumpWidget(
          app(
            SoriStageTodayScreen(
              loadSnapshot: () async => dashboard,
              forceStaticHero: true,
              enableMilestoneCelebrations: false,
            ),
            lang: lang,
            routes: (settings) {
              opened = settings;
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => DefaultAssetBundle(
                  bundle: _RoleBundle(),
                  child: CourseScenarioScreen(
                    unitId: settings.arguments as String,
                    scope: scope,
                    createRecorder: () => recorder,
                    speak: (line, _) async {
                      spoken.add((line.textKo, line.voice));
                      return true;
                    },
                  ),
                ),
              );
            },
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        final card = find.byKey(const ValueKey('today-course-scenario'));
        await tester.scrollUntilVisible(
          card,
          320,
          scrollable: find
              .descendant(
                of: find.byKey(const ValueKey('today-dashboard-scroll')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(card);
        await tester.pumpAndSettle();
        expect(opened?.name, '/course/scenario');
        expect(opened?.arguments, 'L01.U01');
        Future<void> tap(String label) async {
          final button = find.text(label).first;
          await Scrollable.ensureVisible(
            tester.element(button),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
        }

        const maria = '안녕하세요. 저는 마리아예요. 회사원이에요.';
        expect(find.text(maria), findsNothing);
        await tap(t.btnHoeren);
        expect(spoken, [(maria, 'female')]);
        await tap('마리아 · 회사원');
        await tap(t.btnSubmit);
        await tap(t.btnNext);
        final item = tester
            .widget<CourseStudyExercise>(find.byType(CourseStudyExercise))
            .item;
        expect(item.id, 'L01.U01.roleplay');
        expect(find.text(item.prompt.pick(lang)), findsOneWidget);
        expect(find.text(item.modelKo), findsNothing);
        expect(find.byType(CourseSpokenResponse), findsNothing);
        await tap(t.btnHoeren);
        expect(
          tester
              .widget<SoriStudyFrame>(find.byType(SoriStudyFrame))
              .homeEscape
              .confirmWhen,
          isTrue,
        );
        expect(spoken.last, (maria, 'female'));
        final compare = find.widgetWithText(SoriButton, t.courseStudyCompare);
        expect(tester.widget<SoriButton>(compare).onTap, isNull);
        await tap(t.phaseTaskRecord);
        recorder.stream.add(Uint8List.fromList([0, 3, 0, 4]));
        await tap(t.phaseTaskStop);
        await tap(t.courseStudyCompare);
        expect(find.text(item.modelKo), findsOneWidget);
        expect(find.byType(CourseResponseReplay), findsOneWidget);
        await tap(t.courseStudySelfChecked);
        expect(
          tester
              .widget<SoriStudyFrame>(find.byType(SoriStudyFrame))
              .homeEscape
              .confirmWhen,
          isFalse,
        );
        await tap(t.btnNext);
        expect(find.byType(CourseScenarioScreen), findsNothing);
        expect(Storage.completedScenarios.toSet(), history);
        expect(prefs.getString('kl_course_study_progress_v1_local'), workbook);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('earned catalog launches only a matching native scene', (
    tester,
  ) async {
    final scope = (await tester.runAsync(() => scopeWithCompleted('L01.U01')))!;
    await tester.pumpWidget(app(ScenariosListScreen.fromRouteArguments(scope)));
    await tester.pumpAndSettle();
    final scene = ScenarioLoader.byId('introduce_yourself')!;
    expect(find.text(scene.title.en), findsOneWidget);
    expect(
      find.text(ScenarioLoader.byId('airport_arrival')!.title.en),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('scenario-level-grid')), findsNothing);
    await tester.tap(find.text(scene.title.en));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester
          .widget<ScenarioPlayerScreen>(find.byType(ScenarioPlayerScreen))
          .scenarioId,
      scene.id,
    );
    LocalDataLifetime.invalidate();
    await tester.pump();
    expect(find.byType(ScenarioPlayerScreen), findsNothing);
    expect(find.byType(CourseActivityUnavailable), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
    'a next native topic lesson retains its original workbook lease',
    (tester) async {
      await tester.runAsync(() => scopeWithCompleted('L02.U05'));
      final t = await AppL10n.delegate.load(const Locale('en'));
      final catalog = await ContentLearningCatalog.load(
        LearningContentKind.smalltalk,
      );
      final first = catalog.firstWhere(
        (l) => l.id == 'smalltalk.a1.weather.outside',
      );
      final second = catalog.firstWhere(
        (l) => l.id != first.id && l.topicId == first.topicId,
      );
      final lessons = [first, second];
      await ContentLearningService.startLesson(first, lessons);
      await ContentLearningService.savePosition(
        first,
        ContentLessonPhase.practice,
        0,
      );
      for (final question in first.questions) {
        await ContentLearningService.answer(first, question.id, true);
      }
      await ContentLearningService.finish(first);
      await tester.pumpWidget(
        app(
          CourseActivityDetail(
            lease: CatalogHistoryLease.capture(),
            browseRoute: '/smalltalk',
            child: ContentLessonScreen(lesson: first, scope: lessons),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final next = find.text(t.contentLearningNextTopicLesson);
      await Scrollable.ensureVisible(tester.element(next), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ContentLessonScreen>(find.byType(ContentLessonScreen))
            .lesson
            .id,
        second.id,
      );
      LocalDataLifetime.invalidate();
      await tester.pump();
      expect(find.byType(ContentLessonScreen), findsNothing);
      expect(find.byType(CourseActivityUnavailable), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'a guarded native lesson opens only the linked phrase context and retires it',
    (tester) async {
      await tester.runAsync(() => scopeWithCompleted('L02.U05'));
      final catalog = await ContentLearningCatalog.load(
        LearningContentKind.smalltalk,
      );
      final lesson = catalog.firstWhere(
        (l) => l.id == 'smalltalk.a1.travel.outing',
      );
      await ContentLearningService.startLesson(lesson, [lesson]);
      await tester.pumpWidget(
        app(
          CourseActivityDetail(
            lease: CatalogHistoryLease.capture(),
            browseRoute: '/smalltalk',
            child: ContentLessonScreen(lesson: lesson, scope: [lesson]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final linked = find.byKey(const ValueKey('smalltalk-linked-context'));
      await Scrollable.ensureVisible(tester.element(linked), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(linked);
      await tester.pumpAndSettle();
      final screen = tester.widget<SmalltalkContextScreen>(
        find.byType(SmalltalkContextScreen),
      );
      expect(screen.request.caseId, 'request_photo');
      expect((await screen.loadCases!()).map((c) => c.id), ['request_photo']);
      LocalDataLifetime.invalidate();
      await tester.pump();
      expect(find.byType(SmalltalkContextScreen), findsNothing);
      expect(find.byType(CourseActivityUnavailable), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'small talk opens exact phrases and preserves workbook transfer',
    (tester) async {
      final scope = (await tester.runAsync(
        () => scopeWithCompleted('L02.U05'),
      ))!;
      await tester.pumpWidget(app(CourseSmalltalkScreen(scope: scope)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('L02.U05')));
      await tester.pumpAndSettle();
      const lessonId = 'smalltalk.a1.weather.outside';
      expect(find.byKey(const ValueKey(lessonId)), findsOneWidget);
      final exercise = tester.widget<CourseStudyExercise>(
        find.byType(CourseStudyExercise),
      );
      expect(exercise.item.id, 'L02.U05.transfer');
      final key = 'kl_course_study_progress_v1_local';
      final prefs = await SharedPreferences.getInstance();
      final before = prefs.getString(key);
      await tester.tap(find.byKey(const ValueKey(lessonId)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      final screen = tester.widget<ContentLessonScreen>(
        find.byType(ContentLessonScreen),
      );
      expect(screen.lesson.id, lessonId);
      expect(screen.scope.map((lesson) => lesson.id), [lessonId]);
      expect(screen.lesson.contentIds, [
        'smalltalk_a1_0001',
        'smalltalk_a1_0002',
        'smalltalk_a1_0014',
      ]);
      expect(prefs.getString(key), before);
      LocalDataLifetime.invalidate();
      await tester.pumpAndSettle();
      expect(find.byType(ContentLessonScreen), findsNothing);
      expect(find.byType(CourseStudyExercise), findsNothing);
      expect(find.byType(CourseActivityUnavailable), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'a unit without a catalog scene opens its own written situation',
    (tester) async {
      final scope = (await tester.runAsync(
        () => scopeWithCompleted('L10.U02'),
      ))!;
      final t = await AppL10n.delegate.load(const Locale('en'));
      final unit = scope.units.single;
      final recall = unit.items.firstWhere((i) => i.role == 'recall');
      final transfer = unit.items.firstWhere((i) => i.role == 'transfer');
      RouteSettings? opened;
      await tester.pumpWidget(
        app(
          ScenariosListScreen.fromRouteArguments(scope),
          routes: (settings) {
            opened = settings;
            return MaterialPageRoute<void>(
              builder: (_) => DefaultAssetBundle(
                bundle: _RoleBundle(),
                child: CourseScenarioScreen(
                  unitId: settings.arguments as String,
                  scope: scope,
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('course-scenario-L10.U02')));
      await tester.pumpAndSettle();
      expect(opened?.name, '/course/scenario');
      expect(opened?.arguments, unit.id);
      Future<void> tap(String label) async {
        final button = find.text(label).first;
        await Scrollable.ensureVisible(tester.element(button), alignment: 0.5);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tap(recall.choices[recall.answerIndex!]);
      await tap(t.btnSubmit);
      await tap(t.btnNext);
      expect(find.text(transfer.prompt.en), findsOneWidget);
      expect(find.byType(CourseSpokenResponse), findsNothing);
      const answer = '두 시점 모두 전체 가구 중 25%가 1인 가구였다.';
      await tester.enterText(find.byType(TextField), answer);
      await tester.pump();
      await tap(t.courseStudyCompare);
      expect(find.text(answer), findsOneWidget);
      expect(find.text(transfer.modelKo), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('a visible unit detail retires immediately on account switch', (
    tester,
  ) async {
    final scope = (await tester.runAsync(() => scopeWithCompleted('L02.U05')))!;
    await tester.pumpWidget(app(CourseSmalltalkScreen(scope: scope)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('L02.U05')));
    await tester.pumpAndSettle();
    expect(find.byType(CourseStudyExercise), findsOneWidget);
    cloudWriteSessionController.acquire('scenario-next-account');
    await tester.pump();
    expect(find.byType(CourseStudyExercise), findsNothing);
    expect(find.byType(CourseActivityUnavailable), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    cloudWriteSessionController.clear();
  });
}

class _Recorder implements PronunciationRecorder {
  final stream = StreamController<Uint8List>.broadcast(sync: true);
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<Stream<Uint8List>> startPcm16Stream() async => stream.stream;
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() => stream.close();
}

// Keep real asset contents available inside the widget test's fake clock.
class _RoleBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}
