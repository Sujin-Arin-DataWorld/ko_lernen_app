import 'sarangchae_construction.dart';

/// Buildings in season order. This table is the only place that knows how a
/// running stage number maps to a building.
///
/// To open the next building, add its pictures, texts and `HanokRuinSite`, then
/// raise [HanokEstate.readyBuilding].
enum HanokEstateBuilding {
  sarangchae(SarangchaeConstruction.stageCount),
  changgo(8, {
    'wall_1',
    'wall_2',
    'wall_3',
    'changgo_vines',
    'changgo_stones',
    'changgo_ground',
  }),
  jungmunganchae(12, {
    'changgo_wall_1',
    'changgo_wall_2',
    'jungmun_tiles',
    'jungmun_branches',
    'jungmun_path',
  }),
  araechae(12, {'arae_well', 'arae_grass'}),
  southPrivy(9, {'privy_hurry', 'privy_grass'}),
  anchae(14, {'anchae_hello', 'anchae_grass'}),
  anchaeStore(11, {'store_grass'}),
  northPrivy(9),
  gotganchae(11),
  ansarangchae(14),
  sadang(12);

  const HanokEstateBuilding(this.stageCount, [this.requiredSteps = const {}]);

  final int stageCount;

  /// Free steps that must be done before the first stage can be bought.
  final Set<String> requiredSteps;

  /// Season stages before this building.
  int get offset {
    var total = 0;
    for (final building in values.take(index)) {
      total += building.stageCount;
    }
    return total;
  }

  /// Built stages of this building for [seasonStage] built stages in total.
  int builtOf(int seasonStage) =>
      (seasonStage - offset).clamp(0, stageCount).toInt();
}

/// Two numberings: a season stage counts from the Sarangchae (1..128), an
/// estate stage counts what follows it (1..112) and is what the ledger stores.
abstract final class HanokEstate {
  /// Every estate stage of the season. The ledger accepts all of them, so an
  /// app that opens more buildings never writes an unreadable wallet.
  static const stageCount = 112;

  /// Season stages of all eleven buildings together.
  static const seasonStageCount = SarangchaeConstruction.stageCount + stageCount;

  /// Last building whose pictures and texts are delivered. Learning credits
  /// stop here.
  static const readyBuilding = HanokEstateBuilding.anchaeStore;

  static final int readySeasonStage =
      readyBuilding.offset + readyBuilding.stageCount;
  static final int readyStage =
      readySeasonStage - SarangchaeConstruction.stageCount;

  /// Rooms of the Sarangchae are furnished once the house itself stands.
  static bool roomsOpen(int seasonStage) =>
      seasonStage >= SarangchaeConstruction.stageCount;

  /// Trees, jars and everything else in the yards wait for the last building.
  /// The construction pictures therefore never show them.
  static bool yardsOpen(int seasonStage) => seasonStage >= seasonStageCount;

  /// The building and its own stage number for a season stage.
  static (HanokEstateBuilding, int) at(int seasonStage) {
    for (final building in HanokEstateBuilding.values) {
      final stage = seasonStage - building.offset;
      if (stage >= 1 && stage <= building.stageCount) {
        return (building, stage);
      }
    }
    throw RangeError.range(seasonStage, 1, 128, 'seasonStage');
  }
}
