part of 'five_tab_artwork.dart';

typedef _Json = Map<String, dynamic>;

/// Extend the green material behind system bars and across the hinge, keeping
/// the illustrated contents and their touch targets in one unobstructed pane.
class _FiveTabSafeSurface extends StatelessWidget {
  const _FiveTabSafeSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: 540,
          height: 1080,
          child: Image.asset(
            'assets/five_tabs/art/shared-background.webp',
            fit: BoxFit.fill,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
      ),
      DisplayFeatureSubScreen(child: SafeArea(child: child)),
    ],
  );
}

Rect _rect(List<dynamic> v) => Rect.fromLTWH(
  (v[0] as num).toDouble(),
  (v[1] as num).toDouble(),
  (v[2] as num).toDouble(),
  (v[3] as num).toDouble(),
);

Color _colour(String? input, [Color fallback = Colors.transparent]) {
  if (input == null || input == 'transparent') return fallback;
  final s = input.replaceFirst('#', '');
  if (s.length == 6) return Color(0xff000000 | int.parse(s, radix: 16));
  if (s.length == 8) {
    return Color(int.parse(s.substring(6) + s.substring(0, 6), radix: 16));
  }
  return fallback;
}

class _ArtLibrary {
  _ArtLibrary(_Json json, _Json outlines)
    : scenes = {
        for (final entry in (json['screens'] as _Json).entries)
          entry.key: _Scene(entry.value as _Json),
      },
      files = Map<String, String>.from(json['files'] as Map),
      contours = outlines.map(
        (id, polygons) =>
            MapEntry(id, _IllustrationContour.pathFrom(polygons as List)),
      ),
      labels = {
        for (final entry in (json['labels'] as _Json).entries)
          entry.key: List<String>.from(entry.value as List),
      },
      motion = (json['motion'] as _Json?) ?? {},
      digits = (json['digitMetrics'] as _Json?) ?? {},
      levelInk = {
        for (final entry in ((json['levelInk'] as _Json?) ?? {}).entries)
          entry.key: _rect(entry.value as List),
      };

  static final _cache = Expando<Future<_ArtLibrary>>();
  static final _ready = Expando<_ArtLibrary>();
  static Future<_ArtLibrary> load(AssetBundle bundle) => _cache[bundle] ??=
      Future.wait([
        bundle.loadString('assets/five_tabs/scenes.json'),
        bundle.loadString('assets/five_tabs/art/illustration-contours.json'),
      ]).then(
        (data) => _ready[bundle] = _ArtLibrary(
          jsonDecode(data[0]) as _Json,
          jsonDecode(data[1]) as _Json,
        ),
      );

  final Map<String, _Scene> scenes;
  final Map<String, Path> contours;
  final Map<String, String> files;
  final Map<String, List<String>> labels;
  final _Json motion;
  final _Json digits;
  final Map<String, Rect> levelInk;
  String path(String asset) => 'assets/five_tabs/${files[asset]!}';
  String label(_Zone zone, bool english) =>
      labels[zone.id]?[english ? 1 : 0] ?? zone.name;
}

final _levels = [for (final level in LearnerLevel.values) level.display];

enum _WindState {
  collected,
  ready,
  preview;

  String label(AppL10n t) => switch (this) {
    collected => t.fiveTabsCollected,
    ready => t.fiveTabsBojagiReady,
    preview => t.fiveTabsPreview,
  };
}

_WindState? _windState(Map<String, String> values) {
  if (values['ownsWindChime'] == 'true') {
    return _WindState.collected;
  }
  if (values['pendingWindChime'] == 'true') {
    return _WindState.ready;
  }
  if (values['ownsWindChime'] == 'false' &&
      values['pendingWindChime'] == 'false') {
    return _WindState.preview;
  }
  return null;
}

String? _selectedLevel(Map<String, String> values) {
  final code = (values['selectedLevel'] ?? '').trim();
  final level = (code.isEmpty ? values['unitLevel'] ?? '' : code)
      .split('.')
      .first
      .toUpperCase();
  return _levels.contains(level) ? level : null;
}

String? _selectedSuffix(Map<String, String> values) {
  final unit = (values['unitLevel'] ?? '').split('.');
  final confirmed =
      values['selectedSublevel'] ??
      (unit.first.toUpperCase() == _selectedLevel(values)
          ? values['unitSublevel'] ?? (unit.length > 1 ? unit.last : '')
          : '');
  final suffix = confirmed.replaceFirst('.', '');
  return suffix == '1' || suffix == '2' ? suffix : null;
}

Rect _placeInk(Rect ink, Rect normalized) {
  final width = ink.width / normalized.width;
  final height = ink.height / normalized.height;
  return Rect.fromLTWH(
    ink.left - normalized.left * width,
    ink.top - normalized.top * height,
    width,
    height,
  );
}

class _Scene {
  _Scene(_Json json)
    : layers = [
        for (final value in json['layers'] as List) _Layer(value as _Json),
      ],
      actions = [
        for (final value in json['actions'] as List) _Zone(value as _Json),
      ];
  _Scene._(this.layers, this.actions);
  final List<_Layer> layers;
  final List<_Zone> actions;

  /// The Hanok page without its finished buildings and their controls.
  late final _Scene withoutEstate = _Scene._(
    [
      for (final layer in layers)
        if (!layer.id.startsWith('hanok-') ||
            layer.id.startsWith('hanok-subtab-'))
          layer,
    ],
    [
      for (final zone in actions)
        if (!const {
          'hanok',
          'room',
          'hanokBook',
          'hanokQuests',
        }.contains(zone.id))
          zone,
    ],
  );
}

class _Layer {
  _Layer(this.data)
    : id = data['id'] as String,
      rect = _rect(data['rect'] as List);
  final _Json data;
  final String id;
  final Rect rect;
  Rect get ink =>
      data['inkRect'] is List ? _rect(data['inkRect'] as List) : rect;
  String? get asset => data['asset'] as String?;
  String? get binding => data['binding'] as String?;
}

class _Zone {
  _Zone(this.data)
    : id = data['id'] as String,
      name = data['name'] as String,
      rect = _rect(data['rect'] as List);
  final _Json data;
  final String id;
  final String name;
  final Rect rect;
  int? get tab => id.startsWith('nav-') ? int.tryParse(id.substring(4)) : null;
}

class _ArtViewport {
  const _ArtViewport(this.size);
  final Size size;
  double get railHeight => math.min(
    size.height,
    math.max(48.0, 93 * math.min(size.width / 540, size.height / 1080)),
  );
  double get scale => math.max(
    0.0,
    math.min(size.width / 540, (size.height - railHeight) / 987),
  );
  double get side => (size.width - 540 * scale) / 2;
  double get top => (size.height - railHeight - 987 * scale) / 2;

  Rect project(Rect r, {bool rail = false, bool header = false}) {
    if (rail) {
      final y = size.height - railHeight;
      if (r.width >= 540) return Rect.fromLTWH(0, y, size.width, railHeight);
      final cell = (r.center.dx / 108).floor().clamp(0, 4);
      final s = math.min(railHeight / 93, size.width / 540);
      return Rect.fromCenter(
        center: Offset(
          (cell + .5) * size.width / 5 + (r.center.dx - (cell + .5) * 108) * s,
          y + railHeight / 2 + (r.center.dy - 1033.5) * s,
        ),
        width: r.width * s,
        height: r.height * s,
      );
    }
    return Rect.fromLTWH(
      side + r.left * scale,
      (header ? 0 : top) + r.top * scale,
      r.width * scale,
      r.height * scale,
    );
  }

  Rect target(_Zone zone) {
    final tab = zone.tab;
    if (tab != null) {
      final w = size.width / 5;
      return Rect.fromLTWH(tab * w, size.height - railHeight, w, railHeight);
    }
    return fitTarget(
      project(
        zone.rect,
        header: const {
          'settings',
          'profile',
          'coins',
          'level',
        }.contains(zone.id),
      ),
    );
  }

  Rect layerRect(_Layer layer, Rect rect) => project(
    rect,
    rail: layer.id.startsWith('nav-'),
    header: layer.id.startsWith('hud-'),
  );

  Rect fitTarget(Rect r, {double? height}) {
    final w = math.min(size.width, math.max(48.0, r.width));
    final h = math.min(
      size.height - railHeight,
      math.max(48.0, height ?? r.height),
    );
    return Rect.fromLTWH(
      (r.center.dx - w / 2).clamp(0, size.width - w).toDouble(),
      (r.center.dy - h / 2).clamp(0, size.height - railHeight - h).toDouble(),
      w,
      h,
    );
  }
}
