import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';
import 'package:ko_lernen_app/widgets/sori/profile_hopae.dart';

void main() {
  late Map<String, dynamic> scenes;
  setUpAll(() async {
    final face = FontLoader('MaruBuri');
    face.addFont(rootBundle.load('assets/fonts/MaruBuri/MaruBuri-Bold.otf'));
    await face.load();
    final json = jsonDecode(
      await rootBundle.loadString('assets/five_tabs/scenes.json'),
    );
    scenes = Map<String, dynamic>.from(json['screens'] as Map);
  });

  for (final (size, insets) in const [
    (Size(320, 568), EdgeInsets.only(top: 20)),
    (Size(430, 932), EdgeInsets.only(top: 54, bottom: 34)),
    (Size(540, 1080), EdgeInsets.zero),
  ]) {
    testWidgets(
      'Separate illustrated destinations at ${size.width.toInt()} dp',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        var index = 0;
        var profileName = 'Christian';
        late StateSetter rebuild;
        final events = <String>[];
        Finder action(String id) => find.byKey(ValueKey('five-tab-action-$id'));
        Finder nav(int id) => find.byKey(ValueKey('five-tab-nav-$id'));
        Rect rect(String id) => tester.getRect(action(id));

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppL10n.localizationsDelegates,
            supportedLocales: AppL10n.supportedLocales,
            home: StatefulBuilder(
              builder: (context, update) {
                rebuild = update;
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    padding: insets,
                    viewPadding: insets,
                    disableAnimations: true,
                  ),
                  child: FiveTabArtwork(
                    tabIndex: index,
                    values: {
                      'profileName': profileName,
                      'coins': '38',
                      'selectedLevel': 'A2',
                      'unitLevel': 'A2.1',
                    },
                    onTabSelected: (next) => update(() => index = next),
                    onAction: events.add,
                  ),
                );
              },
            ),
          ),
        );
        for (var i = 0; nav(0).evaluate().isEmpty && i < 80; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 15)),
          );
          await tester.pump();
        }

        Future<void> go(Finder target) async {
          await tester.tap(target);
          await tester.pump();
        }

        Future<void> expectTap(Offset at, String id) async {
          final count = events.length;
          await tester.tapAt(at);
          await tester.pump();
          expect(events.skip(count), [id]);
        }

        void vertical(String top, String bottom) => expect(
          rect(bottom).top - rect(top).bottom,
          greaterThanOrEqualTo(7.99),
          reason: '$top / $bottom',
        );
        void horizontal(String left, String right) => expect(
          rect(right).left - rect(left).right,
          greaterThanOrEqualTo(7.99),
          reason: '$left / $right',
        );
        void minimum(String id) {
          expect(
            rect(id).shortestSide,
            greaterThanOrEqualTo(47.99),
            reason: id,
          );
        }

        Rect ink(String page, String id) {
          final source = (scenes[page]['layers'] as List).singleWhere(
            (l) => l['id'] == id,
          );
          final src = source['rect'] as List,
              ink = (source['inkRect'] ?? src) as List;
          final frame = tester.getRect(
            find.byKey(ValueKey('five-tab-layer-$id')),
          );
          return Rect.fromLTWH(
            frame.left + (ink[0] - src[0]) * frame.width / src[2],
            frame.top + (ink[1] - src[1]) * frame.height / src[3],
            ink[2] * frame.width / src[2],
            ink[3] * frame.height / src[3],
          );
        }

        Future<void> hud(String page, {bool level = false}) async {
          for (final id in [
            'profile',
            'coins',
            'settings',
            if (level) 'level',
          ]) {
            minimum(id);
          }
          horizontal('coins', 'settings');
          horizontal('profile', 'coins');
          final tag = find.byType(ProfileHopae);
          expect(tester.widget<ProfileHopae>(tag).name, profileName);
          expect(
            tester.getSemantics(action('profile')).label,
            contains(profileName),
          );
          final tagRect = tester.getRect(tag);
          final face = tester.widget<ProfileHopae>(tag).size!;
          expect(
            tagRect.width / tagRect.height,
            closeTo(face.aspectRatio, 0.001),
          );
          final hit = rect('profile').inflate(.01);
          expect(
            hit.contains(tagRect.topLeft) && hit.contains(tagRect.bottomRight),
            isTrue,
          );
          await expectTap(tagRect.centerRight - const Offset(1, 0), 'profile');
          for (final (id, layer) in [
            ('coins', 'hud-wallet'),
            ('settings', 'hud-gear'),
            ('profile', 'hud-cloud'),
          ]) {
            final image = ink(page, layer), hit = rect(id).inflate(.01);
            expect(
              hit.contains(image.topLeft) && hit.contains(image.bottomRight),
              isTrue,
              reason: '$page / $id',
            );
            await expectTap(image.center, id);
          }
          if (level) {
            vertical('coins', 'level');
            vertical('settings', 'level');
            final caret = ink(page, 'hud-level-caret');
            expect(rect('level').inflate(.01).contains(caret.center), isTrue);
          }
        }

        Future<void> menu(String heading) async {
          final headingRect = rect(heading);
          await go(action('level'));
          final menu = tester.getRect(
            find.byKey(const ValueKey('five-tab-level-menu')),
          );
          if (menu.overlaps(headingRect)) expect(action(heading), findsNothing);
          expect(menu.right, lessThanOrEqualTo(rect('level').left - 7.99));
          final item = find.byKey(const ValueKey('five-tab-level-A2'));
          final chip = tester.getRect(item);
          expect(chip.shortestSide, greaterThanOrEqualTo(47.99));
          await expectTap(chip.center, 'level:A2');
          expect(action(heading), findsOneWidget);
        }

        await hud('heute');
        for (final name in [
          'Michael',
          'Christophine',
          '가나다라마바사아자차카타',
          '가나다라마바사아자차' * 4,
          '진',
          'A\u0308nne',
        ]) {
          rebuild(() => profileName = name);
          await tester.pump();
          await hud('heute');
        }
        rebuild(() => profileName = 'Christophine');
        await tester.pump();
        await go(nav(1));
        await hud('lernen-1', level: true);
        await menu('courses');
        horizontal('hangul', 'nextBook');
        vertical('nextBook', 'continue');
        vertical('courses', 'pronunciation');
        vertical('level', 'vocab');
        minimum('hangul');
        minimum('nextBook');
        await expectTap(
          Offset(rect('hangul').right - 1, rect('nextBook').center.dy),
          'hangul',
        );
        await expectTap(ink('lernen-1', 'book-hangul-giyeok').center, 'hangul');
        final count = events.length;
        await tester.tapAt(
          Offset(rect('hangul').right + 4, rect('nextBook').center.dy),
        );
        await tester.pump();
        expect(events.length, count);
        expect(action('nextBook'), findsOneWidget);
        await go(action('nextBook'));
        await hud('lernen-2', level: true);
        horizontal('previousBook', 'smallTalk');
        vertical('previousBook', 'learningPath');
        vertical('courses', 'dailyLetter');
        vertical('level', 'review');
        minimum('previousBook');
        minimum('smallTalk');
        await expectTap(
          Offset(rect('smallTalk').left + 1, rect('previousBook').center.dy),
          'smallTalk',
        );
        await go(action('previousBook'));
        expect(action('nextBook'), findsOneWidget);

        await go(nav(2));
        await hud('spiele-1', level: true);
        await menu('games');
        vertical('games', 'dailyChallenge');
        expect(
          tester.getRect(nav(0)).top - rect('ownWords').bottom,
          greaterThanOrEqualTo(15.99),
        );
        await go(action('ownWords'));
        await hud('spiele-2');
        expect(action('level'), findsNothing);
        await go(action('gameBack'));
        expect(action('level'), findsOneWidget);
        await go(nav(3));
        await hud('hanok');
        for (final id in [
          'sectionMeinHanok',
          'sectionGye',
          'sectionDancheong',
        ]) {
          minimum(id);
          vertical('settings', id);
          vertical(id, 'hanok');
        }
        horizontal('sectionMeinHanok', 'sectionGye');
        horizontal('sectionGye', 'sectionDancheong');
        vertical('hanokBook', 'hanokQuests');
        minimum('hanokBook');
        minimum('hanokQuests');
        expect(
          tester.getRect(nav(0)).top - rect('hanokQuests').bottom,
          greaterThanOrEqualTo(15.99),
        );
        await expectTap(
          rect('hanokBook').bottomCenter - const Offset(0, 1),
          'hanokBook',
        );
        final countAtBook = events.length;
        await tester.tapAt(rect('hanokBook').bottomCenter + const Offset(0, 4));
        await tester.pump();
        expect(events.length, countAtBook);
        await expectTap(
          rect('hanokQuests').topCenter + const Offset(0, 1),
          'hanokQuests',
        );
        await expectTap(rect('hanok').center, 'hanok');
        minimum('roomSign');
        expect(rect('hanok').overlaps(rect('roomSign')), isFalse);
        expect(find.bySemanticsLabel('Enter the Sarangbang'), findsOneWidget);
        final estate = tester.getRect(
          find.byKey(const ValueKey('five-tab-layer-hanok-hanok-plate')),
        );
        final paintedSign =
            estate.topLeft +
            Offset(409 * estate.width / 540, 413.5 * estate.height / 1080);
        expect(rect('roomSign').contains(paintedSign), isTrue);
        await expectTap(paintedSign, 'room');
        await expectTap(ink('hanok', 'hanok-gate').center, 'room');
        await go(action('sectionGye'));
        await hud('hanok-gye');
        await go(action('sectionDancheong'));
        await hud('hanok-dancheong');
        await go(nav(4));
        await hud('belohnungen');
        rebuild(() => profileName = '');
        await tester.pump();
        expect(find.byType(ProfileHopae), findsNothing);
        expect(
          tester.getSemantics(action('profile')).label,
          isNot(contains('Christophine')),
        );
        await expectTap(ink('belohnungen', 'hud-cloud').center, 'profile');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
