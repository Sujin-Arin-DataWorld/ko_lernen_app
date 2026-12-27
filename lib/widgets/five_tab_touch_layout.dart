part of 'five_tab_artwork.dart';

/// Resolves illustrated controls in logical pixels after fitting the master.
/// Artwork, hit rectangles and the open level menu share one placement.
class _SceneViewport extends _ArtViewport {
  _SceneViewport(
    super.size,
    _Scene scene, {
    required bool english,
    required this.hopaeSize,
  }) {
    final layers = {for (final layer in scene.layers) layer.id: layer};
    final zones = {for (final zone in scene.actions) zone.id: zone};
    Rect ink(String id) => layers[id]!.ink;

    for (final (id, layer) in const [
      ('settings', 'hud-gear'),
      ('coins', 'hud-wallet'),
      ('profile', 'hud-cloud'),
    ]) {
      if (!zones.containsKey(id)) continue;
      final visual = project(ink(layer), header: true);
      var hit = fitTarget(visual);
      if (id == 'coins') {
        final gear = _hits['settings']!;
        hit = hit.translate(math.min(0.0, gear.left - _gap - hit.right), 0);
      }
      _hits[id] = hit;
      _offsets[id] = hit.center - visual.center;
    }

    if (hopaeSize != null && _hits.containsKey('profile')) {
      final cloud = project(
        ink('hud-cloud'),
        header: true,
      ).shift(_offsets['profile']!);
      final left = cloud.right + 4;
      final space = (_hits['coins']?.left ?? size.width) - _gap - left;
      final aspect = hopaeSize!.aspectRatio;
      final height = (38 * scale).clamp(23.0, 32.5).toDouble();
      final width = math.min(space, height * aspect);
      if (width > 0) {
        profileHopae = Rect.fromCenter(
          center: Offset(left + width / 2, cloud.center.dy),
          width: width,
          height: width / aspect,
        );
        _hits['profile'] = _hits['profile']!.expandToInclude(profileHopae!);
      }
    }

    if (zones.containsKey('level')) {
      final visible = ['hud-level-caret', 'hud-level', 'hud-sublevel']
          .where(layers.containsKey)
          .map(ink)
          .reduce((a, b) => a.expandToInclude(b));
      final visual = project(visible, header: true);
      final natural = fitTarget(visual);
      final upperBottom = math.max(
        _hits['settings']!.bottom,
        _hits['coins']!.bottom,
      );
      final hit = natural.translate(
        0,
        math.max(0.0, upperBottom + _gap - natural.top),
      );
      _hits['level'] = hit;
      final dy = math.max(0.0, hit.top + 2 - visual.top);
      _offsets['level'] = Offset(hit.center.dx - visual.center.dx, dy);
      levelInkY = visual.center.dy + dy;
    }

    if (zones.containsKey('sectionGye')) {
      if (zones.containsKey('room')) {
        roomSign = fitTarget(project(const Rect.fromLTRB(343, 397, 475, 430)));
      }
      _placeHanokHeader(layers, zones['hanok']);
      if (zones.containsKey('hanokBook')) {
        final book = fitTarget(project(zones['hanokBook']!.rect), height: 48);
        final quests = fitTarget(
          project(zones['hanokQuests']!.rect),
          height: 48,
        );
        final space = math.max(0.0, _gap - (quests.top - book.bottom));
        // Keep both rows within the paper, including short landscape panes.
        final down = math.min(
          space / 2,
          size.height - railHeight - quests.bottom,
        );
        final lift = math.max(
          0.0,
          quests.bottom + down - (size.height - railHeight - 16),
        );
        _offsets['hanokBook'] = Offset(0, down - space - lift);
        _offsets['hanokQuests'] = Offset(0, down - lift);
        _hits['hanokBook'] = book.shift(_offsets['hanokBook']!);
        _hits['hanokQuests'] = quests.shift(_offsets['hanokQuests']!);
      }
    }

    final turn = zones['nextBook'] ?? zones['previousBook'];
    if (turn != null) {
      final forward = turn.id == 'nextBook';
      final id = forward ? 'hangul' : 'smallTalk';
      final cell = super.target(zones[id]!);
      var arrow = super.target(turn);
      final dx = forward
          ? math.max(0.0, cell.left + 48 + _gap - arrow.left)
          : math.min(0.0, cell.right - 48 - _gap - arrow.right);
      arrow = arrow.translate(dx, 0);
      _offsets['book-turn-arrow'] = Offset(dx, 0);
      _hits[turn.id] = arrow;
      _hits[id] = Rect.fromLTRB(
        forward ? cell.left : math.max(cell.left, arrow.right + _gap),
        cell.top,
        forward ? math.min(cell.right, arrow.left - _gap) : cell.right,
        cell.bottom,
      );
    }

    // The title leads to the full feature. Its neighbouring content sometimes
    // has a deliberately broad hit area; keep that area below the title.
    for (final (id, layer) in const [
      ('todayDetails', 'today-heading'),
      ('courses', 'lernen-heading'),
      ('games', ''),
      ('rewards', 'rewards-heading'),
    ]) {
      if (!zones.containsKey(id)) continue;
      final visual = project(layer.isEmpty ? zones[id]!.rect : ink(layer));
      final hit = _below(fitTarget(visual, height: 48), [_hits['profile']!]);
      _hits[id] = hit;
      if (layer.isNotEmpty) _offsets[layer] = hit.center - visual.center;
    }
    if (zones.containsKey('dailyChallenge')) {
      final drawer = super.target(zones['ownWords']!);
      _hits['ownWords'] = Rect.fromLTRB(
        drawer.left,
        drawer.top,
        drawer.right,
        math.max(
          drawer.top + 48,
          math.min(drawer.bottom, size.height - railHeight - 16),
        ),
      );
      final challenge = _below(super.target(zones['dailyChallenge']!), [
        _hits['games']!,
      ]);
      final badge = _hits['level']!;
      _hits['dailyChallenge'] = challenge;
      if (challenge.top < badge.bottom + _gap &&
          challenge.right > badge.left - _gap) {
        _hits['dailyChallenge'] = Rect.fromLTRB(
          challenge.left,
          challenge.top,
          math.max(challenge.left + 48, badge.left - _gap),
          challenge.bottom,
        );
      }
    }
    for (final (id, above) in const [
      ('pronunciation', 'courses'),
      ('dailyLetter', 'courses'),
      ('vocab', 'level'),
      ('review', 'level'),
      ('continue', 'nextBook'),
      ('learningPath', 'previousBook'),
      ('collection', 'rewards'),
      ('syllables', 'dailyChallenge'),
      ('initials', 'dailyChallenge'),
    ]) {
      final control = _hits[above];
      if (!zones.containsKey(id) || control == null) continue;
      final r = super.target(zones[id]!);
      if (r.left < control.right &&
          r.right > control.left &&
          control.bottom + _gap > r.top) {
        final newTop = control.bottom + _gap;
        if (r.bottom - newTop >= 48) {
          _hits[id] = Rect.fromLTRB(r.left, newTop, r.right, r.bottom);
        }
      }
    }
    if (zones.containsKey('dailyQuests')) {
      rewards = _RewardSheetLayout(this, layers, zones, english);
      _hits.addAll(rewards!.hits);
      _offsets.remove('rewards-heading');
    }
  }

  static const _gap = 8.0;
  final _hits = <String, Rect>{};
  final _offsets = <String, Offset>{};
  double levelInkY = 0;

  /// First free line below the Mein Hanok / Gye / Dancheong titles.
  double get hanokHomeTop => (_hits['sectionMeinHanok']?.bottom ?? 0) + _gap;
  Rect? roomSign;
  final HopaeSize? hopaeSize;
  Rect? profileHopae;
  _RewardSheetLayout? rewards;
  bool get separatesPaintedCaret =>
      _hits.containsKey('level') &&
      ((_offsets['level']?.dy ?? 0) - top).abs() > .01;

  Rect _below(Rect r, Iterable<Rect> controls) {
    var top = r.top;
    for (final control in controls) {
      if (r.left < control.right && control.left < r.right) {
        top = math.max(top, control.bottom + _gap);
      }
    }
    return r.translate(0, top - r.top);
  }

  void _placeHanokHeader(Map<String, _Layer> layers, _Zone? overview) {
    const tabs = [
      ('sectionMeinHanok', 'hanok-subtab-mein-hanok'),
      ('sectionGye', 'hanok-subtab-gye'),
      ('sectionDancheong', 'hanok-subtab-dancheong'),
    ];
    final inks = [
      for (final (_, layer) in tabs) super.project(layers[layer]!.ink),
    ];
    final union = inks.reduce((a, b) => a.expandToInclude(b));
    final row = _below(fitTarget(union, height: 48), _hits.values);
    final dy = math.max(0.0, row.top + 2 - union.top);
    final middle = fitTarget(inks[1], height: 48);
    for (final (index, tab) in tabs.indexed) {
      final (id, layer) = tab;
      final natural = fitTarget(inks[index], height: 48);
      final dx = switch (index) {
        0 => math.min(0.0, middle.left - _gap - natural.right),
        2 => math.max(0.0, middle.right + _gap - natural.left),
        _ => 0.0,
      };
      _offsets[layer] = Offset(dx, dy);
      _hits[id] = Rect.fromCenter(
        center: Offset(natural.center.dx + dx, row.center.dy),
        width: natural.width,
        height: row.height,
      );
    }

    if (overview != null) {
      final title = super.target(overview);
      if (title.top < row.bottom + _gap) {
        // The title and roof are one painting. Use the exposed estate below
        // the tabs without resizing it or covering the separate room gate.
        final roof = project(const Rect.fromLTRB(40, 169, 500, 482));
        final top = row.bottom + _gap;
        final sign = roomSign!;
        final aboveSign = sign.top - _gap >= top + 48;
        _hits[overview.id] = Rect.fromLTRB(
          roof.left,
          top,
          aboveSign ? roof.right : math.min(roof.right, sign.left - _gap),
          aboveSign
              ? math.min(roof.bottom, sign.top - _gap)
              : math.max(top + 48, roof.bottom),
        );
      }
    }
  }

  @override
  Rect target(_Zone zone) => _hits[zone.id] ?? super.target(zone);

  @override
  Rect layerRect(_Layer layer, Rect rect) {
    final id = layer.id;
    var base = super.layerRect(layer, rect);
    if (id == 'book-turn-arrow' && base.width < 19.428 && base.width > 0) {
      // The master contains transparent margins. Keep its actual chevron at
      // least as legible as at the approved 540-dp reference size.
      base = Rect.fromCenter(
        center: base.center,
        width: 19.428,
        height: 19.428 * base.height / base.width,
      );
    }
    final group = switch (id) {
      'hud-cloud' => 'profile',
      'hud-gear' => 'settings',
      'hud-wallet' || 'hud-coin' => 'coins',
      'hud-level' || 'hud-sublevel' || 'hud-level-caret' => 'level',
      'hanok-hanoktitle' => 'hanokBook',
      'hanok-action-symbol-2' when _hits.containsKey('hanokBook') =>
        'hanokBook',
      'hanok-quest-3' || 'hanok-quest-4' => 'hanokQuests',
      _ => id.startsWith('hud-wallet-digit-') ? 'coins' : id,
    };
    final placed = base.shift(_offsets[group] ?? Offset.zero);
    return rewards?.place(layer, placed) ?? placed;
  }

  Rect levelMenu(int tabIndex) {
    final level = _hits['level']!;
    final left = side + 14 * scale;
    final width = math.min(
      (tabIndex == 1 ? 392 : 439) * scale,
      level.left - _gap - left,
    );
    final height = math.max(48.0, 60 * scale);
    return _below(
      Rect.fromLTWH(left, level.center.dy - height / 2, width, height),
      [_hits['profile']!, _hits['coins']!, _hits['settings']!],
    );
  }
}
