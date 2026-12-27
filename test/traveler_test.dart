import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/traveler/traveler_catalog.dart';
import 'package:ko_lernen_app/features/traveler/traveler_hand.dart';
import 'package:ko_lernen_app/features/traveler/traveler_picker.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/services/cloud_sync.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/profile_folio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/real_fonts.dart';

Finder _key(String value) => find.byKey(ValueKey(value));

Future<void> _storage([Map<String, Object> values = const {}]) async {
  Storage.resetForTesting();
  SharedPreferences.setMockInitialValues({
    'kl_haptics_enabled': false,
    ...values,
  });
  await Storage.init();
}

Widget _app(
  Widget home, {
  String language = 'de',
  double scale = 1,
  bool reduced = true,
}) => MaterialApp(
  theme: AppTheme.light,
  locale: Locale(language),
  supportedLocales: AppL10n.supportedLocales,
  localizationsDelegates: AppL10n.localizationsDelegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: reduced,
      textScaler: TextScaler.linear(scale),
    ),
    child: child!,
  ),
  home: home,
);

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadSoriRealFonts(materialIcons: true));
  setUp(_storage);

  test('ids are stable, neutral and split into two groups of six', () {
    expect(Traveler.values.map((traveler) => traveler.id), [
      'magnolia',
      'willow',
      'river',
      'azalea',
      'persimmon',
      'plum-blossom',
      'pine',
      'midnight',
      'maple',
      'harvest',
      'reed',
      'moonrise',
    ]);
    for (final group in TravelerGroup.values) {
      expect(
        Traveler.values.where((traveler) => traveler.group == group),
        hasLength(6),
      );
    }
    expect(Traveler.byId(null), isNull);
    expect(Traveler.byId('someone-newer'), isNull);
  });

  test('catalog, manifest and files agree', () {
    final manifest =
        jsonDecode(
              File('docs/assets/TRAVELERS_20261227.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final travelers = manifest['travelers'] as Map<String, dynamic>;
    expect(
      travelers.keys.toSet(),
      Traveler.values.map((traveler) => traveler.id).toSet(),
    );
    final expected = <String>{
      for (final spare in manifest['spareHands'] as List)
        'assets/illustrations/travelers/hand-$spare.webp',
    };
    for (final traveler in Traveler.values) {
      expect((travelers[traveler.id] as Map)['hand'], traveler.hand);
      expected.addAll([
        traveler.figurePath,
        traveler.portraitPath,
        traveler.handPath,
      ]);
    }
    final assets = manifest['assets'] as List;
    expect(assets.map((entry) => (entry as Map)['asset']).toSet(), expected);
    for (final entry in assets) {
      final asset = entry as Map<String, dynamic>;
      expect(
        sha256
            .convert(File(asset['asset'] as String).readAsBytesSync())
            .toString(),
        asset['sha256'],
      );
    }
  });

  test('descriptions name clothing only', () {
    for (final language in ['de', 'en']) {
      final t = lookupAppL10n(Locale(language));
      final texts = Traveler.values
          .map((traveler) => traveler.description(t))
          .toList();
      expect(texts.toSet(), hasLength(12));
      for (final text in texts) {
        expect(
          text.toLowerCase(),
          isNot(
            matches(
              r'\b(frau|mann|woman|man|haut|skin|haar|hair|jung|young|alt|old)\b',
            ),
          ),
        );
      }
    }
  });

  test('the choice is synced, but never replaces a local one', () async {
    var payload = await CloudSync.buildBackupPayload();
    expect(payload['progress'], isNot(contains('traveler')));
    await CloudSync.applyRestorePayload({
      'progress': {'traveler': 'willow'},
    });
    expect(Storage.travelerId, 'willow');
    await CloudSync.applyRestorePayload({
      'progress': {'traveler': 'reed'},
    });
    expect(Storage.travelerId, 'willow');
    payload = await CloudSync.buildBackupPayload();
    expect((payload['progress'] as Map)['traveler'], 'willow');
  });

  testWidgets('nobody is preselected and the button waits for a person', (
    tester,
  ) async {
    _view(tester, const Size(344, 470));
    Traveler? chosen;
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: TravelerPicker(
            actionLabel: 'Reise beginnen',
            onConfirm: (traveler) => chosen = traveler,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(_key('traveler-figure-none'), findsOneWidget);
    expect(_key('traveler-gate'), findsOneWidget);
    await tester.tap(_key('traveler-confirm'), warnIfMissed: false);
    expect(chosen, isNull);

    await tester.tap(_key('traveler-river'));
    await tester.pump();
    expect(_key('traveler-figure-river'), findsOneWidget);
    await tester.tap(_key('traveler-group-men'));
    await tester.pump();
    expect(_key('traveler-river'), findsNothing);
    await tester.tap(_key('traveler-maple'));
    await tester.pump();
    await tester.tap(_key('traveler-confirm'));
    expect(chosen, Traveler.maple);
  });

  for (final language in ['de', 'en']) {
    for (final (size, scale) in const [
      (Size(344, 440), 1.0),
      (Size(344, 440), 1.4),
      (Size(344, 440), 2.0),
      (Size(390, 640), 1.0),
      (Size(828, 230), 1.0),
      (Size(784, 1060), 1.0),
    ]) {
      testWidgets('picker fits $size at $scale in $language', (tester) async {
        _view(tester, size);
        await tester.pumpWidget(
          _app(
            Scaffold(
              body: TravelerPicker(actionLabel: 'Start', onConfirm: (_) {}),
            ),
            language: language,
            scale: scale,
          ),
        );
        await tester.pump();
        for (final id in ['magnolia', 'plum-blossom']) {
          await tester.ensureVisible(_key('traveler-$id'));
          await tester.pump();
          await tester.tap(_key('traveler-$id'));
          await tester.pump();
          expect(
            tester.getSize(_key('traveler-$id')).shortestSide,
            greaterThanOrEqualTo(48),
          );
        }
        await tester.ensureVisible(_key('traveler-confirm'));
        await tester.pump();
        expect(_key('traveler-confirm').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the hand needs a choice and stands still on request', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const TravelerHand(traveler: null)));
    expect(find.byType(Image), findsNothing);
    await tester.pumpWidget(
      _app(const TravelerHand(traveler: Traveler.pine)),
    );
    await tester.pump();
    expect(_key('traveler-hand-pine'), findsOneWidget);
    final resting = tester.getTopLeft(_key('traveler-hand-pine'));
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getTopLeft(_key('traveler-hand-pine')), resting);
  });

  testWidgets('the profile changes a stored traveler', (tester) async {
    _view(tester, const Size(390, 844));
    await _storage({'kl_traveler_v1': 'pine'});
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => ProfileFolio(
            name: 'Mina',
            onGoal: () {},
            onLevel: () {},
            onCompanion: () {},
            onStats: () {},
            onAccount: () {},
            onTraveler: () => showTravelerSheet(context),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      tester.getSize(_key('profile-traveler')).height,
      greaterThanOrEqualTo(48 - 1e-6),
    );
    await tester.tap(_key('profile-traveler'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(_key('traveler-figure-pine'), findsOneWidget);
    await tester.ensureVisible(_key('traveler-moonrise'));
    await tester.pump();
    await tester.tap(_key('traveler-moonrise'));
    await tester.pump();
    await tester.ensureVisible(_key('traveler-confirm'));
    await tester.pump();
    await tester.tap(_key('traveler-confirm'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(Storage.travelerId, 'moonrise');
    expect(find.byType(TravelerPicker), findsNothing);
  });
}
