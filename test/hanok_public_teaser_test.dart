import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/config/hanok_release.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/screens/sori_stage/hanok_teaser_screen.dart';

void main() {
  test('private Hanok routes use the public teaser boundary', () {
    for (final route in [
      '/hanok',
      '/hanok/overview',
      '/hanok/sarangbang-overview',
      '/hanok/estate',
      '/hanok/construction?stage=8',
      '/hanok/anbang',
      '/hanok/daecheong',
      '/sarangbang',
      '/sarangbang/furnish',
    ]) {
      expect(isUnfinishedHanokRoute(route), isTrue, reason: route);
    }
    for (final route in ['/bojagi', '/path', '/hanok/practice', '/gye/hub']) {
      expect(isUnfinishedHanokRoute(route), isFalse, reason: route);
    }
  });

  for (final scale in [1.0, 1.8]) {
    testWidgets('courtyard teaser continues learning at text scale $scale', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(360, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var openedLearning = false;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 700),
              textScaler: TextScaler.linear(scale),
              disableAnimations: true,
            ),
            child: HanokTeaserScreen(onLearn: () => openedLearning = true),
          ),
        ),
      );
      expect(find.text('Ein Hof wartet auf dich.'), findsOneWidget);
      expect(find.text('Einladung annehmen'), findsNothing);
      final cta = find.byKey(const ValueKey('hanok-teaser-continue-learning'));
      await tester.ensureVisible(cta);
      await tester.pumpAndSettle();
      expect(tester.getSize(cta).height, greaterThanOrEqualTo(48));
      await tester.tap(cta);
      expect(openedLearning, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
