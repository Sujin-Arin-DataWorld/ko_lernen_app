part of 'five_tab_artwork.dart';

class _FiveTabPaint extends StatelessWidget {
  const _FiveTabPaint({
    required this.library,
    required this.scene,
    required this.view,
    required this.values,
    required this.english,
    required this.active,
    required this.t,
    required this.fixed,
    required this.titleOpacity,
    required this.page,
  });
  final _ArtLibrary library;
  final _Scene scene;
  final _ArtViewport view;
  final Map<String, String> values;
  final bool english, fixed;
  final _Zone? active;
  final double t, titleOpacity;
  final String page;

  Widget? _bound(_Layer l) {
    final key = l.binding!;
    if (key == 'unitLevel' || key == 'unitSublevel') {
      final major = key == 'unitLevel';
      final value = major ? _selectedLevel(values) : _selectedSuffix(values);
      if (value == null) return null;
      final asset = major
          ? 'word-lernen-level-${value.toLowerCase()}'
          : 'level-suffix-$value';
      if (!library.files.containsKey(asset)) return null;
      final r = l.asset == asset || !library.levelInk.containsKey(asset)
          ? l.rect
          : _placeInk(l.ink, library.levelInk[asset]!);
      return _place(
        l,
        rect: r,
        child: Image.asset(
          library.path(asset),
          key: ValueKey(
            'five-tab-level-art-${major ? value : 'suffix-$value'}',
          ),
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      );
    }
    if (key == 'coins' || key == 'unitNumber') {
      final group = scene.layers.where((x) => x.binding == key).toList();
      final value = values[key]?.trim() ?? (key == 'coins' ? '–' : '');
      if (value.isEmpty) return null;
      final match = group.map((x) => x.data['fixture']).join();
      if (value == match) return _place(l);
      if (l != group.first) return null;
      final box = group
          .map((x) => x.ink)
          .reduce((a, b) => a.expandToInclude(b));
      final r = key == 'coins' ? box.inflate(2) : box;
      if (key == 'coins' &&
          library.digits.length == 10 &&
          RegExp(r'^\d+$').hasMatch(value)) {
        return _place(l, rect: r, child: _wallet(value));
      }
      return _place(
        l,
        rect: r,
        child: _inscription(
          value,
          key == 'coins' ? 'FiveGold' : 'FiveNumber',
          r.height,
          key == 'coins' ? const Color(0xfff6dfb6) : const Color(0xfffbeac4),
          view.scale,
        ),
      );
    }
    if (key == 'unitTitle' ||
        key == 'previous' ||
        key == 'packName' ||
        key == 'gyeName') {
      var value = values[key]?.trim() ?? '';
      if (key == 'gyeName' && value.isEmpty) {
        if ((int.tryParse(values['gyeCount'] ?? '') ?? 0) <= 0) {
          return _place(l);
        }
        value = english ? 'My Gye' : 'Meine Gye';
      }
      if (value.isEmpty) return null;
      final fixture =
          l.data['fixture']?.toString() ?? l.data['text']?.toString();
      if (value == fixture ||
          value.replaceAll(RegExp(r'\s+'), ' ') ==
              fixture?.replaceAll(RegExp(r'\s+'), ' ')) {
        return _place(l);
      }
      final r = l.ink;
      final font = switch (key) {
        'previous' => 'MaruBuri',
        'gyeName' => 'FiveHanokAction',
        _ => 'FiveLesson',
      };
      return _place(
        l,
        rect: r,
        child: _inscription(
          value,
          font,
          key == 'gyeName'
              ? 34
              : r.height *
                    (key == 'unitTitle' || key == 'previous' ? .56 : .84),
          const Color(0xff382518),
          view.scale,
          lines: key == 'unitTitle' || key == 'previous' ? 2 : 1,
        ),
      );
    }
    if (key == 'dailyDone') {
      final count = int.tryParse(values[key] ?? '');
      if (count == null) return null;
      final total = (int.tryParse(values['dailyTotal'] ?? '') ?? 3).clamp(1, 3);
      final n = count.clamp(0, total);
      final text = l.id.endsWith('diamonds')
          ? '◆' * n + '◇' * (total - n)
          : '$n/$total';
      return _rewardLine(l, text);
    }
    if (key == 'questStatus') {
      final value =
          values[l.data['row'] == 0
              ? 'firstUnitCredited'
              : 'secondUnitCredited'];
      if (value != 'true' && value != 'false') return null;
      final credited = value == 'true';
      if (l.id.contains('-mark-')) {
        return _place(
          l,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: credited ? const Color(0xff4c7b5b) : Colors.transparent,
              border: Border.all(
                color: const Color(0xff705f43),
                width: view.scale * 1.8,
              ),
            ),
          ),
        );
      }
      final text = credited
          ? (english ? 'Credited' : 'Gutgeschrieben')
          : (english ? 'Still open' : 'Noch offen');
      return _rewardLine(l, text);
    }
    if (key == 'rewardAmount') return _place(l);
    if (key == 'wordChainWins') {
      final wins = int.tryParse(values[key] ?? '');
      if (wins == null) return null;
      if (l.id == 'reward-chain-count') {
        return _rewardLine(l, '$wins/${values['wordChainTarget'] ?? '10'}');
      }
      if (l.data['threshold'] is num) {
        final on = wins >= (l.data['threshold'] as num);
        // Filled knots include transparent padding. Use the same registration
        // for every link when it changes between its empty and filled state.
        final empty = scene.layers
            .firstWhere(
              (layer) => layer.data['threshold'] != null && layer.asset == null,
            )
            .rect;
        final filled = scene.layers
            .firstWhere(
              (layer) =>
                  layer.data['threshold'] != null &&
                  layer.asset == 'reward-knot',
            )
            .rect;
        final center = l.rect.center;
        final r = Rect.fromCenter(
          center: center,
          width: empty.width,
          height: empty.height,
        );
        if (on && library.files.containsKey('reward-knot')) {
          final glowing =
              active?.id == 'knot' && l.data['threshold'] == wins.clamp(1, 10);
          final front = Image.asset(
            library.path('reward-knot'),
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            filterQuality: FilterQuality.medium,
          );
          return _place(
            l,
            rect: Rect.fromCenter(
              center: center,
              width: filled.width,
              height: filled.height,
            ),
            child: glowing
                ? ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Color.fromRGBO(
                        255,
                        222,
                        127,
                        math.sin(math.pi * t) * .46,
                      ),
                      BlendMode.srcATop,
                    ),
                    child: front,
                  )
                : front,
          );
        }
        return _place(
          l,
          rect: r,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(r.height / 2 * view.scale),
              border: Border.all(
                color: const Color(0xff9a5533),
                width: view.scale * 2,
              ),
            ),
          ),
        );
      }
    }
    if (key == 'rewardOwnership') {
      if (l.id == 'reward-bojagi-caption') {
        final caption = _windState(values, english);
        if (caption == null) return null;
        final preview =
            values['ownsWindChime'] == 'false' &&
            values['pendingWindChime'] == 'false' &&
            values['wordChainTarget'] != null;
        return _rewardLine(l, preview ? '+ 1 Bojagi' : caption);
      }
      return _rewardLine(l, english ? 'Wind chime' : 'Windspiel');
    }
    return null;
  }

  Widget _rewardLine(_Layer l, String text, {Rect? rect}) {
    final size = (view as _SceneViewport).rewards!.fontSize(l.id);
    final centered =
        l.id == 'reward-wind-label' || l.id == 'reward-bojagi-caption';
    final bold =
        l.id == 'reward-wind-label' ||
        l.id == 'rewards-daily-count' ||
        l.id.startsWith('reward-row-lettering-');
    return _place(
      l,
      rect: rect,
      child: Align(
        alignment: centered ? Alignment.center : Alignment.centerLeft,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          textAlign: centered ? TextAlign.center : TextAlign.left,
          style: TextStyle(
            inherit: false,
            fontFamily: 'Lora',
            fontFamilyFallback: const ['NotoSansKR'],
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            fontSize: size,
            height: 1.28,
            color: _colour(l.data['color'] as String?, const Color(0xff3d2c19)),
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }

  Widget _wallet(String amount) => LayoutBuilder(
    builder: (context, c) {
      final assets = amount.split('').map((digit) => 'digit-$digit').toList();
      final ratios = [
        for (final asset in assets)
          (library.digits[asset]['ratio'] as num).toDouble(),
      ];
      const gap = .09;
      final width =
          ratios.fold(0.0, (a, b) => a + b) + gap * (assets.length - 1);
      final height = math.min(c.maxHeight, c.maxWidth / width);
      var left = (c.maxWidth - height * width) / 2;
      final top = (c.maxHeight - height) / 2;
      final glyphs = <Widget>[];
      for (final (index, asset) in assets.indexed) {
        final ink = Rect.fromLTWH(left, top, ratios[index] * height, height);
        left += ink.width + gap * height;
        final original = _rect(library.digits[asset]['ink'] as List);
        glyphs.add(
          Positioned.fromRect(
            rect: _placeInk(ink, original),
            child: Image.asset(
              library.path(asset),
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
          ),
        );
      }
      return Stack(clipBehavior: Clip.none, children: glyphs);
    },
  );

  Widget _place(_Layer layer, {Rect? rect, Widget? child}) {
    final animation = _animation;
    final tracks = animation?['tracks'] as _Json?;
    final track = tracks?[layer.id] as List?;
    final pivot = animation?['pivots']?[layer.id] as List?;
    final transform = track == null ? null : _sample(track, t);
    return _placeLayer(
      layer,
      view,
      library,
      english: english,
      rect: rect,
      child: child,
      transform: transform,
      pivot: pivot,
    );
  }

  _Json? get _animation {
    final animation = library.motion[active?.id] as _Json?;
    return animation?['page'] == null || animation?['page'] == page
        ? animation
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final activeId = active?.id;
    final motion = _animation;
    final hidden = (motion?['hide'] as List?) ?? const [];
    final playing = active != null && (fixed || t < 1);
    final layers = <Widget>[];
    final titles = {'rewards-heading', 'rewards-task-heading'};
    final ordered = page == 'belohnungen'
        ? [
            for (final layer in scene.layers) ...[
              if (!titles.contains(layer.id)) layer,
              if (layer.id == 'rewards-hd-chest')
                ...scene.layers.where((l) => titles.contains(l.id)),
            ],
          ]
        : scene.layers;
    for (final l in ordered) {
      if (values['liveTasks'] == 'true' && l.id.startsWith('reward-')) continue;
      // The shared green artwork extends behind safe areas in _FiveTabSafeSurface.
      if (l.id == 'green-background') continue;
      if (playing && hidden.contains(l.id)) continue;
      final sprites = l.data['atlas'] ?? l.data['sprite'];
      if (sprites is String && playing && _matchesSprite(l, activeId)) {
        final book = l.data['atlas'] != null;
        final n = book ? 46 : 19;
        final frame = (fixed
            ? (book ? 22 : 7)
            : math.min(n - 1, (t * n).floor()));
        layers.add(
          _place(
            l,
            child: _AtlasCell(
              library.path(sprites),
              book ? 7 : 5,
              book ? 7 : 4,
              frame,
            ),
          ),
        );
      } else if (l.id == 'rewards-hd-chest' &&
          values.containsKey('openableGifts')) {
        layers.add(
          _place(
            l,
            child: _RewardChestFace(
              library: library,
              ready: (int.tryParse(values['openableGifts']!) ?? 0) > 0,
              english: english,
            ),
          ),
        );
      } else if (l.id == 'hanok-hanoktitle' &&
          (int.tryParse(values['ownedSarangchaeStage'] ?? '') ?? 0) > 0) {
        layers.add(
          _place(
            l,
            child: _inscription(
              english ? 'Your Hanok book' : 'Dein Hanok-Buch',
              'FiveHanokAction',
              34,
              const Color(0xff382518),
              view.scale,
            ),
          ),
        );
      } else if (english && l.id.startsWith('reward-row-lettering-')) {
        layers.add(_rewardLine(l, _englishArt[l.id]!, rect: l.ink));
      } else if (l.binding != null) {
        final w = _bound(l);
        if (w != null) layers.add(w);
      } else {
        layers.add(_place(l));
      }
      if (l.id == 'hud-cloud' && view is _SceneViewport) {
        final sceneView = view as _SceneViewport;
        final tag = sceneView.profileHopae;
        if (tag != null) {
          layers.add(
            Positioned.fromRect(
              rect: tag,
              child: ProfileHopae(
                key: const ValueKey('five-tab-profile-hopae'),
                name: values['profileName']!.trim(),
                size: sceneView.hopaeSize!,
              ),
            ),
          );
        }
      }
      if (l.id == 'rewards-paper-chest') {
        final sheet = (view as _SceneViewport).rewards!;
        final shift = sheet.hookOffset;
        final liveTasks = values['liveTasks'] == 'true';
        if (liveTasks || shift.distance > .01) {
          // The backing sheet includes a peg for the fixed wind chime.
          // Clear it when the live list places its own reward illustration.
          const peg = Rect.fromLTWH(376.5, 831, 17, 21);
          final original = sheet.paperRect(peg);
          layers.add(
            _paperPatch(
              l,
              peg.shift(const Offset(-22, 0)),
              original,
              'reward-hook-repair',
            ),
          );
          if (liveTasks) continue;
          layers.add(
            _paperPatch(l, peg, sheet.artwork(peg).shift(shift), 'reward-hook'),
          );
          final thread = sheet
              .artwork(const Rect.fromLTRB(384.5, 846, 386, 869))
              .shift(shift);
          layers.add(
            Positioned.fromRect(
              key: const ValueKey('five-tab-layer-reward-hook-thread'),
              rect: thread,
              child: const ColoredBox(color: Color(0xff9a713b)),
            ),
          );
        }
      }
    }
    if (playing && motion?['sheet'] is String) {
      final name = motion!['sheet'] as String;
      final n = motion['count'] as int;
      final frame = math.min(n - 1, (t * n).floor());
      layers.add(
        Positioned.fromRect(
          rect: view.project(_rect(motion['rect'] as List)),
          child: _AtlasCell(
            library.path(name),
            motion['columns'] as int,
            motion['rows'] as int,
            frame,
          ),
        ),
      );
    }
    final shutter = active?.data['shutter'];
    if (playing && shutter is Map) {
      final samples = shutter['alpha'] as List;
      final a =
          (samples[math.min(samples.length - 1, (samples.length * t).floor())]
                  as num)
              .toDouble();
      final camera = scene.layers
          .where((l) => l.id == 'book-prop-buch-fotografieren')
          .firstOrNull;
      if (a > 0 && camera != null) {
        layers.add(
          Positioned.fromRect(
            rect: view.project(camera.rect),
            child: ClipPath(
              clipper: _ShutterClipper(),
              child: ColoredBox(color: Color.fromRGBO(19, 23, 20, a)),
            ),
          ),
        );
      }
    }
    final titleRect = active?.data['titleRect'];
    if (titleRect is List && titleOpacity > 0) {
      var r = _rect(titleRect);
      double? lip;
      final tracker = active?.data['drawerTrack'] as _Json?;
      if (tracker != null && playing) {
        lip = (tracker['lipY'] as num) * 10.8;
        final dy = tracker['dy'] as List;
        final offset =
            (dy[math.min(dy.length - 1, (t * dy.length).floor())] as num)
                .toDouble() *
            10.8;
        r = r.shift(Offset(0, offset));
      }
      final word = active?.data['word'] as String?;
      final text = library.label(active!, english);
      final proposed = view.project(r);
      final visible = lip == null
          ? proposed
          : proposed.intersect(
              Rect.fromLTWH(
                0,
                view.top + lip * view.scale,
                view.size.width,
                view.size.height,
              ),
            );
      if (!visible.isEmpty) {
        final title = Opacity(
          opacity: titleOpacity,
          child: !english && word != null
              ? Image.asset(
                  library.path(word),
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                )
              : _inscription(
                  text,
                  page.startsWith('spiele') ? 'FiveGame' : 'FiveLearn',
                  r.height,
                  const Color(0xff214838),
                  view.scale,
                ),
        );
        layers.add(
          Positioned.fromRect(
            rect: visible,
            child: ClipRect(
              child: Stack(
                children: [
                  Positioned.fromRect(
                    rect: proposed.shift(-visible.topLeft),
                    child: title,
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }
    return Stack(clipBehavior: Clip.hardEdge, children: layers);
  }

  Widget _paperPatch(_Layer paper, Rect source, Rect destination, String key) {
    final s = (view as _SceneViewport).rewards!.artScale;
    final frame = Rect.fromLTWH(
      -source.left * s,
      -source.top * s,
      540 * s,
      1080 * s,
    );
    return Positioned.fromRect(
      key: ValueKey('five-tab-layer-$key'),
      rect: destination,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: frame,
              child: Image.asset(
                library.path(paper.asset!),
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _matchesSprite(_Layer l, String? id) => switch (l.id) {
    'book-prop-wiederholen' => id == 'review',
    'book-prop-meine-woerter' => id == 'wordbook',
    'book-prop-small-talk' => id == 'smallTalk',
    _ =>
      l.id.startsWith('pack-prop-') && id == 'practice:${l.id.substring(10)}',
  };
}

List<double> _sample(List track, double progress) {
  final index = progress * (track.length - 1),
      lo = index.floor(),
      hi = index.ceil();
  final a = track[lo] as List, b = track[hi] as List;
  return List.generate(
    a.length,
    (i) =>
        (a[i] as num).toDouble() +
        ((b[i] as num) - (a[i] as num)) * (index - lo),
  );
}

const _englishArt = {
  'today-heading': 'Today',
  'lernen-heading': 'Learn',
  'rewards-heading': 'Rewards',
  'rewards-task-heading': 'Quests',
  'reward-row-lettering-0': 'First new unit',
  'reward-row-lettering-1': 'Second new unit',
  'reward-row-lettering-2': 'Word chain',
  'hanok-hanoktitle': 'Your first book awaits',
  'hanok-gyetitle': 'One team, one weekly goal',
  'hanok-solo': 'Continue on my own',
  'hanok-muster': 'Patterns',
  'hanok-kunstwerke': 'Artwork',
  'hanok-dancheongtitle': 'Time to paint!',
  'hanok-subtab-mein-hanok': 'My Hanok',
  'panel-6-img-art': 'My words',
  'panel-11-spiele-minimum1-cards-art': '1 word or more',
  'panel-14-spiele-minimum2-pairs-art': '2 words or more',
  'panel-17-spiele-minimum1-typing-art': '1 word or more',
  'panel-20-spiele-minimum4-quiz-art': '4 words or more',
};

Widget _placeLayer(
  _Layer layer,
  _ArtViewport view,
  _ArtLibrary lib, {
  required bool english,
  Rect? rect,
  Widget? child,
  List<double>? transform,
  List? pivot,
}) {
  final data = layer.data;
  var r = rect ?? layer.rect;
  if (layer.id == 'hud-cloud') {
    child ??= ApprovedChromeImage(
      asset: ApprovedChromeAssets.cloud,
      size: view.layerRect(layer, r).width,
    );
  }
  final translated = english ? _englishArt[layer.id] : null;
  if (child == null && translated != null) {
    r = layer.ink;
    child = _inscription(
      translated,
      'FiveHeading',
      r.height * .9,
      const {
            'today-heading',
            'lernen-heading',
            'rewards-heading',
            'hanok-subtab-mein-hanok',
          }.contains(layer.id)
          ? const Color(0xfff8e2bb)
          : const Color(0xff654523),
      view.scale,
    );
    if (layer.id == 'rewards-heading') {
      // This embedded colour font supplies its own brown pigments. Retain the
      // actual FiveHeading glyph outline and apply the light header ink.
      child = ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0xfff8e2bb), BlendMode.srcIn),
        child: child,
      );
    }
  }
  final body =
      child ??
      switch (data['kind']) {
        'image' => Image.asset(
          lib.path(layer.asset!),
          key: ValueKey(layer.asset),
          excludeFromSemantics: true,
          filterQuality: FilterQuality.medium,
          fit: switch (data['fitMode'] ?? data['fit']) {
            'contain' => BoxFit.contain,
            'cover' => BoxFit.cover,
            _ => BoxFit.fill,
          },
        ),
        'text' => _layerText(layer, data['text']?.toString() ?? '', view.scale),
        _ => _surface(layer, view.scale),
      };
  final outline = lib.contours[layer.id];
  Widget painted = outline == null
      ? body
      : ClipPath(clipper: _IllustrationContour(outline), child: body);
  if (layer.id == 'soban-table' &&
      view is _SceneViewport &&
      view.separatesPaintedCaret) {
    // The original table includes a second copy of the caret below its HUD.
    // Reveal the original shared green fabric where this baked copy sat.
    painted = ClipPath(
      clipper: const _SourceCutout(Rect.fromLTRB(457, 106, 469, 124)),
      child: painted,
    );
  } else if (layer.id == 'rewards-hd-chest') {
    // The baked German lettering ends above y=188. Feather only the decorative
    // transition into the clean backing plate; the HD chest begins below 205.
    painted = ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.transparent,
          Colors.white,
          Colors.white,
        ],
        stops: [0, 188 / 1080, 205 / 1080, 1],
      ).createShader(bounds),
      child: painted,
    );
    if (view is _SceneViewport && view.rewards != null) {
      painted = view.rewards!.crown(painted);
    }
  }
  final angle =
      ((data['rotation'] as num?)?.toDouble() ?? 0) +
      (transform != null && transform.length >= 3 ? transform[2] : 0);
  if (angle != 0) {
    painted = Transform.rotate(
      angle: angle * math.pi / 180,
      alignment: pivot == null
          ? Alignment.center
          : Alignment(
              2 * ((pivot[0] as num) - r.left) / r.width - 1,
              2 * ((pivot[1] as num) - r.top) / r.height - 1,
            ),
      child: painted,
    );
  }
  if (transform != null) {
    r = r.shift(Offset(transform[0], transform[1]));
    if (transform.length > 3) {
      painted = Opacity(opacity: transform[3].clamp(0, 1), child: painted);
    }
  }
  final isRail = layer.id.startsWith('nav-');
  if (data['clipRect'] case final List clip) {
    final clipRect = view.project(_rect(clip));
    final destination = view.project(r, rail: isRail);
    return Positioned.fromRect(
      key: ValueKey('five-tab-layer-${layer.id}'),
      rect: clipRect,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: destination.shift(-clipRect.topLeft),
              child: painted,
            ),
          ],
        ),
      ),
    );
  }
  if (layer.id == 'rewards-paper-chest' && view is _SceneViewport) {
    return view.rewards!.paper(painted);
  }
  return Positioned.fromRect(
    key: ValueKey('five-tab-layer-${layer.id}'),
    rect: view.layerRect(layer, r),
    child: painted,
  );
}

class _SourceCutout extends CustomClipper<Path> {
  const _SourceCutout(this.source);
  final Rect source;

  @override
  Path getClip(Size size) => Path()
    ..fillType = ui.PathFillType.evenOdd
    ..addRect(Offset.zero & size)
    ..addRect(
      Rect.fromLTRB(
        source.left * size.width / 540,
        source.top * size.height / 1080,
        source.right * size.width / 540,
        source.bottom * size.height / 1080,
      ),
    );

  @override
  bool shouldReclip(_SourceCutout oldClipper) => oldClipper.source != source;
}

Widget _layerText(_Layer l, String text, double scale) {
  final d = l.data;
  final f = d['fontFamily']?.toString() ?? '';
  final family = f.startsWith('Five')
      ? f
      : switch (f) {
          'KoPub Batang' => 'MaruBuri',
          'Georgia' => 'Lora',
          'Arial' => 'Roboto',
          _ => 'FiveQuest',
        };
  final weight = d['fontWeight'];
  return _inscription(
    text,
    family,
    (d['fontSize'] as num?)?.toDouble() ?? 22,
    _colour(d['color'] as String?, const Color(0xff3d2c19)),
    scale,
    bold: weight == 'bold' || (weight is num && weight >= 600),
    left: d['align'] == 'left',
    lines: text.contains('\n') ? 2 : 1,
  );
}

Widget _inscription(
  String text,
  String font,
  double size,
  Color color,
  double scale, {
  int lines = 1,
  bool bold = false,
  bool left = false,
}) {
  final alignment = left ? Alignment.centerLeft : Alignment.center;
  return LayoutBuilder(
    builder: (context, c) {
      final style = TextStyle(
        fontFamily: font,
        fontFamilyFallback: const ['MaruBuri', 'NotoSansKR'],
        fontSize: size * scale,
        height: 1.04,
        color: color,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        decoration: TextDecoration.none,
      );
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: lines > 1 ? c.maxWidth : double.infinity,
          ),
          child: Text(
            text,
            style: style,
            textScaler: TextScaler.noScaling,
            maxLines: lines,
            textAlign: left ? TextAlign.left : TextAlign.center,
          ),
        ),
      );
    },
  );
}

Widget _surface(_Layer l, double scale) {
  final d = l.data;
  final corners = d['radius'];
  Radius corner(num v) => Radius.circular(v * scale);
  final radius = corners is List
      ? BorderRadius.only(
          topLeft: corner(corners[0]),
          topRight: corner(corners[1]),
          bottomRight: corner(corners[2]),
          bottomLeft: corner(corners[3]),
        )
      : BorderRadius.all(corner(corners is num ? corners : 0));
  final stops = d['gradient'];
  return DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: radius,
      color: stops is List ? null : _colour(d['fill'] as String?),
      gradient: stops is List
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: stops.map((x) => _colour(x as String)).toList(),
            )
          : null,
      border: d['stroke'] != null
          ? Border.all(
              color: _colour(d['stroke'] as String),
              width: ((d['strokeWidth'] as num?) ?? 1) * scale,
            )
          : null,
    ),
  );
}

class _ShutterClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..moveTo(.440678 * s.width, .131026 * s.height)
    ..lineTo(.341526 * s.width, .584673 * s.height)
    ..lineTo(.610170 * s.width, .631644 * s.height)
    ..lineTo(.710169 * s.width, .168109 * s.height)
    ..close();
  @override
  bool shouldReclip(_ShutterClipper old) => false;
}
