import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';
import 'package:ko_lernen_app/widgets/quest_lettering.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final wordSizes = <String, Size>{};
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
    for (final lang in ['de', 'en']) {
      for (final word in [
        'first',
        'second',
        'chain',
        'credited',
        'open',
        'q_punggyeong',
        'collected',
        'ready',
        'plus_bojagi',
      ]) {
        final path = 'assets/quests/lettering/$lang/${word}_light.png';
        final bytes = await rootBundle.loadBuffer(path);
        final descriptor = await ui.ImageDescriptor.encoded(bytes);
        wordSizes[path] = Size(
          descriptor.width.toDouble(),
          descriptor.height.toDouble(),
        );
        descriptor.dispose();
        bytes.dispose();
      }
    }
  });
  for (final (size, inset) in const [
    (Size(320, 568), EdgeInsets.only(top: 20)),
    (Size(430, 932), EdgeInsets.only(top: 54, bottom: 34)),
    (Size(540, 1080), EdgeInsets.zero),
  ]) {
    testWidgets(
      'Real reward states, type and independent actions at ${size.width.toInt()} dp',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        var language = 'de', done = 0, collected = false;
        var typeScale = 1.0;
        final events = <String>[];
        late StateSetter update;
        Finder action(String id) => find.byKey(ValueKey('five-tab-action-$id'));
        Finder layer(String id) => find.byKey(ValueKey('five-tab-layer-$id'));
        Rect hit(String id) => tester.getRect(action(id));
        Rect ink(String id) => tester.getRect(layer(id));
        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, change) {
              update = change;
              return MaterialApp(
                locale: Locale(language),
                supportedLocales: const [Locale('de'), Locale('en')],
                localizationsDelegates: const [
                  AppL10n.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      padding: inset,
                      viewPadding: inset,
                      disableAnimations: true,
                      textScaler: TextScaler.linear(typeScale),
                    ),
                    child: FiveTabArtwork(
                      tabIndex: 4,
                      onTabSelected: (_) {},
                      onAction: events.add,
                      values: {
                        'coins': '38',
                        'dailyDone': '$done',
                        'firstUnitCredited': '${done > 0}',
                        'secondUnitCredited': '${done == 3}',
                        'wordChainWins':
                            '${done == 0
                                ? 0
                                : done == 1
                                ? 6
                                : 10}',
                        'wordChainTarget': '10',
                        'ownsWindChime': '$collected',
                        'pendingWindChime': '${done == 3 && !collected}',
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        );
        for (
          var i = 0;
          i < 80 && action('dailyQuests').evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 15)),
          );
          await tester.pump();
        }
        final actions = [
          'settings',
          'coins',
          'profile',
          'rewards',
          'collection',
          'dailyQuests',
          'creditedAmount',
          'openAmount',
          'knot',
          'chime',
        ];
        for (final (i, a) in actions.indexed) {
          expect(hit(a).shortestSide, greaterThanOrEqualTo(47.99), reason: a);
          for (final b in actions.skip(i + 1)) {
            final x = hit(a), y = hit(b);
            final gaps = [
              x.left - y.right,
              y.left - x.right,
              x.top - y.bottom,
              y.top - x.bottom,
            ]..sort();
            expect(gaps.last, greaterThanOrEqualTo(7.99), reason: '$a and $b');
          }
        }
        final chest = ink('rewards-hd-chest');
        final paintedWidth = 518 * chest.width / 540;
        if (size.width == 540) {
          expect(chest.width, closeTo(540, .01));
        } else {
          expect(
            paintedWidth,
            inInclusiveRange(size.width - 16, size.width - 8),
          );
        }
        expect(chest.height / chest.width, closeTo(2, .001));
        Future<void> tapRoute(String id) async {
          final count = events.length;
          await tester.tap(action(id));
          await tester.pump();
          expect(events.skip(count), [id]);
        }

        await tapRoute('dailyQuests');
        await tapRoute('collection');
        Rect wordInk(String id, double floor, String word) {
          final image = find.descendant(
            of: layer(id),
            matching: find.byType(Image),
          );
          final path =
              (tester.widget<Image>(image).image as AssetImage).assetName;
          expect(
            path,
            'assets/quests/lettering/$language/${word}_light.png',
            reason: id,
          );
          final render = tester.renderObject<RenderImage>(image);
          final source = wordSizes[path]!;
          final frame = tester.getRect(image);
          final ink = (render.alignment as Alignment).inscribe(
            applyBoxFit(BoxFit.contain, source, frame.size).destination,
            frame,
          );
          expect(ink.height, greaterThanOrEqualTo(floor - .01), reason: id);
          return ink;
        }

        Rect glyph(String id, double floor, String value) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(of: layer(id), matching: find.byType(RichText)),
          );
          final span = paragraph.text;
          expect(span.toPlainText(), value);
          final transform = paragraph.getTransformTo(null);
          final physicalScale =
              (MatrixUtils.transformPoint(transform, const Offset(0, 1)) -
                      MatrixUtils.transformPoint(transform, Offset.zero))
                  .distance;
          expect(
            span.style!.fontSize! * physicalScale,
            greaterThanOrEqualTo(floor - .01),
            reason: id,
          );
          expect(span.style!.fontFamily, 'FiveQuest');
          expect(span.style!.decoration, TextDecoration.none);
          expect(paragraph.didExceedMaxLines, isFalse, reason: id);
          final bounds = paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: value.length),
              )
              .map((r) => MatrixUtils.transformRect(transform, r.toRect()))
              .reduce((a, b) => a.expandToInclude(b));
          expect(
            bounds.left,
            greaterThanOrEqualTo(ink(id).left - .8),
            reason: id,
          );
          expect(
            bounds.right,
            lessThanOrEqualTo(ink(id).right + .8),
            reason: id,
          );
          return bounds;
        }

        for (final lang in ['de', 'en']) {
          for (final (count, owns) in [
            (0, false),
            (1, false),
            (3, false),
            (3, true),
          ]) {
            update(() {
              language = lang;
              done = count;
              collected = owns;
            });
            await tester.pump();
            final daily = glyph('rewards-daily-count', 12, '$done/3');
            final marks = find.descendant(
              of: layer('rewards-daily-diamonds'),
              matching: find.byType(QuestProgressMarks),
            );
            expect(
              tester.widget<QuestProgressMarks>(marks).states,
              List.generate(3, (i) => i < done),
            );
            final diamonds = tester.getRect(marks);
            expect(diamonds.right, lessThanOrEqualTo(daily.left - .99));
            final status0 = wordInk(
              'reward-status-0',
              12.5,
              done > 0 ? 'credited' : 'open',
            );
            final status1 = wordInk(
              'reward-status-1',
              12.5,
              done == 3 ? 'credited' : 'open',
            );
            final chain = glyph(
              'reward-chain-count',
              12,
              '${done == 0
                  ? 0
                  : done == 1
                  ? 6
                  : 10}/10',
            );
            final wind = wordInk('reward-wind-label', 14, 'q_punggyeong');
            final caption = wordInk(
              'reward-bojagi-caption',
              12.5,
              owns
                  ? 'collected'
                  : done == 3
                  ? 'ready'
                  : 'plus_bojagi',
            );
            expect(wind.bottom, lessThanOrEqualTo(caption.top - 1));
            expect(daily.overlaps(status0), isFalse);
            expect(chain.overlaps(status1), isFalse);
            final first = wordInk('reward-row-lettering-0', 14, 'first');
            final second = wordInk('reward-row-lettering-1', 14, 'second');
            final word = wordInk('reward-row-lettering-2', 14, 'chain');
            expect(first.height, greaterThan(status0.height));
            expect(second.height, greaterThan(status1.height));
            expect(diamonds.overlaps(first) || daily.overlaps(first), isFalse);
            expect(first.bottom, lessThanOrEqualTo(status0.top));
            expect(second.bottom, lessThanOrEqualTo(status1.top));
            expect(word.bottom, lessThanOrEqualTo(chain.top));
          }
        }
        // These previews play the two separately authored amount tracks. Opening
        // either preview preserves the supplied balance and progress.
        final eventCount = events.length;
        for (final (id, art) in [
          ('creditedAmount', 'reward-plus20'),
          ('openAmount', 'reward-plus10'),
        ]) {
          final before = ink(art);
          await tester.tap(action(id));
          await tester.pump();
          expect(ink(art).left, isNot(closeTo(before.left, .02)));
          expect(events.length, eventCount);
        }
        await tester.tap(action('chime'));
        await tester.pump();
        expect(
          find.descendant(
            of: layer('reward-chime-fish'),
            matching: find.byType(Transform),
          ),
          findsWidgets,
        );
        await tester.tap(action('knot'));
        await tester.pump();
        expect(
          find.descendant(
            of: layer('reward-knot-10'),
            matching: find.byType(ColorFiltered),
          ),
          findsOneWidget,
        );
        expect(events.length, eventCount);
        update(() => typeScale = 2);
        await tester.pump();
        await tester.ensureVisible(action('dailyQuests'));
        await tester.pump();
        expect(hit('dailyQuests').height, greaterThanOrEqualTo(48));
        expect(
          find.descendant(
            of: action('dailyQuests'),
            matching: find.textContaining('3/3'),
          ),
          findsOneWidget,
        );
        await tapRoute('dailyQuests');
        await tester.ensureVisible(action('collection'));
        await tester.pump();
        expect(
          find.descendant(
            of: action('collection'),
            matching: find.textContaining('Unwrap gift'),
          ),
          findsOneWidget,
        );
        await tapRoute('collection');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
