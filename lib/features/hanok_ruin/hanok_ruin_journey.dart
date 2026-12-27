import 'package:flutter/foundation.dart';

import '../../models/hanok_estate.dart';
import '../../models/sarangchae_construction.dart';

/// Free steps around the paid construction. [id] is persisted and synced, so
/// existing values must never be renamed.
enum HanokRuinStep {
  gate('gate'),
  book('book'),
  stones('stones'),
  weeds('weeds'),
  yard('yard'),
  wallStones('wall_1'),
  wallCourse('wall_2'),
  wallDone('wall_3'),
  changgoVines('changgo_vines'),
  changgoStones('changgo_stones'),
  changgoGround('changgo_ground'),
  changgoSigns('changgo_signs'),
  changgoBox('changgo_box_memory'),
  changgoPouch('changgo_pouch'),
  changgoWallStones('changgo_wall_1'),
  changgoWallDone('changgo_wall_2');

  const HanokRuinStep(this.id);
  final String id;

  static const beginning = [gate, book, stones, weeds, yard];
}

/// How one building is played: which free work surrounds its paid stages and
/// which pictures show it. A further building is one more entry here.
enum HanokRuinSite {
  sarangchae(
    HanokEstateBuilding.sarangchae,
    clearing: [
      (HanokRuinStep.gate, 'g0'),
      (HanokRuinStep.book, 'm0'),
      (HanokRuinStep.stones, 'm0'),
      (HanokRuinStep.weeds, 'm1'),
      (HanokRuinStep.yard, 'm2'),
    ],
    cleared: 'm3',
    wall: [
      HanokRuinStep.wallStones,
      HanokRuinStep.wallCourse,
      HanokRuinStep.wallDone,
    ],
    wallPictures: [null, 'w1', 'w2', 'w3'],
  ),
  changgo(
    HanokEstateBuilding.changgo,
    clearing: [
      (HanokRuinStep.changgoVines, 'changgo_n0'),
      (HanokRuinStep.changgoStones, 'changgo_n1'),
      (HanokRuinStep.changgoGround, 'changgo_n2'),
    ],
    cleared: 'changgo_n3',
    before: {1: HanokRuinStep.changgoSigns},
    after: {4: HanokRuinStep.changgoBox, 8: HanokRuinStep.changgoPouch},
    wall: [HanokRuinStep.changgoWallStones, HanokRuinStep.changgoWallDone],
    wallPictures: ['changgo_e1', 'changgo_e2', 'changgo_e3'],
  );

  const HanokRuinSite(
    this.building, {
    required this.clearing,
    required this.cleared,
    this.before = const {},
    this.after = const {},
    required this.wall,
    required this.wallPictures,
  });

  final HanokEstateBuilding building;

  /// Free work on the plot, each with the picture it starts from.
  final List<(HanokRuinStep, String)> clearing;

  /// The plot after the last of them.
  final String cleared;

  /// Free moments right before or after a stage of this building.
  final Map<int, HanokRuinStep> before;
  final Map<int, HanokRuinStep> after;

  final List<HanokRuinStep> wall;

  /// One picture per number of finished wall steps. Null keeps the last result
  /// on screen, so the first step only leads to the wall.
  final List<String?> wallPictures;
}

enum HanokRuinPhase {
  gate,
  desk,
  sortStones,
  cutWeeds,
  sweepYard,

  /// Free work on a later plot; see [HanokRuinJourney.nextStep].
  clearing,

  /// The plot is ready and waits for its first stage.
  firstLesson,

  /// A free moment before a material or after a result.
  moment,
  material,
  result,
  wall,
}

/// Decides the one scene of the Hanok tab. The ledger supplies [owned],
/// [eligible] and [balance]; nothing here grants, prices or builds a stage.
///
/// [owned] and [eligible] are season stages: they run on from the Sarangchae
/// into the next buildings.
@immutable
class HanokRuinJourney {
  const HanokRuinJourney({
    required this.steps,
    required this.owned,
    required this.eligible,
    required this.balance,
    this.showResult = false,
  });

  final Set<String> steps;
  final int owned;
  final int eligible;
  final int balance;

  /// Keeps what was just finished on screen until the learner moves on.
  final bool showResult;

  static const stageCount = SarangchaeConstruction.stageCount;

  bool _done(HanokRuinStep step) => steps.contains(step.id);

  /// The building being worked on: the first unfinished one. The one before it
  /// stays while [showResult] asks for it.
  HanokRuinSite get site {
    var current = HanokRuinSite.sarangchae;
    for (final next in HanokRuinSite.values.skip(1)) {
      if (owned > next.building.offset) {
        // A ledger from another device can be ahead of the free steps.
        current = next;
        continue;
      }
      final finished =
          owned == next.building.offset && current.wall.every(_done);
      final begun = next.clearing.any((work) => _done(work.$1));
      if (!finished || (showResult && !begun)) {
        break;
      }
      current = next;
    }
    return current;
  }

  /// Whether finishing [site] leads on to another delivered building.
  bool get hasNextSite => site.index + 1 < HanokRuinSite.values.length;

  /// Built stages of [site].
  int get built => site.building.builtOf(owned);
  bool get complete => built >= site.building.stageCount;
  bool get stageAvailable => !complete && eligible > owned;

  int get wallCourses => site.wall.takeWhile(_done).length;

  /// The free moment that comes before the next material or lesson.
  HanokRuinStep? get _moment {
    final after = site.after[built];
    if (built > 0 && after != null && !_done(after)) {
      return after;
    }
    final before = site.before[built + 1];
    return stageAvailable && before != null && !_done(before) ? before : null;
  }

  /// Whether such a moment follows what is on screen now.
  bool get momentWaits => _moment != null;

  HanokRuinPhase get phase {
    if (built == 0) {
      for (final (index, (step, _)) in site.clearing.indexed) {
        if (!_done(step)) {
          return site == HanokRuinSite.sarangchae
              ? HanokRuinPhase.values[index]
              : HanokRuinPhase.clearing;
        }
      }
    } else if (showResult && wallCourses == 0) {
      return HanokRuinPhase.result;
    }
    if (complete && wallCourses > 0) {
      return HanokRuinPhase.wall;
    }
    if (_moment != null) {
      return HanokRuinPhase.moment;
    }
    if (complete) {
      return site.wallPictures.first == null
          ? HanokRuinPhase.result
          : HanokRuinPhase.wall;
    }
    if (stageAvailable) {
      return HanokRuinPhase.material;
    }
    // Learners who built before the ruin existed never return to its start.
    return built == 0 ? HanokRuinPhase.firstLesson : HanokRuinPhase.result;
  }

  /// The free step completed by the current button, if it is a free step.
  HanokRuinStep? get nextStep {
    final now = phase;
    if (now.index <= HanokRuinPhase.clearing.index) {
      return site.clearing
          .map((work) => work.$1)
          .firstWhere((step) => !_done(step));
    }
    if (now == HanokRuinPhase.moment) {
      return _moment;
    }
    if (now == HanokRuinPhase.wall ||
        (now == HanokRuinPhase.result &&
            complete &&
            site.wallPictures.first == null)) {
      return wallCourses < site.wall.length ? site.wall[wallCourses] : null;
    }
    return null;
  }

  /// Season stage whose material or result is on screen.
  int get stage => phase == HanokRuinPhase.material ? owned + 1 : owned;

  /// Its number inside [site].
  int get siteStage => stage - site.building.offset;

  /// The state of the plot without any material on it.
  String get _standing =>
      built == 0 ? site.cleared : HanokRuinArt.result(owned);

  String get picture => switch (phase) {
    HanokRuinPhase.material => HanokRuinArt.material(stage),
    HanokRuinPhase.wall => site.wallPictures[wallCourses]!,
    HanokRuinPhase.firstLesson ||
    HanokRuinPhase.moment ||
    HanokRuinPhase.result => _standing,
    _ => site.clearing.firstWhere((work) => work.$1 == nextStep).$2,
  };

  /// The single picture worth decoding ahead of the next tap.
  String? get nextPicture {
    final now = phase;
    if (now == HanokRuinPhase.desk) {
      return 'book';
    }
    if (now == HanokRuinPhase.material) {
      return HanokRuinArt.result(stage);
    }
    final step = nextStep;
    if (step != null) {
      final after = HanokRuinJourney(
        steps: {...steps, step.id},
        owned: owned,
        eligible: eligible,
        balance: balance,
        showResult: showResult,
      ).picture;
      if (after != picture) {
        return after;
      }
    }
    if (now == HanokRuinPhase.wall) {
      return hasNextSite
          ? HanokRuinSite.values[site.index + 1].clearing.first.$2
          : null;
    }
    return complete
        ? site.wallPictures.nonNulls.first
        : HanokRuinArt.material(owned + 1);
  }
}

/// Names of the approved scenes in docs/hanok_canon/ruin.
abstract final class HanokRuinArt {
  static String path(String name) =>
      'assets/illustrations/hanok_ruin/$name.webp';

  /// [stage] is a season stage; 0 is the cleared yard of the Sarangchae.
  static String material(int stage) {
    final (building, own) = HanokEstate.at(stage);
    return building == HanokEstateBuilding.sarangchae
        ? 'p${_two(own)}'
        : '${building.name}_k${_two(own)}';
  }

  static String result(int stage) {
    if (stage == 0) {
      return 's00';
    }
    final (building, own) = HanokEstate.at(stage);
    return building == HanokEstateBuilding.sarangchae
        ? 's${_two(own)}'
        : '${building.name}_c${_two(own)}';
  }

  static String _two(int number) => number.toString().padLeft(2, '0');

  static const gateFrames = ['g1', 'g2', 'g3', 'g4', 'g5'];

  static final List<String> names = List.unmodifiable(<String>{
    for (final site in HanokRuinSite.values) ...[
      for (final (_, picture) in site.clearing) picture,
      site.cleared,
      ...site.wallPictures.nonNulls,
      for (var i = 1; i <= site.building.stageCount; i++) ...[
        result(site.building.offset + i),
        material(site.building.offset + i),
      ],
    ],
    result(0),
    ...gateFrames,
    'map',
    'map2',
    'book',
    'gold',
    'lip',
    'panel',
  });

  static final Map<String, String> _fallbacks = {
    for (final site in HanokRuinSite.values) ...{
      for (var i = 1; i < site.clearing.length; i++)
        if (site.clearing[i].$2 != site.clearing[i - 1].$2)
          site.clearing[i].$2: site.clearing[i - 1].$2,
      site.cleared: site.clearing.last.$2,
      for (var i = 1; i <= site.building.stageCount; i++) ...{
        material(site.building.offset + i): i == 1
            ? site.cleared
            : result(site.building.offset + i - 1),
        result(site.building.offset + i): i == 1
            ? site.cleared
            : result(site.building.offset + i - 1),
      },
      for (final (index, picture) in site.wallPictures.indexed)
        if (picture != null)
          picture: index == 0 || site.wallPictures[index - 1] == null
              ? result(site.building.offset + site.building.stageCount)
              : site.wallPictures[index - 1]!,
    },
  };

  /// A scene that is missing shows the state before it, so a gap can never
  /// reveal a later stage.
  static String? fallback(String name) => _fallbacks[name];
}

/// Places on the plot map, in percent of map2.webp.
enum HanokRuinPlot {
  sarangchae('사랑채', 56.8, 53.2, HanokEstateBuilding.sarangchae),
  changgo('창고', 34.5, 56.6, HanokEstateBuilding.changgo),
  jungmunganchae(
    '중문간채',
    43.9,
    49.0,
    HanokEstateBuilding.jungmunganchae,
  ),
  araechae('아랫채', 37.7, 38.4, HanokEstateBuilding.araechae),
  southPrivy('남측 측간', 24.1, 68.4, HanokEstateBuilding.southPrivy),
  anchae('안채', 51.8, 41.5, HanokEstateBuilding.anchae),
  anchaeStore('안채 곳간채', 31.2, 46.2, HanokEstateBuilding.anchaeStore),
  northPrivy('북측 측간', 20.7, 42.4, HanokEstateBuilding.northPrivy),
  gotganchae('곳간채', 73.1, 43.2, HanokEstateBuilding.gotganchae),
  ansarangchae('안사랑채', 86.4, 55.4, HanokEstateBuilding.ansarangchae),
  sadang('사당', 64.4, 36.7, HanokEstateBuilding.sadang),
  gate('솟을대문', 47.2, 68.5, null);

  const HanokRuinPlot(this.korean, this.x, this.y, this.building);
  final String korean;
  final double x;
  final double y;

  /// Null for the gate, which stands from the start.
  final HanokEstateBuilding? building;

  static const plotCount = 11;

  static HanokRuinPlot of(HanokRuinSite site) =>
      values.firstWhere((plot) => plot.building == site.building);

  /// Built stages for [owned] season stages; the gate counts none.
  int built(int owned) => building?.builtOf(owned) ?? 0;
  bool isComplete(int owned) =>
      building == null || built(owned) == building!.stageCount;
}
