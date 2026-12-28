import '../../l10n/generated/app_localizations.dart';

/// The two halves of the picker, in the order of the approved mock-up.
enum TravelerGroup { women, men }

/// Everyone who can travel with the learner. There is no default: a missing
/// choice stays missing. [id] is persisted and synced and never changes.
///
/// [hand] is the closest delivered sleeve. The open differences are listed in
/// docs/assets/TRAVELERS_20261227.json.
enum Traveler {
  magnolia('magnolia', TravelerGroup.women, 'sand-bloom'),
  willow('willow', TravelerGroup.women, 'sand-green'),
  river('river', TravelerGroup.women, 'slate-cuff'),
  azalea('azalea', TravelerGroup.women, 'coral'),
  persimmon('persimmon', TravelerGroup.women, 'ochre-bloom'),
  plumBlossom('plum-blossom', TravelerGroup.women, 'lilac'),
  pine('pine', TravelerGroup.men, 'pine'),
  midnight('midnight', TravelerGroup.men, 'indigo'),
  maple('maple', TravelerGroup.men, 'rust'),
  harvest('harvest', TravelerGroup.men, 'indigo-cuff'),
  reed('reed', TravelerGroup.men, 'sand'),
  moonrise('moonrise', TravelerGroup.men, 'plum');

  const Traveler(this.id, this.group, this.hand);

  final String id;
  final TravelerGroup group;
  final String hand;

  static String _path(String name) =>
      'assets/illustrations/travelers/$name.webp';

  String get figurePath => _path('figure-$id');
  String get portraitPath => _path('portrait-$id');
  String get handPath => _path('hand-$hand');

  /// Null for no choice and for an id from a newer app version.
  static Traveler? byId(String? id) {
    for (final traveler in values) {
      if (traveler.id == id) {
        return traveler;
      }
    }
    return null;
  }

  /// Describes the clothing only.
  String description(AppL10n t) => switch (this) {
    magnolia => t.travelerMagnolia,
    willow => t.travelerWillow,
    river => t.travelerRiver,
    azalea => t.travelerAzalea,
    persimmon => t.travelerPersimmon,
    plumBlossom => t.travelerPlumBlossom,
    pine => t.travelerPine,
    midnight => t.travelerMidnight,
    maple => t.travelerMaple,
    harvest => t.travelerHarvest,
    reed => t.travelerReed,
    moonrise => t.travelerMoonrise,
  };
}
