import 'dart:io';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ko_lernen_app/data/sori_activity_catalog.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/services/learning_focus.dart';
import 'package:ko_lernen_app/services/today_learning_snapshot.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/account/cloud_write_session.dart';
import 'package:ko_lernen_app/screens/sori_stage/sori_stage_catalog_screen.dart';
import 'package:ko_lernen_app/widgets/sori/catalog_card.dart';
import 'package:ko_lernen_app/widgets/sori/adaptive_navigation.dart';
import 'package:ko_lernen_app/widgets/sori/activity_illustration.dart';
import 'package:ko_lernen_app/widgets/sori/approved_figma_scene.dart';
import 'package:ko_lernen_app/widgets/sori/sheet.dart';
import 'package:ko_lernen_app/widgets/sori/pressable.dart';

import 'support/catalog_test_support.dart';
import 'support/real_fonts.dart';

void main() {
  late LearningFocus focus;
  setUpAll(() async {
    await loadSoriRealFonts(materialIcons: true);
    await ApprovedFigmaScene.load('lernen-65.json');
    await ApprovedFigmaScene.load('spiele-65.json');
    await ApprovedFigmaScene.load('figma-assets.json');
    focus = await loadFirstCatalogFocus();
    expect(focus.ready, isTrue);
  });
  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  Future<void> viewport(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
  ]) {
    testWidgets('Lernen shelf opens preserved activities at $size / $scale', (
      tester,
    ) async {
      await viewport(tester, size);
      final controller = LearningFocusController()..value = focus;
      addTearDown(controller.dispose);
      final opened = <(String?, String)>[];
      final modes = <Object?>[];
      await tester.pumpWidget(
        catalogTestApp(
          locale: 'de',
          scale: scale,
          showAll: false,
          controller: controller,
          onOpen: (destination, id) { opened.add((id, destination.route)); modes.add(destination.arguments); },
        ),
      );
      await tester.pumpAndSettle();

      final direct = find.byKey(const ValueKey('c5-category-listen'));
      await tester.ensureVisible(direct);
      await tester.pumpAndSettle();
      await tester.tap(direct);
      await tester.pumpAndSettle();
      final listening = soriActivityCatalog.singleWhere(
        (entry) => entry.id == 'listening',
      );
      expect(opened, [(listening.id, listening.route)]);

      final shelfAction = find.byKey(const ValueKey('c-all-learning-offers'));
      await tester.ensureVisible(shelfAction);
      await tester.pumpAndSettle();
      expect(shelfAction.hitTestable(), findsOneWidget);
      expect(tester.getSize(shelfAction).height, greaterThanOrEqualTo(48));
      await tester.tap(shelfAction);
      await tester.pumpAndSettle();
      final shelf = find.byKey(const ValueKey('c-free-learning-screen'));
      expect(shelf, findsOneWidget);

      for (final entry in soriActivityCatalog.where(
        (entry) => entry.tab == SoriStageTab.learn && entry.id != 'course',
      )) {
        final tile = find.byKey(ValueKey('free-learning-tile-${entry.id}'));
        expect(tile, findsOneWidget);
        await tester.ensureVisible(tile);
        await tester.pumpAndSettle();
        expect(tile.hitTestable(), findsOneWidget, reason: entry.id);
      }

      final review = soriActivityCatalog.singleWhere(
        (entry) => entry.id == 'srs',
      );
      final reviewTile = find.byKey(const ValueKey('free-learning-tile-srs'));
      await tester.ensureVisible(reviewTile);
      await tester.pumpAndSettle();
      await tester.tap(reviewTile);
      await tester.pumpAndSettle();
      expect(opened.last, (review.id, review.route));
      expect(modes.last, CourseActivityMode.guided);
      final free = find.byKey(const ValueKey('course-shelf-free-mode'));
      await tester.ensureVisible(free);
      await tester.tap(free);
      await tester.pumpAndSettle();
      final freeReview = find.byKey(const ValueKey('free-learning-tile-srs'));
      await tester.ensureVisible(freeReview);
      await tester.tap(freeReview);
      await tester.pumpAndSettle();
      expect(modes.last, CourseActivityMode.free);
      expect(shelf, findsOneWidget);
      final back = find.descendant(
        of: shelf,
        matching: find.byType(BackButton),
      );
      await tester.ensureVisible(back);
      await tester.pumpAndSettle();
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(shelf, findsNothing);
      expect(shelfAction, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final state in ['loading', 'error', 'empty', 'ready']) {
    testWidgets('all13 Learn activities remain reachable with $state focus', (
      tester,
    ) async {
      await viewport(tester, const Size(390, 844));
      final controller = LearningFocusController()
        ..value = switch (state) {
          'ready' => focus,
          'empty' => const LearningFocus(
            today: TodayLearningSnapshot(pick: null),
          ),
          _ => null,
        }
        ..loading = state == 'loading'
        ..error = state == 'error' ? StateError('source read failed') : null;
      addTearDown(controller.dispose);
      final opened = <String>[];
      await tester.pumpWidget(
        catalogTestApp(
          controller: controller,
          onOpen: (destination, id) {
            expect(id, 'course');
            opened.add(destination.route);
          },
        ),
      );
      await tester.pump();
      final overview = find.byKey(
        const ValueKey('learning-focus-course-overview'),
      );
      expect(overview, findsOneWidget);
      await Scrollable.ensureVisible(tester.element(overview), alignment: .5);
      await tester.pump();
      expect(overview.hitTestable(), findsOneWidget);
      expect(find.byKey(const ValueKey('catalog-card-course')), findsNothing);
      expect(opened, isEmpty);
      await tester.tap(overview);
      expect(opened, ['/path']);
      final ordinary = soriActivityCatalog.where(
        (entry) => entry.tab == SoriStageTab.learn && entry.id != 'course',
      );
      expect(ordinary, hasLength(12));
      for (final entry in ordinary) {
        final start = find.byKey(ValueKey('catalog-start-${entry.id}'));
        expect(start, findsOneWidget);
        await Scrollable.ensureVisible(tester.element(start), alignment: .5);
        await tester.pump();
        expect(start.hitTestable(), findsOneWidget, reason: entry.id);
        expect(tester.widget<SoriPressable>(start).onTap, isNotNull);
      }
      expect(opened, ['/path']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Spiele overview shows recorded bests and keeps Details', (
    tester,
  ) async {
    await viewport(tester, const Size(390, 844));
    final t = lookupAppL10n(const Locale('de'));
    await tester.pumpWidget(
      catalogTestApp(
        tab: SoriStageTab.games,
        locale: 'de',
        showAll: false,
        loadSnapshot: () async => catalogSnapshot(
          bests: const {'daily': 9, 'chosung': 0, 'cp_quiz': 7},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final daily = find.byKey(const ValueKey('c5-game-daily_game'));
    expect(daily.hitTestable(), findsOneWidget);
    expect(
      find.descendant(
        of: daily,
        matching: find.textContaining(
          t.catalogBestScore(9),
          findRichText: true,
        ),
      ),
      findsWidgets,
    );
    expect(
      find.textContaining(t.catalogBestScore(0), findRichText: true),
      findsNothing,
    );
    expect(
      find.textContaining(t.catalogBestScore(7), findRichText: true),
      findsNothing,
    );
    await tester.tap(daily);
    await tester.pumpAndSettle();
    expect(find.byType(SoriSheetShell), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final language in ['de', 'en']) {
    for (final tab in [SoriStageTab.learn, SoriStageTab.games]) {
      testWidgets('${tab.name} $language C5 primary action fits at390x844', (
        tester,
      ) async {
        await viewport(tester, const Size(390, 844));
        final controller = LearningFocusController()..value = focus;
        addTearDown(controller.dispose);
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: catalogTestApp(
              tab: tab,
              locale: language,
              showAll: false,
              controller: controller,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final navTop = tester.getTopLeft(find.byType(NavigationBar)).dy;
        final primaryKeys = tab == SoriStageTab.learn
            ? ['c5-course-start']
            : ['c5-game-start'];
        for (final id in primaryKeys) {
          final rect = tester.getRect(find.byKey(ValueKey(id)));
          expect(
            rect.bottom,
            lessThanOrEqualTo(navTop),
            reason: '$id bottom=${rect.bottom} nav=$navTop',
          );
        }
        if (tab == SoriStageTab.learn) {
          expect(
            find.text(lookupAppL10n(Locale(language)).courseStudyTitle),
            findsWidgets,
          );
        }
        expect(find.byKey(const ValueKey('c5-catalog-all')), findsOneWidget);
        expect(tester.takeException(), isNull);
        if (const bool.fromEnvironment('CAPTURE_CATALOG_COMPOSITION')) {
          await tester.runAsync(() async {
            for (final element in find.byType(Image).evaluate()) {
              await precacheImage((element.widget as Image).image, element);
            }
          });
          await tester.pump();
          await tester.runAsync(() async {
            final render =
                boundary.currentContext!.findRenderObject()
                    as RenderRepaintBoundary;
            final image = await render.toImage(pixelRatio: 3);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final path =
                '${const String.fromEnvironment('CATALOG_OUTPUT', defaultValue: 'build/catalog-production')}/${tab.name}-$language.png';
            final file = File(path);
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      });
    }
  }

  for (final (tab, primary, route) in [
    (SoriStageTab.learn, 'c5-course-start', '/course/study'),
    (SoriStageTab.games, 'c5-game-start', '/course/practice'),
  ]) {
    testWidgets(
      '${tab.name} primary opens the canonical course; named games keep their own routes',
      (tester) async {
        await viewport(tester, const Size(390, 844));
        final routes = <RouteSettings>[];
        await tester.pumpWidget(
          catalogTestApp(
            tab: tab,
            showAll: false,
            onGenerateRoute: (settings) {
              routes.add(settings);
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const Scaffold(body: BackButton()),
              );
            },
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey(primary)));
        await tester.pumpAndSettle();
        expect(routes.single.name, route);
        expect(routes.single.arguments, isNull);
        if (tab == SoriStageTab.games) {
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          final namedGames = {
            'c5-overview-details': '/wordle',
            'c5-game-chosung': '/chosung',
            'c5-game-speed_match': '/speed_match',
            'c5-game-sentence_arcade': '/satz_arcade',
          };
          for (final game in namedGames.entries) {
            final button = find.byKey(ValueKey(game.key));
            await tester.ensureVisible(button);
            await tester.tap(button);
            await tester.pumpAndSettle();
            final start = find.descendant(
              of: find.byType(SoriSheetShell),
              matching: find.text(
                lookupAppL10n(const Locale('en')).soriStageActivityStart,
              ),
            );
            await tester.ensureVisible(start);
            await tester.tap(start);
            await tester.pumpAndSettle();
            expect(routes.last.name, game.value);
            expect(routes.last.arguments, CourseActivityMode.guided);
            await tester.tap(find.byType(BackButton));
            await tester.pumpAndSettle();
          }
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Details pointer, long press and keyboard never start the activity; sheet retains full art',
    (tester) async {
      await viewport(tester, const Size(390, 844));
      final controller = LearningFocusController()..value = focus;
      addTearDown(controller.dispose);
      final opened = <String?>[];
      await tester.pumpWidget(
        catalogTestApp(
          controller: controller,
          onOpen: (_, id) => opened.add(id),
        ),
      );
      await tester.pumpAndSettle();
      final details = find.byKey(const ValueKey('catalog-details-vocab_packs'));
      await Scrollable.ensureVisible(tester.element(details), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(details);
      await tester.pumpAndSettle();
      expect(opened, isEmpty);
      expect(Storage.recentCatalogActivityId(SoriStageTab.learn), isNull);
      final art = find.descendant(
        of: find.byType(SoriSheetShell),
        matching: find.byType(Image),
      );
      final image = tester.widget<Image>(art);
      expect(
        (image.image as AssetImage).assetName,
        activityIllustrationAsset('vocab_packs'),
      );
      expect(image.fit, BoxFit.contain);
      expect(tester.getSize(art).aspectRatio, closeTo(4 / 3, .001));
      Navigator.of(tester.element(find.byType(SoriSheetShell))).pop();
      await tester.pumpAndSettle();
      await tester.longPress(
        find.byKey(const ValueKey('catalog-start-vocab_packs')),
      );
      await tester.pumpAndSettle();
      expect(opened, isEmpty);
      Navigator.of(tester.element(find.byType(SoriSheetShell))).pop();
      await tester.pumpAndSettle();
      final detailText = find
          .descendant(of: details, matching: find.byType(Text))
          .first;
      Focus.of(tester.element(detailText)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(SoriSheetShell), findsOneWidget);
      expect(opened, isEmpty);
      Navigator.of(tester.element(find.byType(SoriSheetShell))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('catalog-start-vocab_packs')));
      await tester.pumpAndSettle();
      expect(opened, ['vocab_packs']);
    },
  );

  for (final size in [
    const Size(320, 640),
    const Size(360, 400),
    const Size(720, 1024),
    const Size(1280, 900),
  ]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'catalog natural cards and section jumps ${size.width} at${scale}x',
        (tester) async {
          await viewport(tester, size);
          final controller = LearningFocusController()..value = focus;
          addTearDown(controller.dispose);
          final scroll = ScrollController();
          addTearDown(scroll.dispose);
          await tester.pumpWidget(
            catalogTestApp(
              controller: controller,
              scale: scale,
              locale: 'de',
              scrollController: scroll,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('catalog-card-vocab_packs')),
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(find.byType(SoriCatalogCard), findsNWidgets(12));
          expect(
            find.descendant(
              of: find.byType(SoriCatalogCard),
              matching: find.byType(SingleChildScrollView),
            ),
            findsNothing,
          );
          final a = tester.getRect(
            find.byKey(const ValueKey('catalog-card-vocab_packs')),
          );
          final b = tester.getRect(
            find.byKey(const ValueKey('catalog-card-grammar')),
          );
          if (scale >= 1.5 ||
              size.width -
                      (size.width >= 600
                          ? SoriAdaptiveNavigation.railWidthForWidth(size.width)
                          : 0) -
                      40 <
                  600) {
            expect(b.top, greaterThan(a.bottom));
          } else {
            expect(b.top, closeTo(a.top, .1));
          }
          for (final section in SoriLearnSection.values) {
            final chip = find.byKey(ValueKey('learn-category-${section.name}'));
            await Scrollable.ensureVisible(tester.element(chip), alignment: .9);
            await tester.pumpAndSettle();
            await tester.tap(chip);
            await tester.pumpAndSettle();
            expect(
              tester.widget<ChoiceChip>(chip).selected,
              isTrue,
              reason: section.name,
            );
          }
          expect(scroll.offset, greaterThan(0));
          scroll.jumpTo(scroll.position.maxScrollExtent);
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<ChoiceChip>(
                  find.byKey(const ValueKey('learn-category-review')),
                )
                .selected,
            isTrue,
          );
          scroll.jumpTo(0);
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('learn-category-words')),
            150,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<ChoiceChip>(
                  find.byKey(const ValueKey('learn-category-words')),
                )
                .selected,
            isTrue,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'unknown and zero stay neutral; real counts and game bests have their actual meaning',
    (tester) async {
      await tester.pumpWidget(catalogTestApp());
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(SoriStageCatalogScreen));
      final t = AppL10n.of(context);
      final snapshot = catalogSnapshot(
        progress: {
          'vocab_packs': const SoriActivityProgress(
            activityId: 'vocab_packs',
            state: SoriActivityState.completed,
            current: 2,
            target: 2,
          ),
          'srs': const SoriActivityProgress(
            activityId: 'srs',
            state: SoriActivityState.completed,
            current: 200,
            target: 200,
          ),
          'pronunciation': const SoriActivityProgress(
            activityId: 'pronunciation',
            state: SoriActivityState.completed,
            current: 100,
            target: 100,
          ),
        },
        bests: {'chosung': 42, 'daily': 0},
      );
      String? status(String id, SoriStageProgressionSnapshot? data) =>
          catalogActivityStatus(
            context,
            soriActivityCatalog.singleWhere((e) => e.id == id),
            data,
          );
      expect(status('vocab_packs', null), isNull);
      expect(status('vocab_packs', catalogSnapshot()), isNull);
      expect(status('vocab_packs', snapshot), t.catalogPacksCompleted(2));
      expect(status('srs', snapshot), isNull);
      expect(
        status('pronunciation', snapshot),
        t.catalogPronunciationPassed(100),
      );
      expect(status('chosung', snapshot), t.catalogBestScore(42));
      expect(status('daily_game', snapshot), isNull);
      // The retired status label must not return when no progress is known.
      expect(find.text('New'), findsNothing);
      expect(find.text('Neu'), findsNothing);
    },
  );

  testWidgets(
    'unavailable progress exposes retry while original routes remain usable',
    (tester) async {
      final controller = LearningFocusController()..value = focus;
      addTearDown(controller.dispose);
      var attempts = 0;
      final opened = <String?>[];
      await tester.pumpWidget(
        catalogTestApp(
          controller: controller,
          onOpen: (_, id) => opened.add(id),
          loadSnapshot: () async {
            if (attempts++ == 0) {
              throw StateError('read unavailable');
            }
            return catalogSnapshot();
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Your progress could not be loaded. You can still practice.'),
        findsOneWidget,
      );
      final t = AppL10n.of(tester.element(find.byType(SoriStageCatalogScreen)));
      await Scrollable.ensureVisible(
        tester.element(find.text(t.btnRetry)),
        alignment: .5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.btnRetry));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(find.text(t.catalogProgressUnavailable), findsNothing);
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const ValueKey('catalog-start-vocab_packs'))),
        alignment: .5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('catalog-start-vocab_packs')));
      await tester.pumpAndSettle();
      expect(opened, ['vocab_packs']);
    },
  );

  testWidgets(
    'image failure is named inside the original slot and does not remove launch or Details',
    (tester) async {
      var starts = 0;
      var details = 0;
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _MissingArtBundle(),
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: Scaffold(
              body: SizedBox(
                width: 200,
                child: SoriCatalogCard(
                  entry: soriActivityCatalog.singleWhere(
                    (e) => e.id == 'vocab_packs',
                  ),
                  onStart: () => starts++,
                  onDetails: () => details++,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No image'), findsOneWidget);
      expect(
        tester.getSize(find.byType(AspectRatio)).aspectRatio,
        closeTo(4 / 3, .001),
      );
      await tester.tap(find.text('No image'));
      await tester.pump();
      expect(starts, 1);
      await tester.tap(
        find.byKey(const ValueKey('catalog-details-vocab_packs')),
      );
      expect(details, 1);
      expect(starts, 1);
    },
  );
  testWidgets(
    'a late old-account return cannot release a newer catalog launch',
    (tester) async {
      await viewport(tester, const Size(390, 844));
      final controller = LearningFocusController()..value = focus;
      addTearDown(controller.dispose);
      addTearDown(cloudWriteSessionController.clear);
      final first = Completer<void>();
      final second = Completer<void>();
      final opened = <String?>[];
      await tester.pumpWidget(
        catalogTestApp(
          controller: controller,
          onOpen: (_, id) async {
            opened.add(id);
            final wait = opened.length == 1
                ? first.future
                : opened.length == 2
                ? second.future
                : Future<void>.value();
            await wait;
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('catalog-quick-vocab_packs')));
      await tester.pump();
      cloudWriteSessionController.acquire('new-account');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('catalog-quick-grammar')));
      await tester.pump();
      first.complete();
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('catalog-quick-vocab_packs')));
      expect(opened, ['vocab_packs', 'grammar']);
      second.complete();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('catalog-quick-vocab_packs')));
      await tester.pumpAndSettle();
      expect(opened, ['vocab_packs', 'grammar', 'vocab_packs']);
      await tester.pumpWidget(const SizedBox());
    },
  );
}

class _MissingArtBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    if (key.contains('illustrations/activities/')) {
      return Future.error(StateError('image unavailable'));
    }
    return rootBundle.load(key);
  }
}
