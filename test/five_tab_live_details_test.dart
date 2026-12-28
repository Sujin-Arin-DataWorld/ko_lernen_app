import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/config/hanok_release.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_home.dart';
import 'package:ko_lernen_app/features/study_library/typed_study_bookmark_store.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/quest.dart';
import 'package:ko_lernen_app/models/personal_room.dart';
import 'package:ko_lernen_app/models/room_layout.dart';
import 'package:ko_lernen_app/models/sarangchae_construction.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/screens/sori_stage/five_tab_lesson_detail.dart';
import 'package:ko_lernen_app/screens/sori_stage/five_tab_reward_ledger.dart';
import 'package:ko_lernen_app/screens/sori_stage/previously_learned_phrase.dart';
import 'package:ko_lernen_app/screens/app_shell.dart';
import 'package:ko_lernen_app/screens/sarangbang_furnish_screen.dart';
import 'package:ko_lernen_app/services/room_layout_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/yeopjeon_wallet_notifier.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';
import 'package:ko_lernen_app/widgets/sori/free_room_layer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/einleitung_capture_assets.dart';
import 'support/sori_stage_pump.dart';

const _detailOutput = String.fromEnvironment('FIVE_TAB_DETAILS_OUTPUT');

Future<void> _roomFixture(int owned) async {
  Storage.resetForTesting();
  final wallet = YeopjeonWallet.grandfather(sarangchaeStage: owned, b2Stage: 0);
  SharedPreferences.setMockInitialValues({
    'kl_tut_home_tour': true,
    'kl_traveler_v1': 'pine',
    Storage.yeopjeonWalletPreferenceKey: wallet.encode(),
  });
  await Storage.init();
  expect(
    YeopjeonWallet.decode((await Storage.readYeopjeonRawJsonStrict())!)
        .sarangchaeOwnedStage,
    owned,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await rootBundle.loadString('assets/five_tabs/scenes.json');
  });
  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  test(
    'daily grants use the selected local day and verified standing quest',
    () {
      const wins = QuestProgress(
        questId: 'q_punggyeong',
        current: 6,
        target: 10,
        active: true,
        completed: false,
        completedAtIso: null,
      );
      final wallet = YeopjeonWallet(
        balance: 50,
        sarangchaeEligibleStage: 0,
        b2EligibleStage: 0,
        sarangchaeOwnedStage: 0,
        b2OwnedStage: 0,
        grandfatheredSarangchaeStage: 0,
        grandfatheredB2Stage: 0,
        completedSourceIds: const {'unit:a1-01', 'unit:a1-02', 'unit:a1-03'},
        reviewedSourceIds: const {},
        claims: const {
          'daily:2026-12-01:first': 20,
          'daily:2026-12-01:second': 10,
          'daily:2026-12-02:first': 20,
        },
      );
      final today = FiveTabRewardProgress.from(wallet, [wins], '2026-12-02');
      expect(today.values['dailyDone'], '1');
      expect(today.values['wordChainWins'], '6');
      expect(today.second, isFalse);
      expect(
        FiveTabRewardProgress.from(null, null, '2026-12-02').values,
        isEmpty,
      );
      expect(
        FiveTabRewardProgress.from(wallet, null, '2026-12-02').values,
        isNot(contains('dailyDone')),
      );
    },
  );

  testWidgets(
    'approved market and hearing examples use the actual corpus and never become previous study',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final items = await tester.runAsync(
        () async => [
          await FiveTabLessonExample.load(hearing: false),
          await FiveTabLessonExample.load(hearing: true),
        ],
      );
      final market = items![0]!;
      final hearing = items[1]!;
      expect(market.scene.id, 'mart_grocery');
      expect(market.phrase.text.ko, market.scene.dialog.first.ko);
      expect(hearing.scene.id, 'bakery_payment_bag');
      expect(hearing.choices.last.text.en, hearing.scene.dialog.first.en);
      expect(hearing.choices.last.correct, isTrue);
      expect(hearing.choices.first.correct, isFalse);
      expect(await PreviouslyLearnedPhrase.load(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: FiveTabLessonDetail(
            tabIndex: 1,
            onTabSelected: (_) {},
            phrase: hearing.phrase,
            example: hearing,
          ),
        ),
      );
      await pumpUntilFound(tester, find.text(hearing.choices.first.text.en));
      final wrong = find.text(hearing.choices.first.text.en);
      await Scrollable.ensureVisible(tester.element(wrong), alignment: .45);
      await pumpSoriStage(tester);
      await tester.tap(wrong);
      await tester.pump();
      expect(find.text('Not quite'), findsOneWidget);
      final right = find.text(hearing.choices.last.text.en);
      await Scrollable.ensureVisible(tester.element(right), alignment: .45);
      await pumpSoriStage(tester);
      await tester.tap(right);
      await tester.pump();
      expect(find.text('Correct!'), findsOneWidget);
      expect(Storage.completedScenarios, isEmpty);
      expect(Storage.xp, 0);

      final heart = find.byKey(const ValueKey('five-tab-detail-bookmark'));
      await Scrollable.ensureVisible(tester.element(heart), alignment: .45);
      await pumpSoriStage(tester);
      await tester.tap(heart);
      await pumpSoriStage(tester);
      final saved = TypedStudyBookmarkStore.production()
          .read()
          .bookmarks
          .single;
      expect(saved.key, hearing.phrase.key);
      expect(saved.secondaryText, hearing.scene.dialog.first.en);
      expect(saved.sourceUnitId, hearing.scene.id);
      expect(await PreviouslyLearnedPhrase.load(), isNull);
      await tester.tap(heart);
      await tester.pump();
      expect(TypedStudyBookmarkStore.production().read().bookmarks, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() async {
        await Storage.addCompletedScenario(market.scene.id);
        final previous = await PreviouslyLearnedPhrase.load();
        expect(previous?.text.ko, market.scene.dialog.first.ko);
        expect(previous?.key, market.phrase.key);
      });
    },
  );

  testWidgets(
    'ledger pairs localized artwork with the live grant and quest labels',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final notifier = YeopjeonWalletNotifier();
      addTearDown(notifier.dispose);
      for (final lang in ['de', 'en']) {
        await tester.pumpWidget(
          MaterialApp(
            key: ValueKey(lang),
            locale: Locale(lang),
            localizationsDelegates: AppL10n.localizationsDelegates,
            supportedLocales: AppL10n.supportedLocales,
            home: FiveTabRewardLedger(
              tabIndex: 4,
              onTabSelected: (_) {},
              initialHanok: false,
              initialQuests: const [],
              wallet: notifier,
            ),
          ),
        );
        final de = lang == 'de';
        final owner = find.byKey(const ValueKey('five-tab-grant-20'));
        final second = find.byKey(const ValueKey('five-tab-grant-10'));
        await pumpUntilFound(tester, owner);
        final l10n = AppL10n.of(tester.element(owner));
        Finder art(Finder parent, String word) => find.descendant(
          of: parent,
          matching: find.byWidgetPredicate(
            (w) =>
                w is Image &&
                w.image is AssetImage &&
                (w.image as AssetImage).assetName ==
                    'assets/quests/lettering/$lang/$word.png',
          ),
        );
        expect(
          art(owner, de ? 'first_dark' : 'ledger_first_dark'),
          findsOneWidget,
        );
        expect(art(second, 'pending_dark'), findsNothing);
        final balance =
            YeopjeonWallet.grandfather(sarangchaeStage: 0, b2Stage: 0).copyWith(
              balance: 20,
              completedSourceIds: const {'unit:a1-01'},
              claims: {'daily:${Storage.todayIso()}:first': 20},
            );
        notifier.value = YeopjeonWalletReadState(wallet: balance);
        await tester.pump();
        expect(art(owner, 'credited_dark'), findsOneWidget);
        expect(art(second, 'pending_dark'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp(l10n.fiveTabsPending)),
          findsWidgets,
        );
        final hanok = find.byKey(const ValueKey('five-tab-hanok-quests'));
        expect(art(hanok, 'hanok_tasks_light'), findsOneWidget);
        await tester.tap(hanok);
        await tester.pump();
        expect(art(hanok, 'hanok_tasks_dark'), findsOneWidget);
        final wind = find.byKey(
          const PageStorageKey('five-tab-quest-q_punggyeong'),
        );
        expect(art(wind, 'q_punggyeong_dark'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp(de ? 'Windspiel' : 'Wind chime')),
          findsWidgets,
        );
        expect(notifier.value.wallet, same(balance));
        notifier.invalidate();
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'small-screen large type keeps the lesson and both ledgers usable',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      Future<void> show(Widget content) => tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: content,
        ),
      );
      final hearing = await tester.runAsync(
        () => FiveTabLessonExample.load(hearing: true),
      );
      await show(
        FiveTabLessonDetail(
          tabIndex: 1,
          onTabSelected: (_) {},
          phrase: hearing!.phrase,
          example: hearing,
        ),
      );
      final answer = find.text(hearing.choices.last.text.en);
      final list = find.byType(Scrollable).first;
      await pumpUntilFound(tester, list);
      await tester.scrollUntilVisible(answer, 110, scrollable: list);
      await Scrollable.ensureVisible(tester.element(answer), alignment: .4);
      await pumpSoriStage(tester);
      expect(answer.hitTestable(), findsOneWidget);
      await tester.tap(answer);
      await tester.pump();
      expect(find.text('Correct!'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await show(
        FiveTabRewardLedger(
          tabIndex: 4,
          onTabSelected: (_) {},
          initialHanok: false,
          initialQuests: const [],
          wallet: null,
        ),
      );
      final hanok = find.byKey(const ValueKey('five-tab-hanok-quests'));
      await pumpUntilFound(tester, hanok);
      expect(tester.getSize(hanok).shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(hanok);
      await pumpSoriStage(tester);
      expect(
        find.byKey(const PageStorageKey('five-tab-quest-q_punggyeong')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('five-tab-detail-nav-4')).hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final owned in [0, SarangchaeConstruction.stageCount]) {
    testWidgets(
      'a pending dashboard still checks confirmed room stage $owned',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        const surface = PersonalRoomSurface.sarangbang;
        late RoomLayoutItem saved;
        await tester.runAsync(() async {
          await _roomFixture(owned);
          if (owned != 0) {
            RoomLayoutService.resetForTesting();
            final added = await RoomLayoutService.addItem(
              surface,
              RoomAssetKind.sticker,
              '12',
            );
            final initial = added.layouts[surface]!.single;
            final moved = await RoomLayoutService.updateItem(
              surface,
              initial.copyWith(x: .32, y: .60, width: .21, rotation: .2),
            );
            saved = moved.layouts[surface]!.single;
          }
        });
        final layoutBeforeView = Storage.roomLayoutsV3Raw;
        final nav = GlobalKey<NavigatorState>();
        final pending = Completer<SoriStageProgressionSnapshot>();
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: nav,
            locale: const Locale('en'),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: AppShell(loadTodaySnapshot: () => pending.future),
            routes: {
              '/sarangbang': (_) =>
                  const Scaffold(body: Text('existing study route')),
              '/sarangbang/furnish': (_) => const SarangbangFurnishScreen(),
            },
          ),
        );
        final hanok = find.byKey(const ValueKey('five-tab-nav-3'));
        await pumpUntilFound(tester, hanok);
        await tester.tap(hanok);
        await pumpSoriStage(tester);
        final home = find.byType(HanokRuinHome);
        await pumpUntilFound(tester, home);
        final room = find.byKey(const ValueKey('hanok-ruin-primary'));
        await pumpUntilFound(tester, room);
        if (owned == 0) {
          // No room is offered before the Sarangchae stands. The guard behind
          // the action still sends unfinished owners to the study route.
          tester.widget<HanokRuinHome>(home).onRoom();
        } else {
          await tester.tap(
            find.byKey(const ValueKey('hanok-ruin-estate-toggle')),
          );
          await pumpSoriStage(tester);
          await tester.tap(room);
        }
        await pumpSoriStage(tester);
        final illustration = find.byWidgetPredicate(
          (w) =>
              w is FiveTabDetailIllustration && w.assetId == 'p1-art-roomart',
        );
        final target = owned == SarangchaeConstruction.stageCount
            ? illustration
            : find.text('existing study route');
        await pumpUntilFound(tester, target);
        expect(target, findsOneWidget);
        if (owned == 0) {
          expect(illustration, findsNothing);
        } else {
          final overlay = find.byType(FreeRoomLayer);
          expect(tester.widget<FreeRoomLayer>(overlay).items.single, saved);
          expect(tester.widget<FreeRoomLayer>(overlay).interactive, isFalse);
          expect(Storage.roomLayoutsV3Raw, layoutBeforeView);
          final furnish = find.byKey(const ValueKey('five-tab-room-furnish'));
          await tester.scrollUntilVisible(
            furnish,
            120,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(furnish);
          await pumpSoriStage(tester);
          expect(find.byType(SarangbangFurnishScreen), findsOneWidget);
          final moved = await tester.runAsync(
            () => RoomLayoutService.updateItem(
              surface,
              saved.copyWith(x: .71, y: .23, rotation: .35),
            ),
          );
          nav.currentState!.pop();
          await pumpSoriStage(tester);
          expect(
            tester.widget<FreeRoomLayer>(overlay).items.single,
            moved!.layouts[surface]!.single,
          );
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
      skip: !showUnfinishedHanok,
    );
  }

  testWidgets(
    'capture live lesson, ledger and owned room routes from the five-tab shell',
    skip: _detailOutput.isEmpty,
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(540, 1080);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final navigation = GlobalKey<NavigatorState>();
      final boundary = GlobalKey();
      await tester.runAsync(() async {
        await loadEinleitungFonts();
        const fonts = {
          'FiveGold': 'gold',
          'FiveHeading': 'aufgabenkopf',
          'FiveNumber': 'lektionszahl',
          'FiveQuest': 'belohnungenaufgabe',
        };
        for (final font in fonts.entries) {
          final loader = FontLoader(font.key)
            ..addFont(
              rootBundle.load('assets/five_tabs/fonts/${font.value}.ttf'),
            );
          await loader.load();
        }
        await FiveTabLessonExample.load(hearing: false);
        await FiveTabLessonExample.load(hearing: true);
        await _roomFixture(SarangchaeConstruction.stageCount);
      });
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            navigatorKey: navigation,
            locale: const Locale('de'),
            theme: AppTheme.light,
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: const AppShell(),
          ),
        ),
      );

      Finder key(String value) => find.byKey(ValueKey(value));
      Future<void> tap(String value) async {
        final target = key(value);
        await pumpUntilFound(tester, target);
        await pumpSoriStage(tester);
        expect(target.hitTestable(), findsOneWidget, reason: value);
        await tester.tap(target);
        await pumpSoriStage(tester);
      }

      Future<void> capture(String name, String ready) async {
        await pumpUntilFound(tester, key(ready));
        expect(key(ready), findsOneWidget);
        await settleEinleitungCaptureAssets(tester);
        await pumpSoriStage(tester, frames: 3);
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage();
          try {
            final bitmap = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            final directory = await Directory(_detailOutput)
                .create(recursive: true);
            await File('${directory.path}/$name.png').writeAsBytes(
              bitmap!.buffer.asUint8List(
                bitmap.offsetInBytes,
                bitmap.lengthInBytes,
              ),
            );
          } finally {
            image.dispose();
          }
        });
      }

      await tap('five-tab-nav-1');
      await tap('five-tab-action-scenarios');
      await capture('market', 'five-tab-detail-bookmark');
      navigation.currentState!.pop();
      await pumpSoriStage(tester);
      await tap('five-tab-action-listening');
      await capture('hearing', 'five-tab-detail-bookmark');
      await tap('five-tab-detail-nav-4');
      await tap('five-tab-action-dailyQuests');
      await capture('daily-ledger', 'five-tab-grant-20');
      await tap('five-tab-hanok-quests');
      await capture('hanok-ledger', 'five-tab-hanok-quests');
      await tap('five-tab-detail-nav-3');
      final owned = find.byWidgetPredicate(
        (w) =>
            w is FiveTabArtwork &&
            w.values['ownedSarangchaeStage'] ==
                '${SarangchaeConstruction.stageCount}',
      );
      await pumpUntilFound(tester, owned);
      expect(
        owned,
        findsOneWidget,
        reason: 'Validated local owned-room fixture',
      );
      await tap('hanok-ruin-estate-toggle');
      await tap('hanok-ruin-primary');
      await capture('owned-sarangbang', 'five-tab-detail-nav-3');
      expect(Storage.xp, 0);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
