import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max, min;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/hanok_building/hanok_part_voice_step.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_estate.dart';
import 'package:ko_lernen_app/features/hanok_ruin/hanok_ruin_gate.dart';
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

/// [owned] and [eligible] are season stages. Built Sarangchae stages predate the
/// ledger; estate stages always have their claim.
YeopjeonWallet ruinWallet({int owned = 0, int? eligible}) {
  const first = SarangchaeConstruction.stageCount;
  final unlocked = eligible ?? owned;
  final house = min(owned, first);
  return YeopjeonWallet(
    balance: YeopjeonWallet.nextConstructionCost * (unlocked - owned),
    sarangchaeEligibleStage: min(unlocked, first),
    b2EligibleStage: 0,
    sarangchaeOwnedStage: house,
    b2OwnedStage: 0,
    grandfatheredSarangchaeStage: house,
    grandfatheredB2Stage: 0,
    estateEligibleStage: max(0, unlocked - first),
    estateOwnedStage: owned - house,
    claims: {
      for (var stage = house + 1; stage <= min(unlocked, first); stage++)
        'milestone:s:$stage': YeopjeonWallet.nextConstructionCost,
      for (var stage = 1; stage <= unlocked - first; stage++)
        'milestone:e:$stage': YeopjeonWallet.nextConstructionCost,
    },
    completedSourceIds: const {},
    reviewedSourceIds: const {},
  );
}

YeopjeonWallet _afterPurchase(YeopjeonWallet wallet) {
  final house = wallet.sarangchaeOwnedStage < SarangchaeConstruction.stageCount;
  return wallet.copyWith(
    balance: wallet.balance - YeopjeonWallet.nextConstructionCost,
    sarangchaeOwnedStage: house ? wallet.sarangchaeOwnedStage + 1 : null,
    estateOwnedStage: house ? null : wallet.estateOwnedStage + 1,
  );
}

const _wall = ['wall_1', 'wall_2', 'wall_3'];
const _site = ['changgo_vines', 'changgo_stones', 'changgo_ground'];
const _storehouse = ['changgo_pouch', 'changgo_wall_1', 'changgo_wall_2'];
const _gateDone = ['jungmun_ask', 'jungmun_memory', 'jungmun_rest'];
const _gateSite = ['jungmun_tiles', 'jungmun_branches', 'jungmun_path'];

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
    expect(harness.study, 0);
    // The finished wall leads straight to the next plot.
    await primary(tester);
    expect(picture(tester), 'changgo_n0');
    expect(title(tester), 'Hier soll der Speicher hin');
  });

  testWidgets('the storehouse: clearing, signs, eight stages, box and wall', (
    tester,
  ) async {
    final speech = stubSoriSpeech();
    await Storage.addHanokRuinSteps(_wall);
    final harness = _Harness(ruinWallet(owned: 16, eligible: 24));
    await show(tester, harness);
    final seen = <String>[picture(tester)];
    for (var job = 0; job < 3; job++) {
      await primary(tester);
      seen.add(picture(tester));
    }
    expect(seen, ['changgo_n0', 'changgo_n1', 'changgo_n2', 'changgo_n3']);

    expect(title(tester), 'Die Schilder sind durcheinander');
    expect(key('hanok-ruin-primary'), findsNothing);
    await tap(tester, 'hanok-ruin-letter-무');
    expect(speech.spoken, ['나무'], reason: 'a wrong tap plays the word');
    expect(find.textContaining('Hör noch einmal hin'), findsOneWidget);
    for (final word in ['나무', '도구', '마루']) {
      for (final syllable in word.split('')) {
        await tap(tester, 'hanok-ruin-letter-$syllable');
      }
      expect(speech.spoken.last, word);
      expect(find.textContaining(word), findsWidgets);
      await tester.pump(const Duration(milliseconds: 1200));
    }
    expect(Storage.hanokRuinSteps, contains('changgo_signs'));

    for (var stage = 1; stage <= 8; stage++) {
      expect(picture(tester), 'changgo_k0$stage');
      await primary(tester);
      await tap(tester, 'hanok-voice-listened');
      harness.ledger.value = YeopjeonWalletReadState(
        wallet: _afterPurchase(harness.ledger.value.wallet!),
      );
      await tester.pump();
      expect(harness.purchases, stage);
      expect(picture(tester), 'changgo_c0$stage');
      await primary(tester);
      if (stage == 4) {
        expect(title(tester), 'Da stand eben eine Kiste');
        expect(find.byType(TravelerHand), findsOneWidget);
        await primary(tester);
        expect(find.byType(TravelerHand), findsNothing);
      }
    }
    expect(harness.ledger.value.wallet!.balance, 0);
    expect(title(tester), 'Ein leerer Beutel');
    expect(picture(tester), 'changgo_c08');
    for (final wall in ['changgo_e1', 'changgo_e2', 'changgo_e4']) {
      await primary(tester);
      expect(picture(tester), wall);
    }
    expect(title(tester), 'Eine Tür für die Kröte');
    await primary(tester);
    expect(picture(tester), 'jungmun_n0');
    expect(harness.study, 0);
    expect(harness.purchases, 8);
    expect(Storage.hanokRuinSteps.toSet(), {
      ..._wall,
      for (final step in HanokRuinStep.values)
        if (step.id.startsWith('changgo_')) step.id,
    });
    expect(tester.takeException(), isNull);
  });

  testWidgets('the middle gate: clearing, tags, gatekeeper, asking, memory', (
    tester,
  ) async {
    final speech = stubSoriSpeech();
    await Storage.addHanokRuinSteps(_storehouse);
    final harness = _Harness(ruinWallet(owned: 24, eligible: 36));
    await show(tester, harness);
    final seen = <String>[picture(tester)];
    for (var job = 0; job < 3; job++) {
      await primary(tester);
      seen.add(picture(tester));
    }
    expect(seen, ['jungmun_n0', 'jungmun_n1', 'jungmun_n2', 'jungmun_k01']);

    for (var stage = 1; stage <= 12; stage++) {
      final two = stage.toString().padLeft(2, '0');
      expect(picture(tester), 'jungmun_k$two');
      await primary(tester);
      await tap(tester, 'hanok-voice-listened');
      harness.ledger.value = YeopjeonWalletReadState(
        wallet: _afterPurchase(harness.ledger.value.wallet!),
      );
      await tester.pump();
      expect(harness.purchases, stage);
      expect(picture(tester), 'jungmun_c$two');
      await primary(tester);
      if (stage == 1) {
        expect(title(tester), 'Was ist was?');
        await tap(tester, 'hanok-ruin-letter-마당');
        expect(speech.spoken.last, '문', reason: 'a wrong tag plays the word');
        for (final tag in ['문', '방', '길', '마당']) {
          await tap(tester, 'hanok-ruin-letter-$tag');
          expect(speech.spoken.last, tag);
          await tester.pump(const Duration(milliseconds: 1200));
        }
        expect(Storage.hanokRuinSteps, contains('jungmun_name_tags'));
      }
      if (stage == 6) {
        expect(find.textContaining('누구예요?'), findsOneWidget);
        await primary(tester);
        expect(find.textContaining('다시 말해 주세요.'), findsOneWidget);
        expect(Storage.hanokRuinSteps, isNot(contains('jungmun_gatekeeper')));
        await primary(tester);
      }
    }
    expect(picture(tester), 'jungmun_g1');
    expect(find.textContaining('들어가도 될까요?'), findsOneWidget);
    await primary(tester);
    expect(picture(tester), 'jungmun_g2');
    expect(find.byType(TravelerHand), findsOneWidget);
    await primary(tester);
    expect(picture(tester), 'jungmun_c12');
    expect(title(tester), 'Die Sonne ist zurück');
    await primary(tester);
    expect(find.textContaining('아랫채'), findsOneWidget);
    await primary(tester);
    expect(picture(tester), 'arae_n0');
    expect(harness.study, 0);
    expect(harness.purchases, 12);
    expect(harness.ledger.value.wallet!.balance, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the lower house: well, schedule, memory and a quiet end', (
    tester,
  ) async {
    stubSoriSpeech();
    await Storage.addHanokRuinSteps(_gateDone);
    final harness = _Harness(ruinWallet(owned: 36, eligible: 48));
    await show(tester, harness);
    expect(title(tester), 'Ein Brunnen ist noch da');
    await primary(tester);
    expect(title(tester), 'Joy trifft Joy');
    expect(picture(tester), 'arae_n0');
    await primary(tester);

    for (var stage = 1; stage <= 12; stage++) {
      final two = stage.toString().padLeft(2, '0');
      expect(picture(tester), 'arae_k$two');
      await primary(tester);
      await tap(tester, 'hanok-voice-listened');
      harness.ledger.value = YeopjeonWalletReadState(
        wallet: _afterPurchase(harness.ledger.value.wallet!),
      );
      await tester.pump();
      expect(harness.purchases, stage);
      expect(picture(tester), 'arae_c$two');
      await primary(tester);
      if (stage == 1) {
        expect(find.textContaining('몇 시예요?'), findsOneWidget);
        await primary(tester);
        expect(find.textContaining('무슨 요일이에요?'), findsOneWidget);
        expect(Storage.hanokRuinSteps, isNot(contains('arae_schedule')));
        await primary(tester);
        expect(Storage.hanokRuinSteps, contains('arae_schedule'));
      }
      if (stage == 6) {
        expect(title(tester), 'Schwarze Tusche über den Namen');
        expect(find.byType(TravelerHand), findsOneWidget);
        await primary(tester);
      }
    }
    expect(find.textContaining('아직 몰라요.'), findsOneWidget);
    await primary(tester);
    expect(title(tester), 'Für heute ist es genug');
    await primary(tester);
    expect(find.textContaining('측간'), findsOneWidget);
    await primary(tester);
    expect(picture(tester), 'privy_n0');
    expect(harness.study, 0);
    expect(harness.purchases, 12);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the privy: an urgent bird, advice and a knock at the door', (
    tester,
  ) async {
    stubSoriSpeech();
    await Storage.addHanokRuinSteps(['arae_talk', 'arae_rest']);
    final harness = _Harness(ruinWallet(owned: 48, eligible: 57));
    await show(tester, harness);
    expect(title(tester), 'Joy muss mal');
    expect(find.textContaining('화장실이 어디예요?'), findsOneWidget);
    await primary(tester);
    expect(title(tester), 'Die Ecke im vorderen Hof');
    expect(picture(tester), 'privy_n0');
    await primary(tester);

    for (var stage = 1; stage <= 9; stage++) {
      expect(picture(tester), 'privy_k0$stage');
      await primary(tester);
      await tap(tester, 'hanok-voice-listened');
      harness.ledger.value = YeopjeonWalletReadState(
        wallet: _afterPurchase(harness.ledger.value.wallet!),
      );
      await tester.pump();
      expect(harness.purchases, stage);
      expect(picture(tester), 'privy_c0$stage');
      await primary(tester);
      if (stage == 1) {
        expect(find.textContaining('괜찮아요?'), findsOneWidget);
        await primary(tester);
      }
      if (stage == 5) {
        expect(find.textContaining('따뜻한 물을 마셔 보세요.'), findsOneWidget);
        await primary(tester);
        expect(find.textContaining('차가운 건 먹으면 안 돼요.'), findsOneWidget);
        expect(Storage.hanokRuinSteps, isNot(contains('privy_advice')));
        await primary(tester);
        expect(Storage.hanokRuinSteps, contains('privy_advice'));
      }
    }
    expect(find.textContaining('안에 누구 있어요?'), findsOneWidget);
    await primary(tester);
    expect(find.textContaining('사람 있어요!'), findsOneWidget);
    await primary(tester);
    expect(title(tester), '„Dein Rat war ganz brauchbar.“');
    await primary(tester);
    expect(find.textContaining('안채'), findsOneWidget);
    await primary(tester);
    expect(picture(tester), 'anchae_n0');
    expect(harness.study, 0);
    expect(harness.purchases, 9);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the main house: a laugh, a mistake put right and a name', (
    tester,
  ) async {
    stubSoriSpeech();
    await Storage.addHanokRuinSteps(['privy_knock', 'privy_rest']);
    final harness = _Harness(ruinWallet(owned: 57, eligible: 71));
    await show(tester, harness);
    void noName() {
      expect(find.textContaining('Yeoni'), findsNothing);
      expect(find.textContaining('연이'), findsNothing);
    }

    expect(title(tester), 'Keine Antwort');
    expect(find.textContaining('계세요?'), findsOneWidget);
    await primary(tester);
    expect(picture(tester), 'anchae_n0');
    expect(find.textContaining('안마당'), findsOneWidget);
    await primary(tester);

    for (var stage = 1; stage <= 14; stage++) {
      final number = '$stage'.padLeft(2, '0');
      expect(picture(tester), 'anchae_k$number');
      noName();
      await primary(tester);
      await tap(tester, 'hanok-voice-listened');
      harness.ledger.value = YeopjeonWalletReadState(
        wallet: _afterPurchase(harness.ledger.value.wallet!),
      );
      await tester.pump();
      expect(harness.purchases, stage);
      expect(picture(tester), 'anchae_c$number');
      noName();
      await primary(tester);
      if (stage == 1) {
        expect(find.textContaining('웃음소리가 들려요.'), findsOneWidget);
        await primary(tester);
        expect(find.textContaining('누군지 몰라요.'), findsOneWidget);
        expect(Storage.hanokRuinSteps, isNot(contains('anchae_laugh')));
        await primary(tester);
        expect(Storage.hanokRuinSteps, contains('anchae_laugh'));
      }
      if (stage == 7) {
        expect(picture(tester), 'anchae_g1');
        noName();
        await primary(tester);
        expect(find.textContaining('들은 적이 있어요?'), findsOneWidget);
        await primary(tester);
        expect(find.textContaining('제가 잘못 말했어요.'), findsOneWidget);
        noName();
        await primary(tester);
      }
    }
    expect(picture(tester), 'anchae_g1');
    expect(find.textContaining('너는 가족이 있어?'), findsOneWidget);
    await primary(tester);
    expect(find.textContaining('그럼 내가 네 가족 하면 되겠다.'), findsOneWidget);
    noName();
    await primary(tester);
    expect(title(tester), '„Yeoni. So hieß sie.“');
    await primary(tester);
    expect(find.textContaining('안채곳간채'), findsOneWidget);
    await primary(tester);
    expect(picture(tester), 'store_n0');
    expect(harness.study, 0);
    expect(harness.purchases, 14);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the store: a knot, seeds each spring and no sender', (
    tester,
  ) async {
    stubSoriSpeech();
    await Storage.addHanokRuinSteps(['anchae_family', 'anchae_name']);
    final harness = _Harness(ruinWallet(owned: 71, eligible: 82));
    await show(tester, harness);

    expect(title(tester), 'Hier fehlt noch etwas');
    expect(find.textContaining('맞은편'), findsOneWidget);
    await primary(tester);

    for (var stage = 1; stage <= 11; stage++) {
      final number = '$stage'.padLeft(2, '0');
      expect(picture(tester), 'store_k$number');
      await primary(tester);
      await tap(tester, 'hanok-voice-listened');
      harness.ledger.value = YeopjeonWalletReadState(
        wallet: _afterPurchase(harness.ledger.value.wallet!),
      );
      await tester.pump();
      expect(harness.purchases, stage);
      expect(picture(tester), 'store_c$number');
      await primary(tester);
      if (stage == 1) {
        expect(find.textContaining('같은 매듭이에요.'), findsOneWidget);
        await primary(tester);
        expect(find.textContaining('누가 보냈는지는 몰라요.'), findsOneWidget);
        expect(Storage.hanokRuinSteps, isNot(contains('store_knot')));
        await primary(tester);
        expect(Storage.hanokRuinSteps, contains('store_knot'));
      }
      if (stage == 6) {
        expect(find.textContaining('처음에는 소식이 왔어요.'), findsOneWidget);
        await primary(tester);
        expect(find.textContaining('그 뒤로는 꽃씨만 왔어요.'), findsOneWidget);
        await primary(tester);
      }
    }
    expect(find.textContaining('씨앗을 심고 나서 물을 줬어요.'), findsOneWidget);
    await primary(tester);
    expect(find.textContaining('봄이 오자마자 꽃이 폈어요.'), findsOneWidget);
    await primary(tester);
    expect(title(tester), '„Erst dachte ich, es wäre Yeoni“');
    await primary(tester);
    expect(find.textContaining('북측 측간'), findsOneWidget);
    expect(harness.study, 0);
    await primary(tester);
    expect(harness.study, 1);
    expect(harness.purchases, 11);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a cleared plot without a unit leads to the next lesson', (
    tester,
  ) async {
    await Storage.addHanokRuinSteps([..._wall, ..._site]);
    final harness = _Harness(ruinWallet(owned: 16));
    await show(tester, harness);
    expect(picture(tester), 'changgo_n3');
    expect(title(tester), 'Der Boden ist fest');
    await primary(tester);
    expect(harness.study, 1);
    expect(harness.purchases, 0);
  });

  testWidgets('the map tells an empty, a growing and a finished plot apart', (
    tester,
  ) async {
    await Storage.addHanokRuinSteps(_wall);
    final harness = _Harness(ruinWallet(owned: 16));
    await show(tester, harness);
    await tap(tester, 'hanok-ruin-estate-toggle');
    expect(title(tester), 'Changgo');
    expect(find.text('Hier geht es weiter.'), findsOneWidget);
    expect(find.text('0 von 8 Bauphasen'), findsOneWidget);
    expect(key('hanok-ruin-primary'), findsNothing);
    final checks = find.descendant(
      of: find.byType(HanokRuinEstate),
      matching: find.byIcon(Icons.check),
    );
    expect(checks, findsOneWidget);

    harness.ledger.value = YeopjeonWalletReadState(
      wallet: ruinWallet(owned: 20),
    );
    await tester.pump();
    expect(find.text('Hier baust du gerade.'), findsOneWidget);
    expect(find.text('4 von 8 Bauphasen'), findsOneWidget);

    harness.ledger.value = YeopjeonWalletReadState(
      wallet: ruinWallet(owned: 24),
    );
    await tester.pump();
    expect(find.text('Dieses Haus steht wieder.'), findsOneWidget);
    expect(checks, findsNWidgets(2));
    expect(key('hanok-ruin-primary'), findsNothing);

    await tester.tap(key('hanok-ruin-pin-sarangchae'));
    await tester.pump();
    await primary(tester);
    expect(harness.rooms, 1);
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
      (Size(344, 440), 2.0),
      (Size(360, 640), 1.0),
      (Size(360, 640), 2.0),
      (Size(390, 640), 1.0),
      (Size(828, 230), 1.0),
      (Size(784, 1060), 1.0),
      (Size(1264, 620), 1.0),
    ]) {
      testWidgets('fits $size at text scale $scale in $language', (
        tester,
      ) async {
        stubSoriSpeech();
        for (final (wallet, steps) in [
          (ruinWallet(), <String>[]),
          (ruinWallet(owned: 6, eligible: 7), <String>[]),
          (ruinWallet(owned: 16), <String>[]),
          (ruinWallet(owned: 16), _wall),
          (ruinWallet(owned: 16), [..._wall, _site.first, _site[1]]),
          (ruinWallet(owned: 22, eligible: 23), <String>[]),
          (ruinWallet(owned: 24), ['changgo_box_memory']),
          (ruinWallet(owned: 24), ['changgo_box_memory', 'changgo_pouch']),
          (ruinWallet(owned: 24), _storehouse),
          (ruinWallet(owned: 24), _gateSite),
          (ruinWallet(owned: 31, eligible: 32), <String>[]),
          (ruinWallet(owned: 30), ['jungmun_name_tags']),
          (ruinWallet(owned: 36), <String>[]),
          (ruinWallet(owned: 36), ['jungmun_ask']),
          (ruinWallet(owned: 36), ['jungmun_memory', 'jungmun_rest']),
          (ruinWallet(owned: 36), ['arae_well']),
          (ruinWallet(owned: 36), ['arae_grass']),
          (ruinWallet(owned: 37), <String>[]),
          (ruinWallet(owned: 43, eligible: 44), <String>[]),
          (ruinWallet(owned: 42), ['arae_schedule']),
          (ruinWallet(owned: 48), <String>[]),
          (ruinWallet(owned: 48), ['arae_talk']),
          (ruinWallet(owned: 48), ['arae_rest']),
          (ruinWallet(owned: 48), ['privy_hurry']),
          (ruinWallet(owned: 48), ['privy_grass']),
          (ruinWallet(owned: 49), <String>[]),
          (ruinWallet(owned: 54, eligible: 55), <String>[]),
          (ruinWallet(owned: 53), ['privy_boast']),
          (ruinWallet(owned: 57), ['privy_advice']),
          (ruinWallet(owned: 57), ['privy_knock']),
          (ruinWallet(owned: 57), ['privy_rest']),
          (ruinWallet(owned: 57), ['anchae_hello']),
          (ruinWallet(owned: 57), ['anchae_grass']),
          (ruinWallet(owned: 58), <String>[]),
          (ruinWallet(owned: 66, eligible: 67), ['anchae_laugh']),
          (ruinWallet(owned: 64), ['anchae_laugh']),
          (ruinWallet(owned: 64), ['anchae_sun']),
          (ruinWallet(owned: 71), ['anchae_ask']),
          (ruinWallet(owned: 71), ['anchae_family']),
          (ruinWallet(owned: 71), ['anchae_name']),
          (ruinWallet(owned: 71), ['store_grass']),
          (ruinWallet(owned: 72), <String>[]),
          (ruinWallet(owned: 79, eligible: 80), ['store_knot']),
          (ruinWallet(owned: 77), <String>[]),
          (ruinWallet(owned: 82), ['store_seeds']),
          (ruinWallet(owned: 82), ['store_bloom']),
          (ruinWallet(owned: 82), ['store_wonder']),
        ]) {
          await Storage.addHanokRuinSteps(steps);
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
          if (wallet.seasonOwnedStage
              case 6 || 22 || 31 || 43 || 54 || 66 || 79) {
            await primary(tester);
            final listen = key('hanok-voice-listened');
            await tester.ensureVisible(listen);
            await tester.pump();
            expect(listen.hitTestable(), findsOneWidget);
            expect(tester.takeException(), isNull);
          }
        }
      });

      testWidgets('signs fit $size at text scale $scale in $language', (
        tester,
      ) async {
        stubSoriSpeech();
        await Storage.addHanokRuinSteps([..._wall, ..._site]);
        await show(
          tester,
          _Harness(ruinWallet(owned: 16, eligible: 17)),
          size: size,
          language: language,
          textScale: scale,
        );
        for (final syllable in ['무', '나']) {
          final tile = key('hanok-ruin-letter-$syllable');
          expect(tile.hitTestable(), findsOneWidget);
          expect(tester.getSize(tile).shortestSide, greaterThanOrEqualTo(48));
        }
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await show(
          tester,
          _Harness(ruinWallet(owned: 25)),
          size: size,
          language: language,
          textScale: scale,
        );
        for (final tag in ['문', '방', '길', '마당']) {
          final tile = key('hanok-ruin-letter-$tag');
          expect(tile.hitTestable(), findsOneWidget);
          expect(tester.getSize(tile).shortestSide, greaterThanOrEqualTo(48));
        }
        expect(tester.takeException(), isNull);
      });
    }
  }
}
