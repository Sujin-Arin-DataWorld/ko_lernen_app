import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/models/personal_room.dart';
import 'package:ko_lernen_app/models/room_layout.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/services/course_study_progress.dart';
import 'package:ko_lernen_app/services/decoration_reward_service.dart';
import 'package:ko_lernen_app/services/local_data_lifetime.dart';
import 'package:ko_lernen_app/services/room_layout_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/workbook_chest_coins.dart';
import 'package:ko_lernen_app/services/yeopjeon_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/hanok_competence_fixture.dart';

CourseStudyOutcome _pass(CourseStudyItem item) => item.kind == 'selfCheck'
    ? CourseStudyOutcome.selfChecked
    : CourseStudyOutcome.correct;

Map<String, dynamic> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Map<String, Object> _previousCompletion(Iterable<CourseStudyItem> items) => {
  'introduced': true,
  'finished': true,
  'reviewError': false,
  'answers': {
    for (final item in items) item.id: [_pass(item).name, _pass(item).name],
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final date = DateTime(2026, 12, 3, 10);
  late CourseStudyCatalog catalog;

  setUpAll(() {
    catalog = CourseStudyCatalog.fromJson(
      _read(CourseStudyCatalog.assetPath),
      _read(CourseStudyCatalog.storyPath)['introduction']
          as Map<String, dynamic>,
    );
  });

  for (final unitId in ['L00.U03', 'L03.U01', 'L12.U09']) {
    test(
      '$unitId preserves earlier progress and pays each reward once',
      () async {
        final stageId = unitId.split('.').first;
        final stage = catalog.level(stageId)!;
        final historicalWallet =
            YeopjeonWallet.grandfather(sarangchaeStage: 0, b2Stage: 0).copyWith(
              balance: 20,
              claims: {'daily:2026-12-02:first': 20},
              completedSourceIds: {'unit:legacy-unit'},
            );
        final previousUnits = {
          for (final level in catalog.levels)
            if (level.id.compareTo(stageId) <= 0)
              for (final unit in level.units)
                if (unit.id != unitId) unit.id: _previousCompletion(unit.items),
        };
        final previousGates = {
          for (final level in catalog.levels)
            if (level.id.compareTo(stageId) < 0)
              level.id: _previousCompletion(level.gate.items),
        };
        Storage.resetForTesting();
        SharedPreferences.setMockInitialValues({
          'kl_course_study_progress_v1_local': jsonEncode({
            'version': 1,
            'storyCompleted': true,
            'units': previousUnits,
            'gates': previousGates,
          }),
          Storage.yeopjeonWalletPreferenceKey: historicalWallet.encode(),
          'kl_xp': 70,
        });
        await Storage.init();
        final initialXp = Storage.xp;
        expect(initialXp, 70);
        final store = CourseStudyProgressStore(clock: () => date);
        final saved = await store.load(catalog);
        expect(saved.currentUnitId, unitId);
        expect(previousUnits.keys.every(saved.studied), isTrue);
        expect(previousGates.keys.every(saved.gateReviewed), isTrue);

        final unit = catalog.unit(unitId)!;
        await store.introduce(catalog, unitId, free: true);
        await store.recordCheck(
          catalog,
          unitId,
          unit.items.first.id,
          _pass(unit.items.first),
          free: true,
        );
        expect(await store.confirmedRewardSources(), isEmpty);
        await store.introduce(catalog, unitId);
        for (final item in unit.items) {
          await store.recordCheck(catalog, unitId, item.id, _pass(item));
        }
        expect((await store.load(catalog)).currentGateId, stageId);
        await (await SharedPreferences.getInstance()).reload();
        final reopened = CourseStudyProgressStore(clock: () => date);
        Future<YeopjeonTransactionResult> settle() =>
            YeopjeonService.recoverConfirmedLearningRewards(
              competenceLoader: () async => hanokCompetenceFixture(),
              evidenceScanner: reopened.confirmedRewardSources,
            );
        final payment = await settle();
        expect(payment.amount, 20);
        expect(payment.wallet!.balance, 40);
        expect(payment.wallet!.completedSourceIds, {
          'unit:legacy-unit',
          'unit:$unitId',
        });
        expect((await settle()).amount, 0);
        const currentReceipt = 'daily:2026-12-03:first';
        expect(await WorkbookChestCoins.pending(), {currentReceipt: 20});

        for (final item in stage.gate.items) {
          await store.recordGateItem(catalog, stageId, item.id, _pass(item));
        }
        expect(Storage.pendingBoxes, isEmpty);
        await store.finishGate(catalog, stageId, free: true);
        expect(Storage.pendingBoxes, isEmpty);
        await store.finishGate(catalog, stageId);
        final source = 'workbook:$stageId';
        expect(Storage.pendingBoxes, [source]);
        await reopened.recoverCheckpointRewards();
        expect(Storage.pendingBoxes, [source]);

        await Future.wait([
          WorkbookChestCoins.acknowledge([currentReceipt]),
          WorkbookChestCoins.acknowledge([currentReceipt]),
        ]);
        expect(await WorkbookChestCoins.pending(), isEmpty);
        final offer = await DecorationRewardService.loadNextOffer();
        expect(offer.sourceQuestId, source);
        final slug = offer.candidates.first;
        final claims = await Future.wait(
          List.generate(
            2,
            (_) => DecorationRewardService.claimNextBox(
              slug,
              expectedSourceQuestId: source,
            ),
          ),
        );
        expect(
          claims.where(
            (result) => result == DecorationRewardClaimResult.claimed,
          ),
          hasLength(1),
        );
        expect(Storage.ownedDecor, [slug]);
        expect(Storage.pendingBoxes, isEmpty);

        const room = PersonalRoomSurface.sarangbang;
        final placed = await RoomLayoutService.addItem(
          room,
          RoomAssetKind.decoration,
          slug,
        );
        expect(placed.layouts[room]!.map((item) => item.assetId), [slug]);
        await RoomLayoutService.addItem(room, RoomAssetKind.decoration, slug);
        final nextSession = CourseStudyProgressStore(
          clock: () => date.add(const Duration(days: 1)),
        );
        await nextSession.recoverCheckpointRewards();
        expect(await WorkbookChestCoins.pending(), isEmpty);
        expect(Storage.pendingBoxes, isEmpty);
        expect(
          RoomLayoutService.load().layouts[room]!.map((item) => item.assetId),
          [slug],
        );
        expect(
          YeopjeonWallet.decode((await YeopjeonService.captureBackupJson())!)
              .balance,
          40,
        );
        expect(Storage.xp, initialXp);
        LocalDataLifetime.invalidate();
        await expectLater(
          nextSession.recoverCheckpointRewards(),
          throwsStateError,
        );
        expect(Storage.pendingBoxes, isEmpty);
      },
    );
  }
}
