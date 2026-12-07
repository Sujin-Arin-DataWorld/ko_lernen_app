part of 'course_globe_screen.dart';

class _GlobeLayout extends StatelessWidget {
  const _GlobeLayout({required this.owner, required this.coins});
  final _CourseGlobeScreenState owner;
  final int? coins;
  static const _green = Color(0xff264937), _ink = Color(0xff51361f);
  static const _cream = Color(0xfff1deae);
  CourseGlobeTrackball get ball => owner._ball!;
  _GlobeAtlas get atlas => owner._atlas!;

  Widget _raw(String name) => Image.asset(
    '$courseGlobeAssets/$name',
    fit: BoxFit.fill,
    excludeFromSemantics: true,
  );

  Widget _place(double x, double y, double w, double h, Widget child) =>
      Positioned(left: x, top: y, width: w, height: h, child: child);

  Widget _art(String key) => LayoutBuilder(
    builder: (_, box) {
      final o = atlas.optics[key]!;
      final s = math.min(
        box.maxWidth / (o[4] - o[2]),
        box.maxHeight / (o[5] - o[3]),
      );
      final x = (box.maxWidth - s * (o[4] - o[2])) / 2 - o[2] * s;
      final y = (box.maxHeight - s * (o[5] - o[3])) / 2 - o[3] * s;
      final shared =
          key.startsWith('word-lernen-level-') ||
          key.startsWith('level-suffix-');
      final image = shared
          ? Image.asset(
              'assets/five_tabs/art/$key.webp',
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            )
          : _raw('$key.webp');
      return Stack(
        clipBehavior: Clip.none,
        children: [_place(x, y, o[0] * s, o[1] * s, image)],
      );
    },
  );

  Widget _number(String digits, double height, double gap) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        for (final digit in digits.split(''))
          SizedBox(
            width: height * _digitAspect(digit),
            height: height,
            child: _art('digit-$digit'),
          ),
      ],
    ),
  );
  double _digitAspect(String digit) {
    final o = atlas.optics['digit-$digit']!;
    return (o[4] - o[2]) / (o[5] - o[3]);
  }

  Widget _text(String title, double fontSize, {Color color = _ink}) =>
      LayoutBuilder(
        builder: (context, box) => FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: box.maxWidth.isFinite ? box.maxWidth : null,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: fontSize,
                fontFamily: IntroFonts.brand,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );

  Widget _press(
    String key,
    String label,
    VoidCallback? onTap, {
    bool selected = false,
  }) => Semantics(
    label: label,
    button: true,
    enabled: onTap != null,
    selected: selected ? true : null,
    child: Material(
      type: MaterialType.transparency,
      child: SoriPressable(
        key: ValueKey('globe-$key'),
        onTap: onTap,
        child: const SizedBox.expand(),
      ),
    ),
  );

  Widget _instrument(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = Size(box.maxWidth, box.maxHeight);
      final current = owner._unit.title.pick(owner._lang);
      final units = owner._level!.units;
      final next = ball.index < units.length - 1 ? ball.index + 1 : null;
      final previous = ball.index > 0 ? ball.index - 1 : null;
      final sphere = Stack(
        fit: StackFit.expand,
        children: [
          _raw('studio.png'),
          RepaintBoundary(
            child: CourseGlobeSphere(
              orientation: ball.orientation,
              focus: ball.focus,
            ),
          ),
          _raw('brass.png'),
        ],
      );
      Widget fade(
        Widget child,
        Alignment start,
        Alignment end,
        List<double> stops,
      ) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => LinearGradient(
          begin: start,
          end: end,
          stops: stops,
          colors: const [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
        ).createShader(r),
        child: child,
      );
      return Semantics(
        label: AppL10n.of(context).pathTitle,
        value: current,
        increasedValue: next == null
            ? null
            : units[next].title.pick(owner._lang),
        decreasedValue: previous == null
            ? null
            : units[previous].title.pick(owner._lang),
        onIncrease: next == null ? null : () => owner._selectUnit(next),
        onDecrease: previous == null ? null : () => owner._selectUnit(previous),
        child: Focus(
          focusNode: owner._instrumentFocus,
          onKeyEvent: (_, event) {
            if (event is KeyUpEvent) return KeyEventResult.ignored;
            final key = event.logicalKey;
            final to =
                key == LogicalKeyboardKey.arrowRight ||
                    key == LogicalKeyboardKey.arrowUp
                ? next
                : key == LogicalKeyboardKey.arrowLeft ||
                      key == LogicalKeyboardKey.arrowDown
                ? previous
                : key == LogicalKeyboardKey.home
                ? 0
                : key == LogicalKeyboardKey.end
                ? units.length - 1
                : null;
            if (to == null) return KeyEventResult.ignored;
            owner._selectUnit(to);
            return KeyEventResult.handled;
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: Listener(
              key: const ValueKey('globe-instrument'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (e.buttons != 1) return;
                owner._instrumentFocus.requestFocus();
                ball.begin(e.pointer, e.localPosition, size);
              },
              onPointerMove: (e) =>
                  owner._moveGlobe(e.pointer, e.localPosition, size),
              onPointerUp: (e) {
                owner._moveGlobe(e.pointer, e.localPosition, size);
                ball.end(e.pointer);
              },
              onPointerCancel: (e) => ball.end(e.pointer),
              child: ExcludeSemantics(
                child: fade(
                  fade(sphere, Alignment.centerLeft, Alignment.centerRight, [
                    0,
                    .08,
                    .92,
                    1,
                  ]),
                  Alignment.topCenter,
                  Alignment.bottomCenter,
                  [0, .08, .94, 1],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _cardHeader(
    BuildContext context,
    CourseStudyUnit unit, {
    bool hero = false,
  }) {
    final n = atlas.artNumber(unit.id);
    if (owner._lang == 'de' && n != null) {
      final key = hero && atlas.optics.containsKey('hero-$n')
          ? 'hero-$n'
          : 'label-$n';
      return _art(key);
    }
    return _text(unit.title.pick(owner._lang), hero ? 31 : 22);
  }

  String _excerpt(CourseStudyUnit unit) => unit.lesson
      .pick(owner._lang)
      .split('\n')
      .firstWhere((s) => s.trim().isNotEmpty, orElse: () => '');

  Widget _cardPicture(CourseStudyUnit unit, {bool hero = false}) {
    final number = atlas.artNumber(unit.id);
    if (number != null) return _art('picture-$number');
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hero ? 22 : 6),
      child: _text(_excerpt(unit), hero ? 25 : 17, color: _green),
    );
  }

  Widget _index(BuildContext context) {
    final level = owner._level!;
    return GridView.builder(
      key: const PageStorageKey('globe-index'),
      padding: EdgeInsets.zero,
      itemCount: level.units.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 23.47,
        mainAxisExtent: 151.77,
      ),
      itemBuilder: (_, i) {
        final unit = level.units[i];
        final current = i == ball.index;
        final number = atlas.artNumber(unit.id);
        Widget placedArt(String name) {
          final r = atlas.indexPlacements[name]!;
          return _place(r[0], r[1], r[2], r[3], _raw('$name.webp'));
        }

        return Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            if (i < level.units.length - 2)
              const Align(
                alignment: Alignment.bottomCenter,
                child: Divider(
                  height: 1.4,
                  thickness: 1.4,
                  color: Color(0x3aa87b42),
                ),
              ),
            if (number != null)
              placedArt('picture-$number')
            else
              _place(1.38, 2.77, 220.25, 75.70, _cardPicture(unit)),
            if (number != null && owner._lang == 'de')
              placedArt('label-$number')
            else
              _place(1.38, 78.47, 220.25, 64.30, _cardHeader(context, unit)),
            if (current)
              _place(
                89.20,
                144.8,
                44.6,
                4.15,
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: _green,
                    borderRadius: BorderRadius.circular(SoriRadius.micro),
                  ),
                ),
              ),
            if (owner._progress!.studied(unit.id))
              const Positioned(
                right: 3,
                top: 2,
                child: Icon(Icons.check_circle, color: _green, size: 22),
              ),
            _press(
              'index-${unit.id}',
              unit.title.pick(owner._lang),
              () => owner._selectUnit(i),
              selected: current,
            ),
          ],
        );
      },
    );
  }

  List<Widget> _navigation(BuildContext context) {
    final t = AppL10n.of(context);
    final labels = [
      t.soriStageNavToday,
      t.soriStageNavLearn,
      t.soriStageNavGames,
      t.soriStageNavHanok,
      t.soriStageNavRewards,
    ];
    const icons = [
      Rect.fromLTWH(30, 999, 48, 56),
      Rect.fromLTWH(129, 1008, 66, 48),
      Rect.fromLTWH(238, 1001, 64, 61),
      Rect.fromLTWH(345, 999, 66, 56),
      Rect.fromLTWH(457, 1001, 59, 52),
    ];
    return [
      _place(
        0,
        987,
        540,
        93,
        const DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(9.7)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xfff8e0bc), Color(0xfffbe6c7), Color(0xfff7dfb9)],
            ),
          ),
        ),
      ),
      for (var i = 0; i < 5; i++)
        Positioned.fromRect(
          rect: icons[i],
          child: Image.asset(
            'assets/five_tabs/art/nav-symbol-$i.webp',
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
      _place(
        136,
        1062,
        52,
        5,
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xff39765b),
            borderRadius: BorderRadius.circular(SoriRadius.micro),
          ),
        ),
      ),
      for (var i = 0; i < 5; i++)
        _place(
          i * 108,
          987,
          108,
          93,
          _press(
            'nav-$i',
            labels[i],
            () => Navigator.pop(context, i),
            selected: i == 1,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, size) {
        if (MediaQuery.textScalerOf(context).scale(16) > 20 ||
            size.maxWidth < SoriBreakpoints.narrowPhone ||
            size.maxHeight < 540) {
          return _accessibleLayout(context);
        }
        final t = AppL10n.of(context);
        final unit = owner._unit;
        final level = owner._level!;
        final n = (ball.index + 1).toString().padLeft(2, '0');
        final de = owner._lang == 'de';
        final scale = math.min(size.maxWidth / 540, size.maxHeight / 1080);
        final hit = math.max(66.462, 48 / scale);
        return Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 540,
              height: 1080,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/five_tabs/art/shared-background.webp',
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                  ),
                  _place(11.207, 7.139, 56.964, 52.010, _raw('back.webp')),
                  _place(
                    350.308,
                    12.462,
                    106.615,
                    37.385,
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xff123e32),
                        border: Border.all(
                          color: const Color(0xffad8b4e),
                          width: 1.38,
                        ),
                        borderRadius: BorderRadius.circular(SoriRadius.xl),
                      ),
                    ),
                  ),
                  _place(358.377, 14.409, 33.837, 33.837, _raw('coin.webp')),
                  _place(
                    394.615,
                    18.692,
                    52.615,
                    24.923,
                    coins == null
                        ? const Center(
                            child: SizedBox(
                              width: 14,
                              height: 2,
                              child: ColoredBox(color: _cream),
                            ),
                          )
                        : _number('$coins', 24.923, 1.385),
                  ),
                  _place(477.736, 10.017, 41.43, 41.43, _raw('gear.webp')),
                  if (de)
                    _place(
                      5.214,
                      36.541,
                      288.173,
                      95.906,
                      _raw('lernpfad.webp'),
                    )
                  else
                    _place(
                      24,
                      52,
                      245,
                      65,
                      _text(t.pathTitle, 47, color: _cream),
                    ),
                  if (level.id == 'L01') ...[
                    _place(420.339, 65.791, 67.76, 45.195, _raw('level.webp')),
                    _place(482.236, 77.82, 33.404, 33.404, _raw('suffix.webp')),
                  ] else if (level.id != 'L00') ...[
                    _place(
                      425.08,
                      70.73,
                      59.53,
                      35.9,
                      _art(
                        'word-lernen-level-${_bandName(level.id).toLowerCase()}',
                      ),
                    ),
                    _place(
                      486.01,
                      81.11,
                      26.29,
                      27.58,
                      _art(
                        'level-suffix-${int.parse(level.id.substring(1)).isOdd ? 1 : 2}',
                      ),
                    ),
                  ] else
                    _place(
                      375,
                      63,
                      140,
                      51,
                      _text(_stageName(level, owner._lang), 32, color: _cream),
                    ),
                  _place(8.308, 120.526, 523.385, 843.166, _raw('paper.webp')),
                  if (owner._indexOpen)
                    _place(42.317, 183.743, 469.49, 758.86, _index(context))
                  else ...[
                    _place(
                      42.62,
                      141.274,
                      465.231,
                      465.231,
                      _instrument(context),
                    ),
                    _place(
                      36.087,
                      625.543,
                      76.716,
                      38.358,
                      _raw('bookmark.webp'),
                    ),
                    _place(50, 631.7, 48, 26.8, _number(n, 23.91, 2.77)),
                    _place(
                      115.36,
                      615.06,
                      339.17,
                      59.53,
                      _cardHeader(context, unit, hero: true),
                    ),
                    _place(
                      38.12,
                      682.35,
                      477.887,
                      250.60,
                      _cardPicture(unit, hero: true),
                    ),
                    _place(
                      38.12,
                      612.09,
                      477.887,
                      274,
                      _press(
                        'open-unit',
                        unit.title.pick(owner._lang),
                        owner._openUnit,
                      ),
                    ),
                    for (var i = 0; i < 2; i++)
                      _place(
                        i == 0 ? 396.476 : 461.423,
                        i == 0 ? 898.615 : 898.745,
                        47.466,
                        43.356,
                        Opacity(
                          opacity:
                              (i == 0 && ball.index == 0) ||
                                  (i == 1 &&
                                      ball.index == level.units.length - 1)
                              ? .23
                              : 1,
                          child: RotatedBox(
                            quarterTurns: i * 2,
                            child: ColorFiltered(
                              colorFilter: const ColorFilter.mode(
                                Color(0xff7a7a7a),
                                BlendMode.modulate,
                              ),
                              child: _raw('back.webp'),
                            ),
                          ),
                        ),
                      ),
                    _place(
                      519.145 - 2 * hit,
                      920.358 - hit / 2,
                      hit,
                      hit,
                      _press(
                        'previous',
                        t.btnPrev,
                        ball.index > 0
                            ? () => owner._selectUnit(ball.index - 1)
                            : null,
                      ),
                    ),
                    _place(
                      519.145 - hit,
                      920.358 - hit / 2,
                      hit,
                      hit,
                      _press(
                        'next',
                        t.btnNext,
                        ball.index + 1 < level.units.length
                            ? () => owner._selectUnit(ball.index + 1)
                            : null,
                      ),
                    ),
                  ],
                  _place(
                    355.76,
                    101.703,
                    182.358,
                    65.034,
                    _raw('tab-material.webp'),
                  ),
                  if (de)
                    _place(
                      395.502,
                      116.35,
                      113.127,
                      37.709,
                      _raw('tab-text.webp'),
                    )
                  else
                    _place(
                      397,
                      117,
                      108,
                      40,
                      _text(t.wortpaketeTopics, 22, color: _cream),
                    ),
                  _place(
                    5.538,
                    0,
                    hit,
                    hit,
                    _press(
                      'back',
                      MaterialLocalizations.of(context).backButtonTooltip,
                      () {
                        if (owner._indexOpen) {
                          owner._toggleIndex();
                        } else {
                          Navigator.maybePop(context);
                        }
                      },
                    ),
                  ),
                  _place(
                    273,
                    63,
                    251,
                    hit,
                    _press('levels', t.courseStudyBrowse, owner._chooseStage),
                  ),
                  _place(
                    347,
                    0,
                    111,
                    hit,
                    _press(
                      'wallet',
                      coins == null
                          ? t.yeopjeonTitle
                          : '${t.yeopjeonTitle}, $coins',
                      owner._openWallet,
                    ),
                  ),
                  _place(
                    530 - hit,
                    0,
                    hit,
                    hit,
                    _press(
                      'settings',
                      t.settingsTitle,
                      () => Navigator.pushNamed(context, '/settings'),
                    ),
                  ),
                  _place(
                    366.685,
                    118,
                    162.238,
                    hit,
                    _press(
                      'topics',
                      t.clozeGroupAll,
                      owner._toggleIndex,
                      selected: owner._indexOpen,
                    ),
                  ),
                  ..._navigation(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _accessibleLayout(BuildContext context) {
    final t = AppL10n.of(context);
    final level = owner._level!;
    final unit = owner._unit;
    final labels = [
      t.soriStageNavToday,
      t.soriStageNavLearn,
      t.soriStageNavGames,
      t.soriStageNavHanok,
      t.soriStageNavRewards,
    ];
    return Material(
      color: const Color(0xfff7e1bc),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              key: ValueKey(
                owner._indexOpen
                    ? 'globe-accessible-index'
                    : 'globe-accessible-unit',
              ),
              padding: const EdgeInsets.all(12),
              children: [
                Row(
                  children: [
                    BackButton(
                      onPressed: () {
                        if (owner._indexOpen) {
                          owner._toggleIndex();
                        } else {
                          Navigator.maybePop(context);
                        }
                      },
                    ),
                    Expanded(
                      child: Text(
                        t.pathTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: t.yeopjeonTitle,
                      onPressed: owner._openWallet,
                      icon: const Icon(Icons.toll),
                    ),
                    IconButton(
                      tooltip: t.settingsTitle,
                      onPressed: () =>
                          Navigator.pushNamed(context, '/settings'),
                      icon: const Icon(Icons.settings),
                    ),
                  ],
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    TextButton(
                      key: const ValueKey('globe-levels'),
                      onPressed: owner._chooseStage,
                      child: Text(_stageName(level, owner._lang)),
                    ),
                    TextButton(
                      key: const ValueKey('globe-topics'),
                      onPressed: owner._toggleIndex,
                      child: Text(t.clozeGroupAll),
                    ),
                  ],
                ),
                if (owner._indexOpen)
                  for (final (i, u) in level.units.indexed)
                    ListTile(
                      key: ValueKey('globe-index-${u.id}'),
                      selected: i == ball.index,
                      title: Text(u.title.pick(owner._lang)),
                      onTap: () => owner._selectUnit(i),
                    )
                else ...[
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      unit.title.pick(owner._lang),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 350),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _instrument(context),
                      ),
                    ),
                  ),
                  if (atlas.artNumber(unit.id) != null)
                    SizedBox(height: 136, child: _cardPicture(unit))
                  else
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_excerpt(unit), textAlign: TextAlign.center),
                    ),
                  FilledButton(
                    key: const ValueKey('globe-open-unit'),
                    onPressed: owner._openUnit,
                    child: Text(
                      owner._progress!.currentUnitId == unit.id
                          ? t.courseStudyStartNext
                          : t.hangulCheckModePractice,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        key: const ValueKey('globe-previous'),
                        tooltip: t.btnPrev,
                        onPressed: ball.index > 0
                            ? () => owner._selectUnit(ball.index - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton(
                        key: const ValueKey('globe-next'),
                        tooltip: t.btnNext,
                        onPressed: ball.index + 1 < level.units.length
                            ? () => owner._selectUnit(ball.index + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < 5; i++)
                Expanded(
                  child: IconButton(
                    key: ValueKey('globe-nav-$i'),
                    tooltip: labels[i],
                    onPressed: () => Navigator.pop(context, i),
                    icon: Image.asset(
                      'assets/five_tabs/art/nav-symbol-$i.webp',
                      width: 32,
                      height: 32,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
