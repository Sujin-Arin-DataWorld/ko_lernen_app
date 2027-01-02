import '../../config/hanok_release.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/hanok_competence.dart';
import '../../models/hanok_estate.dart';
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
const _estateClaimPrefix = 'milestone:e:';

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
  final last = competence.buildsEstate
      ? HanokEstate.readySeasonStage
      : SarangchaeConstruction.stageCount;
  if (next > last || (wallet != null && next <= wallet.seasonEligibleStage)) {
    return null;
  }
  return next;
}

/// The highest season stage newly unlocked in [receipt], or null.
///
/// The confirmed 40-yeopjeon claim is the evidence, so replays, grandfathered
/// progress and the B2 line never start a building moment.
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
    if (item.kind != SoriRewardKind.yeopjeon || identity == null) {
      continue;
    }
    final stage = _seasonStageOf(identity);
    if (stage != null && (newest == null || stage > newest)) {
      newest = stage;
    }
  }
  return newest;
}

int? _seasonStageOf(String claim) {
  int? within(String prefix, int last) {
    if (!claim.startsWith(prefix)) {
      return null;
    }
    final stage = int.tryParse(claim.substring(prefix.length));
    return stage != null && stage >= 1 && stage <= last ? stage : null;
  }

  final estate = within(_estateClaimPrefix, HanokEstate.readyStage);
  return estate != null
      ? SarangchaeConstruction.stageCount + estate
      : within(_sarangchaeClaimPrefix, SarangchaeConstruction.stageCount);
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
    owned: wallet.seasonOwnedStage,
    eligible: wallet.seasonEligibleStage,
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
  17 => t.hanokBuildLine17,
  18 => t.hanokBuildLine18,
  19 => t.hanokBuildLine19,
  20 => t.hanokBuildLine20,
  21 => t.hanokBuildLine21,
  22 => t.hanokBuildLine22,
  23 => t.hanokBuildLine23,
  24 => t.hanokBuildLine24,
  25 => t.hanokBuildLine25,
  26 => t.hanokBuildLine26,
  27 => t.hanokBuildLine27,
  28 => t.hanokBuildLine28,
  29 => t.hanokBuildLine29,
  30 => t.hanokBuildLine30,
  31 => t.hanokBuildLine31,
  32 => t.hanokBuildLine32,
  33 => t.hanokBuildLine33,
  34 => t.hanokBuildLine34,
  35 => t.hanokBuildLine35,
  36 => t.hanokBuildLine36,
  37 => t.hanokBuildLine37,
  38 => t.hanokBuildLine38,
  39 => t.hanokBuildLine39,
  40 => t.hanokBuildLine40,
  41 => t.hanokBuildLine41,
  42 => t.hanokBuildLine42,
  43 => t.hanokBuildLine43,
  44 => t.hanokBuildLine44,
  45 => t.hanokBuildLine45,
  46 => t.hanokBuildLine46,
  47 => t.hanokBuildLine47,
  48 => t.hanokBuildLine48,
  49 => t.hanokBuildLine49,
  50 => t.hanokBuildLine50,
  51 => t.hanokBuildLine51,
  52 => t.hanokBuildLine52,
  53 => t.hanokBuildLine53,
  54 => t.hanokBuildLine54,
  55 => t.hanokBuildLine55,
  56 => t.hanokBuildLine56,
  57 => t.hanokBuildLine57,
  58 => t.hanokBuildLine58,
  59 => t.hanokBuildLine59,
  60 => t.hanokBuildLine60,
  61 => t.hanokBuildLine61,
  62 => t.hanokBuildLine62,
  63 => t.hanokBuildLine63,
  64 => t.hanokBuildLine64,
  65 => t.hanokBuildLine65,
  66 => t.hanokBuildLine66,
  67 => t.hanokBuildLine67,
  68 => t.hanokBuildLine68,
  69 => t.hanokBuildLine69,
  70 => t.hanokBuildLine70,
  71 => t.hanokBuildLine71,
  72 => t.hanokBuildLine72,
  73 => t.hanokBuildLine73,
  74 => t.hanokBuildLine74,
  75 => t.hanokBuildLine75,
  76 => t.hanokBuildLine76,
  77 => t.hanokBuildLine77,
  78 => t.hanokBuildLine78,
  79 => t.hanokBuildLine79,
  80 => t.hanokBuildLine80,
  81 => t.hanokBuildLine81,
  82 => t.hanokBuildLine82,
  _ => null,
};

/// Asset path of a picture that belongs to a season stage.
typedef HanokStagePicturePath = String Function(int stage);

/// What stands before [stage] is built: the previous stage, or the cleared plot
/// when a building begins.
String hanokStageGroundPath(int stage) =>
    HanokRuinArt.path(HanokRuinArt.fallback(HanokRuinArt.material(stage))!);

/// The material for [stage], lying beside the house as it stands before it.
String hanokMaterialPicturePath(int stage) =>
    HanokRuinArt.path(HanokRuinArt.material(stage));
