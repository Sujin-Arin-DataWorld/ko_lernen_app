import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/hanok_building/hanok_part_voice_step.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_estate.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_home.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_journey.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_scene.dart';
import 'package:ko_lernen_app/features/traveler/traveler_catalog.dart';
import 'package:ko_lernen_app/features/traveler/traveler_hand.dart';
import 'package:ko_lernen_app/features/traveler/traveler_picker.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/sarangchae_construction.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/yeopjeon_service.dart';
import 'package:ko_lernen_app/services/yeopjeon_wallet_notifier.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/real_fonts.dart';
import 'support/sori_speech_stubs.dart';

/// [owned] stages predate the ledger; every further eligible one is unpaid.
YeopjeonWallet ruinWallet({int owned = 0, int? eligible}) {
  final unlocked = eligible ?? owned;
  return YeopjeonWallet(
    balance: YeopjeonWallet.nextConstructionCost * (unlocked - owned),
    sarangchaeEligibleStage: unlocked,
    b2EligibleStage: 0,
    sarangchaeOwnedStage: owned,
    b2OwnedStage: 0,
    grandfatheredSarangchaeStage: owned,
    grandfatheredB2Stage: 0,
    claims: {
      for (var stage = owned + 1; stage <= unlocked; stage++)
        'milestone:s:$stage': YeopjeonWallet.nextConstructionCost,
    },
    completedSourceIds: const {},
    reviewedSourceIds: const {},
  );
}

YeopjeonWallet _afterPurchase(YeopjeonWallet wallet) => wallet.copyWith(
  balance: wallet.balance - YeopjeonWallet.nextConstructionCost,
  sarangchaeOwnedStage: wallet.sarangchaeOwnedStage + 1,
);

class _Harness {
  _Harness(YeopjeonWallet wallet)
    : ledger = ValueNotifier(YeopjeonWalletReadState(wallet: wallet));

  final ValueNotifier<YeopjeonWalletReadState> ledger;
  int purchases = 0;
  int refreshes = 0;
  int study = 0;
  int lessons = 0;
  int rooms = 0;
  int stories = 0;
  Future<YeopjeonTransactionResult> Function()? build;

  Future<YeopjeonTransactionResult> _buy() async {
    purchases++;
    if (build case final custom?) {
      return custom();
    }
    final wallet = _afterPurchase(ledger.value.wallet!);
    return YeopjeonTransactionResult(
      status: YeopjeonTransactionStatus.built,
      amount: -YeopjeonWallet.nextConstructionCost,
      wallet: wallet,
    );
  }
}

void main() {
  late SarangchaeConstruction construction;

  setUpAll(() async {
    await loadSoriRealFonts(materialIcons: true);
    construction = SarangchaeConstruction.fromJson(
      jsonDecode(File(SarangchaeConstruction.assetPath).readAsStringSync()),
    );
  });

  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({
      'kl_haptics_enabled': false,
      'kl_traveler_v1': Traveler.pine.id,
    });
    await Storage.init();
    await Storage.setSndMaster(false);
  });

  Future<void> show(
    WidgetTester tester,
    _Harness harness, {
    Size size = const Size(390, 640),
    String language = 'de',
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(harness.ledger.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: Locale(language),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: harness.ledger,
            builder: (context, wallet, _) => HanokRuinHome(
              wallet: wallet,
              buildNext: harness._buy,
              loadConstruction: () async => construction,
              onStudy: () => harness.study++,
              onFirstLesson: () => harness.lessons++,
              onRoom: () => harness.rooms++,
              onStories: () => harness.stories++,
              onWalletChanged: () async => harness.refreshes++,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Finder key(String value) => find.byKey(ValueKey(value));
  Future<void> tap(WidgetTester tester, String value) async {
    await tester.tap(key(value));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  Future<void> primary(WidgetTester tester) =>
      tap(tester, 'hanok-ruin-primary');
  String picture(WidgetTester tester) =>
      tester.widget<HanokRuinPicture>(find.byType(HanokRuinPicture)).name;
  String title(WidgetTester tester) =>
      tester.widget<Text>(key('hanok-ruin-title')).data!;

  testWidgets('first visit: gate, first syllable, three free jobs, lesson', (
    tester,
  ) async {
    final speech = stubSoriSpeech();
    final harness = _Harness(ruinWallet());
    await show(tester, harness);

    expect(find.byType(HanokRuinGateScene), findsOneWidget);
    expect(key('hanok-ruin-estate-toggle'), findsNothing);
    await primary(tester);
    expect(find.byType(HanokRuinGateScene), findsNothing);
    expect(picture(tester), 'm0');
    expect(find.byType(TravelerHand), findsOneWidget);

    await primary(tester);
    expect(find.byType(HanokRuinBookScene), findsOneWidget);
    expect(find.byType(TravelerHand), findsNothing);
    expect(key('hanok-ruin-primary'), findsNothing);
    await tap(tester, 'hanok-ruin-letter-ㅇ');
    expect(speech.spoken, isEmpty);
    await tap(tester, 'hanok-ruin-letter-ㅏ');
    expect(speech.spoken, ['아']);
    expect(Storage.hanokRuinSteps, containsAll(['gate', 'book']));
    await primary(tester);
    expect(title(tester), 'TalSunbi ist wach');
    expect(key('hanok-ruin-talsunbi'), findsOneWidget);
    expect(Storage.hanokRuinSteps, hasLength(2));
    await primary(tester);
    expect(find.byType(HanokRuinBookScene), findsNothing);

    final seen = <String>[picture(tester)];
    for (var job = 0; job < 3; job++) {
      await primary(tester);
      seen.add(picture(tester));
    }
    expect(seen, ['m0', 'm1', 'm2', 'm3']);
    expect(harness.lessons, 0);
    await primary(tester);
    expect(harness.lessons, 1);

    expect(harness.purchases, 0);
    expect(harness.refreshes, 0);
    expect(harness.ledger.value.wallet!.balance, 0);
    expect(Storage.hanokRuinSteps.toSet(), {
      for (final step in HanokRuinStep.beginning) step.id,
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('a first visit chooses a traveler before the gate', (
    tester,
  ) async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({'kl_haptics_enabled': false});
    await Storage.init();
    await show(tester, _Harness(ruinWallet()));
    expect(find.byType(TravelerPicker), findsOneWidget);
    expect(find.byType(HanokRuinGateScene), findsNothing);
    await tap(tester, 'traveler-confirm');
    expect(find.byType(TravelerPicker), findsOneWidget);
    await tap(tester, 'traveler-group-men');
    await tap(tester, 'traveler-reed');
    await tap(tester, 'traveler-confirm');
    expect(Storage.travelerId, 'reed');
    expect(find.byType(HanokRuinGateScene), findsOneWidget);
    await primary(tester);
    expect(key('traveler-hand-reed'), findsOneWidget);
  });

  testWidgets('existing progress is never stopped by the traveler', (
    tester,
  ) async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({'kl_haptics_enabled': false});
    await Storage.init();
    await show(tester, _Harness(ruinWallet(owned: 3)));
    expect(find.byType(TravelerPicker), findsNothing);
    expect(picture(tester), 's03');
    expect(Storage.travelerId, isNull);
  });

  testWidgets('missing audio does not keep the learner in the book', (
    tester,
  ) async {
    stubSoriSpeech(completeSpeak: false);
    await Storage.addHanokRuinSteps(['gate']);
    await show(tester, _Harness(ruinWallet()));
    await primary(tester);
    await tap(tester, 'hanok-ruin-letter-ㅏ');
    await tap(tester, 'hanok-ruin-letter-ㅇ');
    await primary(tester);
    // Leaving TalSunbi with the back gesture is as good as the button.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(HanokRuinBookScene), findsNothing);
    expect(title(tester), 'Erst wird aufgeräumt');
    expect(Storage.hanokRuinSteps, contains('book'));
  });

  testWidgets('existing progress starts at the site and cannot pay early', (
    tester,
  ) async {
    final harness = _Harness(ruinWallet(owned: 3));
    await show(tester, harness);
    expect(find.byType(HanokRuinGateScene), findsNothing);
    expect(picture(tester), 's03');
    expect(title(tester), 'Ein Stein für jede Stütze');
    await primary(tester);
    expect(harness.study, 1);
    expect(harness.purchases, 0);
  });

  testWidgets('shows the material before and only then the built result', (
    tester,
  ) async {
    final speech = stubSoriSpeech();
    final harness = _Harness(ruinWallet(owned: 2, eligible: 4));
    await show(tester, harness);
    expect(picture(tester), 'p03');
    expect(title(tester), 'Steine für die Stützen');
    expect(find.bySemanticsLabel('Für 40 Yeopjeon holen'), findsWidgets);

    await primary(tester);
    expect(find.byType(HanokPartVoiceStep), findsOneWidget);
    expect(speech.spoken, ['초석']);
    expect(harness.purchases, 0, reason: 'the word comes before the payment');
    expect(picture(tester), 'p03');
    await tap(tester, 'hanok-voice-listened');
    expect(find.byType(HanokPartVoiceStep), findsNothing);
    expect(harness.purchases, 1);
    expect(harness.refreshes, 1);
    expect(picture(tester), 's03');

    harness.ledger.value = YeopjeonWalletReadState(
      wallet: _afterPurchase(harness.ledger.value.wallet!),
    );
    await tester.pump();
    expect(picture(tester), 's03');
    await primary(tester);
    expect(harness.purchases, 1);
    expect(picture(tester), 'p04');
  });

  testWidgets('fast taps and rebuilds during the payment pay once', (
    tester,
  ) async {
    stubSoriSpeech();
    final pending = Completer<YeopjeonTransactionResult>();
    final harness = _Harness(ruinWallet(owned: 4, eligible: 5))
      ..build = () => pending.future;
    await show(tester, harness);
    await primary(tester);
    await tester.tap(key('hanok-voice-said'));
    await tester.tap(key('hanok-voice-listened'));
    await tester.pump();
    final wallet = harness.ledger.value.wallet!;
    harness.ledger.value = YeopjeonWalletReadState(
      wallet: wallet,
      loading: true,
    );
    await tester.pump();
    await tester.tap(key('hanok-voice-said'), warnIfMissed: false);
    await tester.pump();
    expect(harness.purchases, 1);
    expect(picture(tester), 'p05');
    pending.complete(
      YeopjeonTransactionResult(
        status: YeopjeonTransactionStatus.built,
        amount: -YeopjeonWallet.nextConstructionCost,
        wallet: _afterPurchase(wallet),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(picture(tester), 's05');
    expect(harness.purchases, 1);
  });

  testWidgets('leaving the word step pays nothing', (tester) async {
    stubSoriSpeech();
    final harness = _Harness(ruinWallet(owned: 4, eligible: 5));
    await show(tester, harness);
    await primary(tester);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.byType(HanokPartVoiceStep), findsNothing);
    expect(harness.purchases, 0);
    expect(picture(tester), 'p05');
  });

  testWidgets('a rejected transaction leaves the material and can be retried', (
    tester,
  ) async {
    stubSoriSpeech();
    final harness = _Harness(ruinWallet(owned: 1, eligible: 2))
      ..build = () async => const YeopjeonTransactionResult(
        status: YeopjeonTransactionStatus.failed,
        amount: 0,
      );
    await show(tester, harness);
    await primary(tester);
    await tap(tester, 'hanok-voice-said');
    expect(picture(tester), 'p02');
    expect(key('hanok-ruin-note'), findsOneWidget);
    expect(harness.refreshes, 1);

    harness.build = null;
    await primary(tester);
    await tap(tester, 'hanok-voice-said');
    expect(harness.purchases, 2);
    expect(picture(tester), 's02');
  });

  testWidgets('the wall is free, follows stage 16 and points to the store', (
    tester,
  ) async {
    final harness = _Harness(ruinWallet(owned: 16));
    await show(tester, harness);
    final seen = <String>[picture(tester)];
    for (var step = 0; step < 3; step++) {
      await primary(tester);
      seen.add(picture(tester));
    }
    expect(seen, ['s16', 'w1', 'w2', 'w3']);
    expect(find.textContaining('창고'), findsOneWidget);
    expect(harness.purchases, 0);
    expect(harness.refreshes, 0);
    await primary(tester);
    expect(harness.study, 1);
  });

  testWidgets('the estate names empty plots and opens only a finished room', (
    tester,
  ) async {
    final harness = _Harness(ruinWallet(owned: 5));
    await show(tester, harness);
    await tap(tester, 'hanok-ruin-estate-toggle');
    expect(find.byType(HanokRuinEstate), findsOneWidget);
    expect(find.byType(HanokRuinPicture), findsNothing);
    expect(title(tester), 'Sarangchae');
    expect(find.text('5 von 16 Bauphasen'), findsOneWidget);
    expect(key('hanok-ruin-primary'), findsNothing);
    for (final plot in HanokRuinPlot.values) {
      final pin = key('hanok-ruin-pin-${plot.name}');
      // The map scales, so the size can miss 44 by a rounding error.
      expect(
        tester.getSize(pin).shortestSide,
        greaterThanOrEqualTo(44 - precisionErrorTolerance),
      );
      await tester.tap(pin);
      await tester.pump();
      expect(find.text(plot.korean), findsOneWidget);
      if (plot != HanokRuinPlot.gate && plot != HanokRuinPlot.sarangchae) {
        expect(
          find.text(
            'Platz ${plot.index + 1} von 11. Hier liegen nur noch Steine.',
          ),
          findsOneWidget,
        );
      }
    }
    await tap(tester, 'hanok-ruin-link');
    expect(harness.stories, 1);
    await tap(tester, 'hanok-ruin-estate-toggle');
    expect(picture(tester), 's05');
    expect(key('hanok-ruin-link'), findsNothing);

    harness.ledger.value = YeopjeonWalletReadState(
      wallet: ruinWallet(owned: 16),
    );
    await tester.pump();
    await tap(tester, 'hanok-ruin-estate-toggle');
    await primary(tester);
    expect(harness.rooms, 1);
  });

  testWidgets('an unreadable ledger never pretends to be an empty yard', (
    tester,
  ) async {
    final harness = _Harness(ruinWallet());
    await show(tester, harness);
    harness.ledger.value = const YeopjeonWalletReadState(failed: true);
    await tester.pump();
    expect(key('hanok-ruin-unavailable'), findsOneWidget);
    expect(find.byType(HanokRuinGateScene), findsNothing);
  });

  for (final language in ['de', 'en']) {
    for (final (size, scale) in const [
      (Size(344, 440), 1.0),
      (Size(344, 440), 1.4),
      (Size(390, 640), 1.0),
      (Size(828, 230), 1.0),
      (Size(784, 1060), 1.0),
      (Size(1264, 620), 1.0),
    ]) {
      testWidgets('fits $size at text scale $scale in $language', (
        tester,
      ) async {
        stubSoriSpeech();
        for (final wallet in [
          ruinWallet(),
          ruinWallet(owned: 6, eligible: 7),
          ruinWallet(owned: 16),
        ]) {
          await tester.pumpWidget(const SizedBox.shrink());
          await show(
            tester,
            _Harness(wallet),
            size: size,
            language: language,
            textScale: scale,
          );
          final button = key('hanok-ruin-primary');
          expect(button.hitTestable(), findsOneWidget);
          expect(
            tester.getSize(button).shortestSide,
            greaterThanOrEqualTo(48),
          );
          expect(tester.takeException(), isNull);
          if (wallet.sarangchaeOwnedStage == 6) {
            await primary(tester);
            final listen = key('hanok-voice-listened');
            await tester.ensureVisible(listen);
            await tester.pump();
            expect(listen.hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        }
      });
    }
  }
}
