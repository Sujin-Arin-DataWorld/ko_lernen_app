import 'dart:math' as math;
import 'dart:ui';

/// Unit direction in the approved camera coordinate system (+Y up, +Z forward).
final class GlobeVector {
  const GlobeVector(this.x, this.y, this.z);
  static const front = GlobeVector(0, 0, 1);
  final double x, y, z;
  double dot(GlobeVector b) => x * b.x + y * b.y + z * b.z;
  GlobeVector cross(GlobeVector b) =>
      GlobeVector(y * b.z - z * b.y, z * b.x - x * b.z, x * b.y - y * b.x);
  GlobeVector scale(double s) => GlobeVector(x * s, y * s, z * s);
  GlobeVector operator +(GlobeVector b) =>
      GlobeVector(x + b.x, y + b.y, z + b.z);
  GlobeVector get normalized => scale(1 / math.sqrt(dot(this)));
}

final class GlobeQuaternion {
  const GlobeQuaternion(this.v, this.w);
  static const identity = GlobeQuaternion(GlobeVector(0, 0, 0), 1);
  final GlobeVector v;
  final double w;

  GlobeQuaternion get inverse => GlobeQuaternion(v.scale(-1), w);

  GlobeQuaternion get _normalized {
    final length = math.sqrt(v.dot(v) + w * w);
    return GlobeQuaternion(v.scale(1 / length), w / length);
  }

  GlobeQuaternion operator *(GlobeQuaternion b) => GlobeQuaternion(
    v.cross(b.v) + b.v.scale(w) + v.scale(b.w),
    w * b.w - v.dot(b.v),
  )._normalized;

  static GlobeQuaternion between(GlobeVector a, GlobeVector b) {
    final dot = a.dot(b).clamp(-1.0, 1.0);
    if (dot < -.999999) {
      final axis = a.x.abs() < .9
          ? const GlobeVector(1, 0, 0)
          : const GlobeVector(0, 1, 0);
      return GlobeQuaternion(a.cross(axis).normalized, 0);
    }
    return GlobeQuaternion(a.cross(b), 1 + dot)._normalized;
  }

  GlobeVector rotate(GlobeVector vector) {
    final t = v.cross(vector).scale(2);
    return vector + t.scale(w) + v.cross(t);
  }
}

typedef GlobeAsterism = ({int band, GlobeVector direction});

/// A pointer maps directly to orientation. No animation clock or fling is used.
final class CourseGlobeTrackball {
  CourseGlobeTrackball(this.groups, this.unitCount, {int initialIndex = 0})
    : assert(unitCount > 0) {
    select(initialIndex);
  }

  final List<GlobeAsterism> groups;
  final int unitCount;
  GlobeQuaternion orientation = GlobeQuaternion.identity;
  GlobeVector focus = GlobeVector.front;
  int index = 0;
  ({int pointer, GlobeVector start, GlobeQuaternion base})? _gesture;

  static GlobeVector _trackball(Offset position, Size size) {
    final x = (position.dx / size.width - 453.4 / 887) / (275 / 887);
    final y = (358.6 / 887 - position.dy / size.height) / (278.3 / 887);
    final d = x * x + y * y;
    return GlobeVector(
      x,
      y,
      d < .5 ? math.sqrt(1 - d) : .5 / math.sqrt(d),
    ).normalized;
  }

  void begin(int pointer, Offset point, Size size) {
    _gesture ??= (
      pointer: pointer,
      start: _trackball(point, size),
      base: orientation,
    );
  }

  bool move(int pointer, Offset point, Size size) {
    final g = _gesture;
    if (g == null || g.pointer != pointer) return false;
    orientation =
        GlobeQuaternion.between(g.start, _trackball(point, size)) * g.base;
    _refresh();
    return true;
  }

  void end(int pointer) {
    if (_gesture?.pointer == pointer) _gesture = null;
  }

  void cancel() => _gesture = null;

  int _band(int unit) =>
      unitCount == 1 ? 1 : 1 + (9 * unit / (unitCount - 1)).round();

  GlobeVector _best(
    int band,
    double Function(GlobeVector) weight, {
    bool lastOnTie = false,
  }) {
    var match = GlobeVector.front;
    var best = double.negativeInfinity;
    for (final g in groups) {
      if (g.band == band) {
        final score = weight(g.direction);
        if (score > best || (lastOnTie && score == best)) {
          match = g.direction;
          best = score;
        }
      }
    }
    return match;
  }

  void _refresh() {
    final local = orientation.inverse.rotate(GlobeVector.front);
    index = (math.acos(local.z.clamp(-1, 1)) * (unitCount - 1) / math.pi)
        .round();
    focus = _best(_band(index), local.dot);
  }

  void select(int requested) {
    cancel();
    final next = requested.clamp(0, unitCount - 1);
    final local = orientation.inverse.rotate(GlobeVector.front);
    final bearing = math.atan2(local.y, local.x);
    var target = _best(
      _band(next),
      (d) => d.x * math.cos(bearing) + d.y * math.sin(bearing),
      lastOnTie: true,
    );
    if (unitCount != 10) {
      // Other real stages have 7–11 lessons. Keep the chosen atlas longitude
      // and project their actual index across the same north/south arc.
      final angle = unitCount == 1 ? 0.0 : math.pi * next / (unitCount - 1);
      final longitude = math.atan2(target.y, target.x);
      target = GlobeVector(
        math.sin(angle) * math.cos(longitude),
        math.sin(angle) * math.sin(longitude),
        math.cos(angle),
      );
    }
    orientation =
        GlobeQuaternion.between(orientation.rotate(target), GlobeVector.front) *
        orientation;
    _refresh();
  }
}
