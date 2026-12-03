import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/storage_service.dart';
import 'intro_tokens.dart' show IntroFonts;
import 'level_seal_art.dart';

/// Frame 72 is the first frame with the stone outside the approved 60 fps shot.
const _exitTime = Duration(microseconds: 1183333);
const _visibleAfterExit = Duration(seconds: 1);
final _duration = _exitTime + _visibleAfterExit;

class LevelSealCelebration extends StatefulWidget {
  const LevelSealCelebration({
    super.key,
    required this.level,
    required this.allowFeedback,
  });
  final int level;
  final bool allowFeedback;

  @override
  State<LevelSealCelebration> createState() => _LevelSealCelebrationState();
}

class _LevelSealCelebrationState extends State<LevelSealCelebration>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _clock;
  LevelSealArt? _art;
  String? _language;
  bool _ready = false,
      _active = true,
      _tickerEnabled = true,
      _reduced = false,
      _closing = false;
  late final int _xp = Storage.xp,
      _next = Storage.xpLevel + 1,
      _remaining = Storage.xpToNext;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _active = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    _clock =
        AnimationController(
          vsync: this,
          duration: _duration,
          animationBehavior: AnimationBehavior.preserve,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _finish(false);
          }
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    final reduce =
        MediaQuery.disableAnimationsOf(context) || Storage.reducedMotion;
    if (reduce != _reduced) {
      _reduced = reduce;
      if (reduce &&
          _clock.value < _exitTime.inMicroseconds / _duration.inMicroseconds) {
        _clock.value = _exitTime.inMicroseconds / _duration.inMicroseconds;
      }
    }
    if (_language != language) {
      _language = language;
      _ready = false;
      unawaited(_load(DefaultAssetBundle.of(context), language));
    }
    _resume();
  }

  Future<void> _load(AssetBundle bundle, String language) async {
    LevelSealArt? loaded;
    try {
      loaded = await LevelSealArt.load(bundle, widget.level, language);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'level seal artwork',
          silent: true,
        ),
      );
    }
    if (!mounted || _closing || _language != language) {
      loaded?.dispose();
      return;
    }
    final previous = _art;
    setState(() {
      _art = loaded;
      _ready = true;
    });
    previous?.dispose();
    // Measure visible time from the first painted result, even on a cold load.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _closing) {
        return;
      }
      if (_art == null || _reduced) {
        _clock.value = _exitTime.inMicroseconds / _duration.inMicroseconds;
      }
      _resume();
    });
  }

  void _resume() {
    if (!_active || !_tickerEnabled || !_ready || _closing) {
      _clock.stop();
      return;
    }
    if (!_clock.isAnimating && !_clock.isCompleted) {
      unawaited(_clock.forward());
    }
  }

  void _finish(bool feedback) {
    if (_closing || !mounted) {
      return;
    }
    _closing = true;
    _clock.stop();
    final route = ModalRoute.of<bool>(context);
    if (route == null || !route.isActive) {
      return;
    }
    final navigator = Navigator.of(context);
    if (route.isCurrent) {
      navigator.pop(feedback);
    } else {
      navigator.removeRoute(route, feedback);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    _resume();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.dispose();
    _art?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final title = t.milestoneLevelTitle(widget.level);
    final total = '$_xp ${t.statsXp}';
    final next = t.statsToNextLevel(_remaining, _next);
    return Material(
      color: const Color(0xff18372b),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            liveRegion: true,
            label: '$title. $total. $next',
            child: ExcludeSemantics(
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final size = bounds.biggest,
                      s = LevelSealPainter.scaleFor(size);
                  final art = _art;
                  if (art == null) {
                    if (!_ready) {
                      return const SizedBox.expand();
                    }
                    return Center(
                      child: Text(
                        '$title\n$total\n$next',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(color: const Color(0xffffe8be)),
                      ),
                    );
                  }
                  return AnimatedBuilder(
                    animation: _clock,
                    builder: (context, child) {
                      final frame = _reduced
                          ? 246
                          : math.min(
                              132,
                              1 +
                                  (_clock.value *
                                          _duration.inMicroseconds *
                                          60 /
                                          1000000)
                                      .floor(),
                            );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          CustomPaint(painter: LevelSealPainter(art, frame)),
                          Positioned(
                            left: size.width / 2 - 210 * s,
                            top: size.height / 2 + 202 * s,
                            width: 420 * s,
                            height: 94 * s,
                            child: Opacity(
                              opacity: ((frame - 79) / 28)
                                  .clamp(0, 1)
                                  .toDouble(),
                              child: child,
                            ),
                          ),
                        ],
                      );
                    },
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            total,
                            style: TextStyle(
                              fontFamily: IntroFonts.serif,
                              fontSize: 51 * s,
                              height: 1.04,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xff482812),
                            ),
                          ),
                          Text(
                            next,
                            style: TextStyle(
                              fontFamily: IntroFonts.serif,
                              fontSize: 22 * s,
                              height: 1.32,
                              color: const Color(0xff2e5144),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.allowFeedback)
                      IconButton(
                        key: const Key('milestone-seal-feedback'),
                        tooltip: t.testerFeedbackCardCta,
                        color: const Color(0xffffe5b3),
                        icon: const Icon(Icons.chat_bubble_outline, size: 20),
                        onPressed: () => _finish(true),
                      ),
                    IconButton(
                      key: const Key('milestone-seal-close'),
                      tooltip: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      constraints: const BoxConstraints.tightFor(
                        width: 48,
                        height: 48,
                      ),
                      onPressed: () => _finish(false),
                      icon: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xee19382d),
                          border: Border.all(color: const Color(0xffac9467)),
                        ),
                        child: const SizedBox.square(
                          dimension: 30,
                          child: Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: Color(0xfffae3b2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
