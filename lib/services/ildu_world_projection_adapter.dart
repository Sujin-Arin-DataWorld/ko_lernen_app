import '../models/hanok_estate.dart';
import '../models/hanok_growth.dart';
import '../models/ildu_world_manifest.dart';

/// Presentation-only state for the Ildu map.
///
/// This adapter never writes course state and never treats onboarding level
/// selection as ownership. The canonical path consumes verified productive
/// evidence from [HanokExperienceProjection].
class IlDuWorldProjection {
  final IlDuWorldEra era;
  final bool hasVerifiedEvidence;
  final Set<String> earnedGrantIds;

  /// Yard decorations are the reward for all eleven buildings, never for a
  /// level. Their `unlockEra` in the manifest does not open them.
  final bool yardsOpen;

  const IlDuWorldProjection({
    required this.era,
    required this.hasVerifiedEvidence,
    this.earnedGrantIds = const <String>{},
    this.yardsOpen = false,
  });

  bool isAvailable(IlDuWorldEra requiredEra) =>
      hasVerifiedEvidence && era.rank >= requiredEra.rank;
}

class IlDuWorldProjectionAdapter {
  const IlDuWorldProjectionAdapter();

  IlDuWorldProjection fromExperience(
    HanokExperienceProjection projection, {
    int seasonOwnedStage = 0,
  }) {
    return IlDuWorldProjection(
      era: switch (projection.currentEra) {
        HanokGrowthEra.build => IlDuWorldEra.a1,
        HanokGrowthEra.live => IlDuWorldEra.a2,
        HanokGrowthEra.connect => IlDuWorldEra.b1,
        HanokGrowthEra.share => IlDuWorldEra.b2,
        HanokGrowthEra.care => IlDuWorldEra.c1,
        HanokGrowthEra.transmit => IlDuWorldEra.c2,
      },
      hasVerifiedEvidence: projection.verifiedCanDoSegmentIds.isNotEmpty,
      earnedGrantIds: projection.earnedGrantIds,
      yardsOpen: HanokEstate.yardsOpen(seasonOwnedStage),
    );
  }
}
