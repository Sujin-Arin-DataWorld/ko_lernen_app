import 'package:flutter/foundation.dart';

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
  wallDone('wall_3');

  const HanokRuinStep(this.id);
  final String id;

  static const beginning = [gate, book, stones, weeds, yard];
  static const wall = [wallStones, wallCourse, wallDone];
}

enum HanokRuinPhase {
  gate,
  desk,
  sortStones,
  cutWeeds,
  sweepYard,
  firstLesson,
  material,
  result,
  wall,
}

/// Decides the one scene of the Hanok tab. The ledger supplies [owned],
/// [eligible] and [balance]; nothing here grants, prices or builds a stage.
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

  /// Keeps a newly built stage on screen until the learner moves on.
  final bool showResult;

  static const stageCount = SarangchaeConstruction.stageCount;

  bool get complete => owned >= stageCount;
  bool get stageAvailable => !complete && eligible > owned;

  int get wallCourses =>
      HanokRuinStep.wall.takeWhile((step) => steps.contains(step.id)).length;

  HanokRuinPhase get phase {
    if (complete) {
      return wallCourses == 0 ? HanokRuinPhase.result : HanokRuinPhase.wall;
    }
    if (owned > 0) {
      // Learners who built before the ruin existed never return to its start.
      return stageAvailable && !showResult
          ? HanokRuinPhase.material
          : HanokRuinPhase.result;
    }
    for (final step in HanokRuinStep.beginning) {
      if (!steps.contains(step.id)) {
        return HanokRuinPhase.values[step.index];
      }
    }
    return stageAvailable
        ? HanokRuinPhase.material
        : HanokRuinPhase.firstLesson;
  }

  /// The free step completed by the current button, if it is a free step.
  HanokRuinStep? get nextStep {
    final now = phase;
    if (now.index <= HanokRuinPhase.sweepYard.index) {
      return HanokRuinStep.beginning[now.index];
    }
    if (complete && wallCourses < HanokRuinStep.wall.length) {
      return HanokRuinStep.wall[wallCourses];
    }
    return null;
  }

  /// Stage whose material or result is on screen.
  int get stage => phase == HanokRuinPhase.material ? owned + 1 : owned;

  String get picture => switch (phase) {
    HanokRuinPhase.gate => 'g0',
    HanokRuinPhase.desk || HanokRuinPhase.sortStones => 'm0',
    HanokRuinPhase.cutWeeds => 'm1',
    HanokRuinPhase.sweepYard => 'm2',
    HanokRuinPhase.firstLesson => 'm3',
    HanokRuinPhase.material => HanokRuinArt.material(stage),
    HanokRuinPhase.result => HanokRuinArt.result(stage),
    HanokRuinPhase.wall => 'w$wallCourses',
  };

  /// The single picture worth decoding ahead of the next tap.
  String? get nextPicture => switch (phase) {
    HanokRuinPhase.gate => 'm0',
    HanokRuinPhase.desk => 'book',
    HanokRuinPhase.sortStones => 'm1',
    HanokRuinPhase.cutWeeds => 'm2',
    HanokRuinPhase.sweepYard => 'm3',
    HanokRuinPhase.firstLesson => HanokRuinArt.material(1),
    HanokRuinPhase.material => HanokRuinArt.result(stage),
    HanokRuinPhase.result when complete => 'w1',
    HanokRuinPhase.result => HanokRuinArt.material(owned + 1),
    HanokRuinPhase.wall =>
      wallCourses < HanokRuinStep.wall.length ? 'w${wallCourses + 1}' : null,
  };
}

/// Names of the approved scenes in docs/hanok_canon/ruin.
abstract final class HanokRuinArt {
  static String path(String name) =>
      'assets/illustrations/hanok_ruin/$name.webp';

  static String material(int stage) => 'p${stage.toString().padLeft(2, '0')}';
  static String result(int stage) => 's${stage.toString().padLeft(2, '0')}';

  static const gateFrames = ['g1', 'g2', 'g3', 'g4', 'g5'];

  static final List<String> names = List.unmodifiable([
    for (var i = 0; i < 4; i++) 'm$i',
    for (var i = 0; i <= HanokRuinJourney.stageCount; i++) result(i),
    for (var i = 1; i <= HanokRuinJourney.stageCount; i++) material(i),
    'w1',
    'w2',
    'w3',
    'g0',
    ...gateFrames,
    'map',
    'map2',
    'book',
    'gold',
    'lip',
    'panel',
  ]);

  /// A material picture that is not delivered yet shows the state before it,
  /// so a gap can never reveal a later stage.
  static String? fallback(String name) {
    final stage = name.startsWith('p') ? int.tryParse(name.substring(1)) : null;
    return stage == null ? null : result(stage - 1);
  }
}

/// Places on the plot map, in percent of map2.webp.
enum HanokRuinPlot {
  sarangchae('사랑채', 56.8, 53.2),
  changgo('창고', 34.5, 56.6),
  jungmunganchae('중문간채', 43.9, 49.0),
  araechae('아랫채', 37.7, 38.4),
  southPrivy('남측 측간', 24.1, 68.4),
  anchae('안채', 51.8, 41.5),
  anchaeStore('안채 곳간채', 31.2, 46.2),
  northPrivy('북측 측간', 20.7, 42.4),
  gotganchae('곳간채', 73.1, 43.2),
  ansarangchae('안사랑채', 86.4, 55.4),
  sadang('사당', 64.4, 36.7),
  gate('솟을대문', 47.2, 68.5);

  const HanokRuinPlot(this.korean, this.x, this.y);
  final String korean;
  final double x;
  final double y;

  static const plotCount = 11;
}
