import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/screens/sori_stage/daily_aufgaben.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';
import 'package:ko_lernen_app/widgets/sori/word_chain_knots.dart';

import 'support/sori_stage_pump.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const day = '2026-12-03';
  YeopjeonWallet wallet(int n) =>
      YeopjeonWallet.grandfather(sarangchaeStage: 0, b2Stage: 0).copyWith(
        balance: n == 0
            ? 0
            : n == 1
            ? 20
            : 30,
        completedSourceIds: {
          if (n > 0) 'unit:L01.U01',
          if (n > 1) 'unit:L01.U02',
        },
        claims: {
          if (n > 0) 'daily:$day:first': 20,
          if (n > 1) 'daily:$day:second': 10,
        },
      );
  test(
    'a completed workbook offers one practice task and no imaginary units',
    () {
      const daily = DailyAufgaben(
        (day: day, unitSlots: 0, practice: 'dailyChallenge'),
        null,
        false,
      );
      expect(daily.total(wallet(0)), 1);
      expect(daily.done(wallet(0)), 0);
      expect(daily.practiceDestination.route, '/daily');
    },
  );

  setUpAll(() async {
    final fonts =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in fonts) {
      final loader = FontLoader(entry['family'] as String);
      for (final font in entry['fonts'] as List) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
    await rootBundle.loadString('assets/five_tabs/scenes.json');
  });
  testWidgets(
    'a seventh win fills only the seventh loop and its glint settles',
    (tester) async {
      final wins = ValueNotifier<int>(6);
      addTearDown(wins.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: ValueListenableBuilder<int>(
            valueListenable: wins,
            builder: (_, count, _) => WordChainKnots(wins: count, target: 10),
          ),
        ),
      );
      Finder knots(String asset) => find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.endsWith('/$asset.webp'),
      );
      expect(knots('reward-knot'), findsNWidgets(6));
      expect(find.byType(ColorFiltered), findsNothing);
      wins.value = 7;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 270));
      expect(knots('reward-knot'), findsNWidgets(7));
      expect(knots('reward-open-silk'), findsNWidgets(3));
      expect(
        find.descendant(
          of: find.byType(ColorFiltered),
          matching: knots('reward-knot'),
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(milliseconds: 280));
      expect(find.byType(ColorFiltered), findsNothing);
    },
  );
  for (final reduced in [false, true]) {
    testWidgets('tag turns on a real gift only, reduced motion=$reduced', (
      tester,
    ) async {
      final gifts = ValueNotifier<int>(0);
      addTearDown(gifts.dispose);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: ValueListenableBuilder<int>(
              valueListenable: gifts,
              builder: (_, count, _) => FiveTabArtwork(
                tabIndex: 4,
                values: {
                  'openableGifts': '$count',
                  'dailyDone': '3',
                  'dailyTotal': '3',
                },
                onAction: (_) {},
                onTabSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      final empty = find.byKey(const ValueKey('gift-tag-quests'));
      final ready = find.byKey(const ValueKey('gift-tag-ready-original'));
      await pumpUntilFound(tester, empty);
      expect(empty, findsOneWidget);
      gifts.value = 1;
      await tester.pump();
      if (!reduced) {
        expect(empty, findsOneWidget);
        await tester.pump(const Duration(milliseconds: 220));
        expect(find.byKey(const ValueKey('gift-tag-ready')), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 160));
      }
      expect(ready, findsOneWidget);
      gifts.value = 2;
      await tester.pump();
      expect(ready, findsOneWidget);
      gifts.value = 0;
      await tester.pump();
      expect(empty, findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  for (final (n, practice, gifts) in [
    (0, false, 0),
    (1, false, 0),
    (2, false, 0),
    (2, true, 0),
    (2, true, 1),
  ]) {
    testWidgets(
      'remaining tasks and actual gift for $n grants, practice=$practice gifts=$gifts',
      (tester) async {
        const size = Size(360, 740);
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final money = wallet(n);
        final daily = DailyAufgaben(
          (day: day, unitSlots: 2, practice: 'wordChain'),
          null,
          practice,
        );
        final destinations = <String>[];
        final boundary = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('de'),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: RepaintBoundary(
              key: boundary,
              child: FiveTabArtwork(
                tabIndex: 4,
                values: {
                  'coins': '${money.balance}',
                  'liveTasks': 'true',
                  'openableGifts': '$gifts',
                  'dailyDone': '${daily.done(money)}',
                  'dailyTotal': '3',
                },
                dailyTasks: DailyAufgabenRows(
                  daily: daily,
                  wallet: money,
                  pending: gifts,
                  wins: 6,
                  open: (route, _) => destinations.add(route),
                ),
                onAction: (_) {},
                onTabSelected: (_) {},
              ),
            ),
          ),
        );
        final nav = find.byKey(const ValueKey('five-tab-nav-4'));
        await pumpUntilFound(tester, nav);
        expect(nav, findsOneWidget);
        final first = find.byKey(const ValueKey('five-tab-grant-20'));
        final second = find.byKey(const ValueKey('five-tab-grant-10'));
        final play = find.byKey(const ValueKey('five-tab-daily-practice'));
        final gift = find.byKey(const ValueKey('five-tab-pending-gift'));
        expect(first, n == 0 ? findsOneWidget : findsNothing);
        expect(second, n == 1 ? findsOneWidget : findsNothing);
        expect(play, practice ? findsNothing : findsOneWidget);
        expect(gift, gifts > 0 ? findsOneWidget : findsNothing);
        expect(
          find.byKey(
            ValueKey(gifts > 0 ? 'gift-tag-ready-original' : 'gift-tag-quests'),
          ),
          findsOneWidget,
        );
        expect(
          find.text('Alles geschafft!'),
          practice && n == 2 ? findsOneWidget : findsNothing,
        );
        expect(find.text('Noch offen'), findsNothing);
        final action = gifts > 0
            ? gift
            : n == 0
            ? first
            : n == 1
            ? second
            : play;
        if (action.evaluate().isNotEmpty) {
          await tester.tap(action);
          expect(
            destinations.single,
            gifts > 0
                ? '/bojagi'
                : n < 2
                ? '/course/study'
                : '/kkeunmari',
          );
        }
        if (gifts == 0) {
          expect(find.bySemanticsLabel('Hanok-Aufgaben'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
        const output = String.fromEnvironment('AUFGABEN_PREVIEW');
        if (output.isNotEmpty) {
          await tester.runAsync(() async {
            for (int i = 0; i < 8; i++) {
              await Future<void>.delayed(const Duration(milliseconds: 75));
              await tester.pump();
            }
            final image =
                await (boundary.currentContext!.findRenderObject()!
                        as RenderRepaintBoundary)
                    .toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await Directory(output).create(recursive: true);
            await File('$output/${daily.done(money)}-of-3-gifts-$gifts.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
