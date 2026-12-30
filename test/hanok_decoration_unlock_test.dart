import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/hanok_estate.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/screens/sarangbang_furnish_gate.dart';
import 'package:ko_lernen_app/theme.dart';

YeopjeonWallet _wallet(int owned) => YeopjeonWallet(
  balance: 0,
  sarangchaeEligibleStage: owned,
  b2EligibleStage: 0,
  sarangchaeOwnedStage: owned,
  b2OwnedStage: 0,
  grandfatheredSarangchaeStage: owned,
  grandfatheredB2Stage: 0,
  claims: const {},
  completedSourceIds: const {},
  reviewedSourceIds: const {},
);

Future<void> _pump(
  WidgetTester tester,
  Future<YeopjeonWallet> Function() load, {
  String language = 'de',
}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: Locale(language),
      localizationsDelegates: AppL10n.localizationsDelegates,
      supportedLocales: AppL10n.supportedLocales,
      home: SarangbangFurnishGate(
        loadWallet: load,
        child: const Text('furnish'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  test('rooms wait for the Sarangchae, yards for all eleven buildings', () {
    expect(HanokEstate.seasonStageCount, 128);
    expect(
      HanokEstateBuilding.values.fold(0, (sum, b) => sum + b.stageCount),
      HanokEstate.seasonStageCount,
    );
    expect(HanokEstate.roomsOpen(15), isFalse);
    expect(HanokEstate.roomsOpen(16), isTrue);
    expect(HanokEstate.yardsOpen(16), isFalse);
    expect(HanokEstate.yardsOpen(HanokEstate.readySeasonStage), isFalse);
    expect(HanokEstate.yardsOpen(127), isFalse);
    expect(HanokEstate.yardsOpen(128), isTrue);
  });

  for (final (language, title) in [
    ('de', 'Erst das Sarangchae, dann die Einrichtung'),
    ('en', 'First the Sarangchae, then the furnishings'),
  ]) {
    testWidgets('an unfinished Sarangchae keeps the room shut ($language)', (
      tester,
    ) async {
      await _pump(tester, () async => _wallet(15), language: language);
      expect(find.text(title), findsOneWidget);
      expect(find.text('furnish'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a finished Sarangchae opens the room', (tester) async {
    await _pump(tester, () async => _wallet(16));
    expect(find.text('furnish'), findsOneWidget);
  });

  testWidgets('a failed read can be repeated', (tester) async {
    var calls = 0;
    await _pump(tester, () async {
      calls += 1;
      return calls == 1 ? throw StateError('read') : _wallet(16);
    });
    expect(find.text('furnish'), findsNothing);
    await tester.tap(find.text('Erneut versuchen'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('furnish'), findsOneWidget);
  });
}
