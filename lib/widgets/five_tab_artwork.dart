import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../features/hanok_building/hanok_building_line.dart';
import 'quest_lettering.dart';
import 'sori/pressable.dart';
import 'sori/tokens.dart';

import 'sori/intro_tokens.dart';

import 'package:flutter/services.dart';

import 'sori/approved_chrome_assets.dart';
import 'sori/profile_hopae.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/learner_level.dart';

part 'five_tab_scene.dart';
part 'five_tab_illustration_contour.dart';
part 'five_tab_touch_layout.dart';
part 'five_tab_rewards_layout.dart';
part 'five_tab_layers.dart';
part 'five_tab_controls.dart';
part 'five_tab_detail.dart';
part 'five_tab_levels.dart';

const _fiveTabHeading = 'FiveHeading';

/// Native, independently positioned artwork for the five primary destinations.
/// The shell owns progress, profile data and navigation to learning activities.
class FiveTabArtwork extends StatefulWidget {
  const FiveTabArtwork({
    super.key,
    required this.tabIndex,
    required this.onTabSelected,
    required this.onAction,
    this.values = const {},
    this.continueKey,
    this.onReady,
    this.hanokHome,
  }) : assert(tabIndex >= 0 && tabIndex < 5);

  final int tabIndex;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<String> onAction;
  final Map<String, String> values;
  final Key? continueKey;
  final VoidCallback? onReady;

  /// Live content for "Mein Hanok". It takes the place of the painted estate;
  /// header, section titles and navigation stay as they are.
  final Widget? hanokHome;

  @override
  State<FiveTabArtwork> createState() => _FiveTabArtworkState();
}

class _FiveTabArtworkState extends State<FiveTabArtwork>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const _backdrop = Color(0xff09382d);
  late final _motion = AnimationController(vsync: this);
  late final _opacity = AnimationController(vsync: this);
  final _navigationFocus = List.generate(
    5,
    (i) => FocusNode(debugLabel: 'five tab $i'),
  );
  final _cuedTabs = <int>{};
  final _levelFocus = FocusNode(debugLabel: 'Current level');
  final _levelGroup = Object();
  Future<_ArtLibrary>? _loading;
  _ArtLibrary? _library;
  _Zone? _active;
  Timer? _titleHold;
  Timer? _poseHold;
  Timer? _entryCue;
  Timer? _delayedOpen;
  bool _bookSecond = false;
  bool _gamesSecond = false;
  String _hanok = 'hanok';
  bool _reduce = false;
  bool _visible = true;
  bool _resumed = true;
  bool _showTitle = false;
  bool _fixedPose = false;
  bool _levelOpen = false;
  String? _readyPage;
  double? _bookDrag;
  int _epoch = 0;

  String get _page => switch (widget.tabIndex) {
    0 => 'heute',
    1 => _bookSecond ? 'lernen-2' : 'lernen-1',
    2 => _gamesSecond ? 'spiele-2' : 'spiele-1',
    3 => _hanok,
    _ => 'belohnungen',
  };

  /// Free green areas on Today: beside the heading, right above the lesson
  /// card, or the wider one above the navigation for small phones and larger
  /// text.
  static const _hanokLineBesideHeading = Rect.fromLTRB(214, 84, 526, 171);
  static const _hanokLineAboveRail = Rect.fromLTRB(22, 906, 518, 983);

  /// Below this (landscape phones) neither area can hold readable text.
  static const _minHanokLineScale = .45;

  Rect _hanokLineRect(BuildContext context, _ArtViewport view, String line) {
    final beside = view.project(_hanokLineBesideHeading);
    return HanokBuildingArtworkLine.fits(context, line, beside.size)
        ? beside
        : view.project(_hanokLineAboveRail);
  }

  String? get _hanokLine {
    final line = widget.values['hanokLine'] ?? '';
    return widget.tabIndex == 0 && line.isNotEmpty ? line : null;
  }

  bool get _hasInnerPage =>
      widget.tabIndex == 2 && _gamesSecond ||
      widget.tabIndex == 3 && _hanok != 'hanok' ||
      widget.tabIndex == 1 && _bookSecond;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final state = WidgetsBinding.instance.lifecycleState;
    _resumed = state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    final future = _ArtLibrary.load(bundle);
    if (future != _loading) {
      _loading = future;
      _library = _ArtLibrary._ready[bundle];
      future.then((library) {
        if (!mounted || _loading != future) return;
        setState(() => _library = library);
        _scheduleCue();
      });
    }
    final reduce = MediaQuery.disableAnimationsOf(context);
    final visible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (reduce != _reduce || visible != _visible) {
      _reduce = reduce;
      _visible = visible;
      _stop();
      _scheduleCue();
    }
  }

  @override
  void didUpdateWidget(FiveTabArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabIndex == widget.tabIndex) return;
    _gamesSecond = false;
    _levelOpen = false;
    _stop();
    _scheduleCue();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    if (!_resumed) {
      setState(_stop);
    } else {
      _scheduleCue();
    }
  }

  void _stop() {
    _epoch++;
    _entryCue?.cancel();
    _titleHold?.cancel();
    _poseHold?.cancel();
    _delayedOpen?.cancel();
    _motion.stop();
    _opacity.stop();
    _active = null;
    _showTitle = false;
    _fixedPose = false;
  }

  void _scheduleCue() {
    if (_library == null ||
        !_visible ||
        !_resumed ||
        _reduce ||
        _cuedTabs.contains(widget.tabIndex)) {
      return;
    }
    final id = switch (widget.tabIndex) {
      0 when (widget.values['unitNumber'] ?? '').isNotEmpty => 'bookmark',
      2 => 'dailyChallenge',
      4 when (int.tryParse(widget.values['wordChainWins'] ?? '') ?? 0) > 0 =>
        'knot',
      _ => null,
    };
    if (id == null) return;
    _entryCue?.cancel();
    final tab = widget.tabIndex;
    _entryCue = Timer(const Duration(milliseconds: 700), () {
      if (!mounted ||
          _active != null ||
          tab != widget.tabIndex ||
          !_visible ||
          !_resumed) {
        return;
      }
      _cuedTabs.add(tab);
      final zone =
          _library!.scenes[_page]!.actions
              .where((z) => z.id == id)
              .firstOrNull ??
          _Zone({
            'id': id,
            'rect': [0, 0, 0, 0],
            'name': id,
          });
      _preview(zone, reveal: false);
    });
  }

  void _preview(_Zone zone, {bool keyboard = false, bool reveal = true}) {
    if (!_visible ||
        !_resumed ||
        zone.tab != null ||
        _delayedOpen?.isActive == true) {
      return;
    }
    final lib = _library!;
    _stop();
    final epoch = _epoch;
    _active = zone;
    _fixedPose = _reduce || keyboard;
    _showTitle = reveal && zone.data['titleRect'] is List;
    final data = lib.motion[zone.id] as _Json?;
    _motion.duration = Duration(
      milliseconds: (data?['duration'] as int?) ?? 1250,
    );
    _motion.value = _fixedPose
        ? ((data?['peak'] as num?)?.toDouble() ?? .35)
        : 0;
    if (!_fixedPose) _motion.forward();
    if (_fixedPose && !keyboard) {
      _poseHold = Timer(const Duration(milliseconds: 950), () {
        if (!mounted || _epoch != epoch) return;
        setState(() {
          _fixedPose = false;
          _motion.value = 1;
        });
      });
    }
    if (_showTitle) {
      _opacity.value = _fixedPose ? 1 : 0;
      if (!_fixedPose) {
        _opacity.animateTo(
          1,
          duration: const Duration(milliseconds: 160),
          curve: const Cubic(.16, 1, .3, 1),
        );
      }
      if (!keyboard) {
        _titleHold = Timer(Duration(milliseconds: _reduce ? 1100 : 1260), () {
          if (!mounted || _epoch != epoch) return;
          if (_reduce) {
            setState(() => _showTitle = false);
          } else {
            _opacity.animateTo(
              0,
              duration: const Duration(milliseconds: 240),
              curve: const Cubic(.4, 0, .7, 1),
            );
          }
        });
      }
    }
    setState(() {});
  }

  void _cancel([_Zone? zone]) {
    if (zone != null && _active?.id != zone.id) return;
    if (_active != null ||
        _entryCue?.isActive == true ||
        _delayedOpen?.isActive == true) {
      setState(_stop);
    }
  }

  void _inner(String page) {
    setState(() {
      _stop();
      _levelOpen = false;
      if (page.startsWith('lernen')) _bookSecond = page == 'lernen-2';
      if (page.startsWith('spiele')) _gamesSecond = page == 'spiele-2';
      if (page.startsWith('hanok')) _hanok = page;
    });
  }

  void _back() {
    if (_levelOpen) {
      _closeLevels(true);
      return;
    }
    _inner(switch (widget.tabIndex) {
      1 => 'lernen-1',
      2 => 'spiele-1',
      _ => 'hanok',
    });
  }

  void _activate(_Zone zone, {bool keyboard = false}) {
    if (!_visible || !_resumed) return;
    if (zone.id == 'level') {
      if ((_library?.levelInk.length ?? 0) < _levels.length) {
        widget.onAction(zone.id);
        return;
      }
      if (_levelOpen) {
        _closeLevels(keyboard);
      } else {
        setState(() {
          _stop();
          _levelOpen = true;
        });
      }
      return;
    }
    if (_levelOpen) _closeLevels(false);
    if (zone.tab case final tab?) {
      setState(_stop);
      if (widget.tabIndex == tab && _hasInnerPage) _back();
      widget.onTabSelected(tab);
      return;
    }
    switch (zone.id) {
      case 'nextBook':
        _inner('lernen-2');
        return;
      case 'previousBook':
        _inner('lernen-1');
        return;
      case 'gameBack':
        _inner('spiele-1');
        return;
      case 'sectionMeinHanok':
        _inner('hanok');
        return;
      case 'sectionGye':
        _inner('hanok-gye');
        return;
      case 'sectionDancheong':
        _inner('hanok-dancheong');
        return;
      case 'lantern':
      case 'chime':
      case 'knot':
      case 'openAmount':
      case 'creditedAmount':
        if (_active?.id != zone.id) _preview(zone, keyboard: keyboard);
        return;
      case 'ownWords':
      case 'room':
        if (_delayedOpen?.isActive == true) return;
        void open() {
          if (zone.id == 'ownWords') {
            _inner('spiele-2');
          } else {
            setState(_stop);
            widget.onAction(zone.id);
          }
        }
        if (_reduce || keyboard) {
          open();
        } else {
          if (_active?.id != zone.id) _preview(zone);
          final elapsed = _motion.lastElapsedDuration?.inMilliseconds ?? 0;
          final target = zone.id == 'room' ? 760 : 680;
          _delayedOpen = Timer(
            Duration(milliseconds: math.max(0, target - elapsed)),
            open,
          );
        }
        return;
    }
    setState(_stop);
    widget.onAction(zone.id);
  }

  void _closeLevels(bool returnFocus) {
    if (!mounted || !_levelOpen) return;
    setState(() => _levelOpen = false);
    if (returnFocus) _levelFocus.requestFocus();
  }

  Widget _levelChoices(_ArtLibrary library, double scale, {double? inkY}) =>
      _LevelChoices(
        library: library,
        level: _selectedLevel(widget.values),
        scale: scale,
        inkY: inkY,
        group: _levelGroup,
        onDismiss: _closeLevels,
        onSelect: (code) {
          _closeLevels(true);
          widget.onAction('level:$code');
        },
      );

  @override
  Widget build(BuildContext context) {
    final library = _library;
    final home = _page == 'hanok' ? widget.hanokHome : null;
    final painted = library?.scenes[_page];
    final scene = home == null ? painted : painted?.withoutEstate;
    if (library == null || scene == null) {
      return const ColoredBox(color: _backdrop, child: SizedBox.expand());
    }
    final english = Localizations.localeOf(context).languageCode == 'en';
    if (_readyPage != _page) {
      final page = _readyPage = _page;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _page == page) widget.onReady?.call();
      });
    }
    final large = MediaQuery.textScalerOf(context).scale(16) >= 24;
    return PopScope(
      canPop: !_hasInnerPage && !_levelOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && (_hasInnerPage || _levelOpen)) _back();
      },
      child: ColoredBox(
        color: _backdrop,
        child: _FiveTabSafeSurface(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final name = widget.values['profileName']?.trim() ?? '';
              final view = _SceneViewport(
                constraints.biggest,
                scene,
                english: english,
                hopaeSize: name.isEmpty
                    ? null
                    : HopaeSize.forName(name, Directionality.of(context)),
              );
              final menu = _levelOpen ? view.levelMenu(widget.tabIndex) : null;
              final canTurn = !large && !_levelOpen && widget.tabIndex == 1;
              return Center(
                child: SizedBox.fromSize(
                  size: view.size,
                  child: GestureDetector(
                    onHorizontalDragStart: canTurn
                        ? (details) {
                            final y = details.localPosition.dy;
                            _bookDrag =
                                y >= .17 * view.size.height &&
                                    y < .9 * view.size.height
                                ? 0
                                : null;
                          }
                        : null,
                    onHorizontalDragUpdate: canTurn
                        ? (details) {
                            if (_bookDrag != null) {
                              _bookDrag = _bookDrag! + details.delta.dx;
                            }
                          }
                        : null,
                    onHorizontalDragEnd: canTurn
                        ? (details) {
                            final distance = _bookDrag;
                            _bookDrag = null;
                            if (distance == null || distance.abs() < 32) return;
                            if (!_bookSecond && distance < 0) {
                              _inner('lernen-2');
                            }
                            if (_bookSecond && distance > 0) _inner('lernen-1');
                          }
                        : null,
                    onHorizontalDragCancel: canTurn
                        ? () => _bookDrag = null
                        : null,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        if (!large) ...[
                          Positioned.fill(
                            child: IgnorePointer(
                              child: RepaintBoundary(
                                key: ValueKey(_page),
                                child: AnimatedBuilder(
                                  animation: Listenable.merge([
                                    _motion,
                                    _opacity,
                                  ]),
                                  builder: (context, _) => _FiveTabPaint(
                                    library: library,
                                    scene: scene,
                                    view: view,
                                    values: widget.values,
                                    english: english,
                                    active: _active,
                                    t: _motion.value,
                                    fixed: _fixedPose,
                                    titleOpacity: _showTitle
                                        ? _opacity.value
                                        : 0,
                                    page: _page,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (home != null)
                            Positioned(
                              key: const ValueKey('five-tab-hanok-home'),
                              left: 0,
                              right: 0,
                              top: view.hanokHomeTop,
                              bottom: view.railHeight,
                              child: home,
                            ),
                          for (final zone in scene.actions)
                            if (menu == null ||
                                !view.target(zone).overlaps(menu))
                              _control(zone, view, library, english),
                          if (_hanokLine case final line?
                              when view.scale >= _minHanokLineScale)
                            Positioned.fromRect(
                              key: const ValueKey('five-tab-hanok-line'),
                              rect: _hanokLineRect(context, view, line),
                              child: IgnorePointer(
                                child: HanokBuildingArtworkLine(line),
                              ),
                            ),
                          if (view.roomSign case final Rect sign)
                            _control(
                              scene.actions.firstWhere((z) => z.id == 'room'),
                              view,
                              library,
                              english,
                              roomSign: sign,
                            ),
                          if (menu != null)
                            Positioned.fromRect(
                              key: const ValueKey('five-tab-level-menu'),
                              rect: menu,
                              child: _levelChoices(
                                library,
                                view.scale,
                                inkY: view.levelInkY - menu.top,
                              ),
                            ),
                        ] else ...[
                          Positioned.fill(
                            bottom: view.railHeight,
                            child: _accessible(scene, library, english, home),
                          ),
                          for (final layer in scene.layers.where(
                            (l) => l.id.startsWith('nav-'),
                          ))
                            _placeLayer(layer, view, library, english: english),
                          for (final zone in scene.actions.where(
                            (z) => z.tab != null,
                          ))
                            _control(zone, view, library, english),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _description(_Zone z, _ArtLibrary library, bool english) {
    final t = AppL10n.of(context);
    final values = widget.values;
    final gyeMember = (int.tryParse(values['gyeCount'] ?? '') ?? 0) > 0;
    final name = switch (z.id) {
      'chime' => t.decorNamePunggyeong,
      'collection' when english => t.fiveTabsCollectionChest,
      'gye' when gyeMember => t.fiveTabsOpenGroup,
      _ => library.label(z, english),
    };
    final stage = int.tryParse(
      values[z.id == 'room' ? 'ownedSarangchaeStage' : 'ownedB2Stage'] ?? '',
    );
    final state = switch (z.id) {
      'profile' => values['profileName']?.trim(),
      'coins' => values['coins'],
      'previous' => values['previous'],
      'continue' => values['unitTitle'],
      'gye' => values['gyeName'],
      'level' => _selectedLevel(values),
      'dailyQuests' when values['dailyDone'] != null =>
        "${values['dailyDone']}/3",
      'knot' when values['wordChainWins'] != null =>
        '${values['wordChainWins']}/${values['wordChainTarget'] ?? '10'}',
      'chime' => _windState(values)?.label(t),
      'room' || 'hanok' when stage != null && stage > 0 =>
        t.fiveTabsConstructionStage(stage),
      'creditedAmount' || 'openAmount' => switch (values[z.id ==
              'creditedAmount'
          ? 'firstUnitCredited'
          : 'secondUnitCredited']) {
        'true' => t.fiveTabsCredited,
        'false' => t.fiveTabsStillOpen,
        _ => null,
      },
      _ => null,
    };
    return state == null || state.trim().isEmpty ? name : '$name · $state';
  }

  Widget _control(
    _Zone z,
    _ArtViewport view,
    _ArtLibrary lib,
    bool english, {
    Rect? roomSign,
  }) {
    final tab = z.tab;
    final targetKey = ValueKey(
      roomSign != null
          ? 'five-tab-action-roomSign'
          : tab == null
          ? 'five-tab-action-${z.id}'
          : 'five-tab-nav-$tab',
    );
    final button = _ArtworkButton(
      key: targetKey,
      label: _description(z, lib, english),
      selected: tab == null ? null : tab == widget.tabIndex,
      focusNode: z.id == 'level'
          ? _levelFocus
          : tab == null
          ? null
          : _navigationFocus[tab],
      onPreview: (key) => _preview(z, keyboard: key),
      onBlur: () => _cancel(z),
      onActivate: (key) => _activate(z, keyboard: key),
      onNavigate: tab == null
          ? null
          : (direction) {
              final next = (tab + direction + 5) % 5;
              _cancel();
              widget.onTabSelected(next);
              _navigationFocus[next].requestFocus();
            },
    );
    return Positioned.fromRect(
      rect: roomSign ?? view.target(z),
      child: roomSign != null
          ? ExcludeFocus(child: ExcludeSemantics(child: button))
          : widget.tabIndex == 0 &&
                z.id == 'continue' &&
                widget.continueKey != null
          ? KeyedSubtree(key: widget.continueKey, child: button)
          : z.id == 'level'
          ? TapRegion(groupId: _levelGroup, child: button)
          : button,
    );
  }

  Widget _accessible(
    _Scene scene,
    _ArtLibrary lib,
    bool english,
    Widget? home,
  ) {
    final heading = lib.labels['nav-${widget.tabIndex}']![english ? 1 : 0];
    return ColoredBox(
      color: const Color(0xfff8e6c6),
      child: ListView(
        key: PageStorageKey('five-tab-readable-$_page'),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        children: [
          Semantics(
            header: true,
            child: Text(
              heading,
              style: const TextStyle(
                fontFamily: _fiveTabHeading,
                fontSize: 24,
                color: Color(0xff2e3125),
              ),
            ),
          ),
          if (home != null)
            Padding(
              key: const ValueKey('five-tab-hanok-home'),
              padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
              child: home,
            ),
          for (final zone in scene.actions.where((z) => z.tab == null)) ...[
            Padding(
              key: widget.tabIndex == 0 && zone.id == 'continue'
                  ? widget.continueKey
                  : null,
              padding: const EdgeInsets.symmetric(vertical: Spacing.micro),
              child: TapRegion(
                groupId: zone.id == 'level' ? _levelGroup : null,
                child: SoriPressable(
                  focusNode: zone.id == 'level' ? _levelFocus : null,
                  key: ValueKey('five-tab-action-${zone.id}'),
                  onTap: () => _activate(zone, keyboard: true),
                  child: Semantics(
                    button: true,
                    label: _description(zone, lib, english),
                    onTap: () => _activate(zone, keyboard: true),
                    excludeSemantics: true,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xff164936)),
                        borderRadius: BorderRadius.circular(SoriRadius.sm),
                      ),
                      child: widget.tabIndex == 4
                          ? QuestInkText(
                              _description(zone, lib, english),
                              size: 16,
                            )
                          : Text(_description(zone, lib, english)),
                    ),
                  ),
                ),
              ),
            ),
            if (zone.id == 'continue')
              if (_hanokLine case final line?)
                Padding(
                  key: const ValueKey('five-tab-hanok-line'),
                  padding: const EdgeInsets.all(8),
                  child: Text(line),
                ),
            if (zone.id == 'level' && _levelOpen)
              SizedBox(height: 60, child: _levelChoices(lib, 1)),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    _motion.dispose();
    _opacity.dispose();
    _levelFocus.dispose();
    for (final node in _navigationFocus) {
      node.dispose();
    }
    super.dispose();
  }
}
