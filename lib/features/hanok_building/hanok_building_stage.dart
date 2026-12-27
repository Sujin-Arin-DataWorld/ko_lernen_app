import '../../config/hanok_release.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/hanok_competence.dart';
import '../../models/sarangchae_construction.dart';
import '../../models/sori_stage_progression.dart';
import '../../models/yeopjeon_wallet.dart';
import '../../services/mission_recommender.dart';
import '../hanok_ruin/hanok_ruin_journey.dart';

/// Read-only rules for announcing Hanok construction. Nothing here grants
/// yeopjeon, spends them or advances a stage; `YeopjeonService` stays the only
/// owner of that.

/// Course levels whose completed units count as construction evidence
/// (see [HanokCompetenceProjection.fromSnapshot]).
const _constructionLevels = {'a1', 'a2', 'b1', 'b2'};

const _sarangchaeClaimPrefix = 'milestone:s:';

/// The stage that finishing [pick] unlocks, or null when it unlocks none.
///
/// Curriculum units and workbook units count alike. A workbook checkpoint pays
/// a gift, not a stage, and a unit the account already completed elsewhere
/// raises nothing again, so neither gets a line.
int? hanokStageFromLesson({
  required MissionPick? pick,
  required HanokCompetenceProjection competence,
  required YeopjeonWallet? wallet,
  bool walletUnavailable = false,
  bool enabled = showUnfinishedHanok,
}) {
  if (!enabled || walletUnavailable || competence.totalUnitCount == 0) {
    return null;
  }
  final counts = switch (pick) {
    CoursePick(:final unit) => _constructionLevels.contains(unit.level),
    WorkbookPick(:final id, :final checkpoint) =>
      !checkpoint && !competence.workbookUnitIds.contains(id),
    _ => false,
  };
  if (!counts) {
    return null;
  }
  final next = competence.constructionUnitCount + 1;
  if (next > SarangchaeConstruction.stageCount ||
      (wallet != null && next <= wallet.sarangchaeEligibleStage)) {
    return null;
  }
  return next;
}

/// The highest Sarangchae stage newly unlocked in [receipt], or null.
///
/// The confirmed 40-yeopjeon claim is the evidence, so replays, grandfathered
/// progress and the other building never start a building moment.
int? hanokStageUnlockedBy(
  RewardReceipt? receipt, {
  bool enabled = showUnfinishedHanok,
}) {
  if (!enabled || receipt == null) {
    return null;
  }
  int? newest;
  for (final item in receipt.items) {
    final identity = item.identity;
    if (item.kind != SoriRewardKind.yeopjeon ||
        identity == null ||
        !identity.startsWith(_sarangchaeClaimPrefix)) {
      continue;
    }
    final stage = int.tryParse(
      identity.substring(_sarangchaeClaimPrefix.length),
    );
    if (stage != null &&
        stage >= 1 &&
        stage <= SarangchaeConstruction.stageCount &&
        (newest == null || stage > newest)) {
      newest = stage;
    }
  }
  return newest;
}

/// The material the building moment may show after a unit unlocked [unlocked].
///
/// It is always the next unpaid stage, and only once gate, book and yard are
/// done. Anything else would show a house or a yard the learner has not seen.
int? hanokMomentStage({
  required int? unlocked,
  required YeopjeonWallet? wallet,
  required Iterable<String> steps,
}) {
  if (unlocked == null || wallet == null) {
    return null;
  }
  final journey = HanokRuinJourney(
    steps: steps.toSet(),
    owned: wallet.sarangchaeOwnedStage,
    eligible: wallet.sarangchaeEligibleStage,
    balance: wallet.balance,
  );
  return journey.phase == HanokRuinPhase.material && journey.stage <= unlocked
      ? journey.stage
      : null;
}

/// One authored sentence per stage. German articles and separable verbs make
/// assembling these from the catalog glosses unsafe.
String? hanokBuildingLineText(AppL10n t, int? stage) => switch (stage) {
  1 => t.hanokBuildLine01,
  2 => t.hanokBuildLine02,
  3 => t.hanokBuildLine03,
  4 => t.hanokBuildLine04,
  5 => t.hanokBuildLine05,
  6 => t.hanokBuildLine06,
  7 => t.hanokBuildLine07,
  8 => t.hanokBuildLine08,
  9 => t.hanokBuildLine09,
  10 => t.hanokBuildLine10,
  11 => t.hanokBuildLine11,
  12 => t.hanokBuildLine12,
  13 => t.hanokBuildLine13,
  14 => t.hanokBuildLine14,
  15 => t.hanokBuildLine15,
  16 => t.hanokBuildLine16,
  _ => null,
};

/// Asset path of the picture that shows the house after [stage] (0 = before
/// any work, 16 = finished).
typedef HanokStagePicturePath = String Function(int stage);

/// The approved ruin scenes s00..s16, shared with the Hanok tab.
String hanokStagePicturePath(int stage) =>
    HanokRuinArt.path(HanokRuinArt.result(stage));

/// The material for [stage], lying beside the house as it stands before it.
String hanokMaterialPicturePath(int stage) =>
    HanokRuinArt.path(HanokRuinArt.material(stage));
