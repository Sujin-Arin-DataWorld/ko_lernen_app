import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../widgets/practice_scholar_art.dart';
import '../../widgets/sori/intro_tokens.dart';
import '../../widgets/sori/tokens.dart';
import 'hanok_ruin_journey.dart';

const _sky = Color(0xffcfe0ea);

/// All full scenes share one decode width, so the prepared picture is the
/// cached picture. Small screens never decode the full 1080 px master.
ImageProvider hanokRuinImage(BuildContext context, String name) {
  final asset = AssetImage(HanokRuinArt.path(name));
  final pixels =
      MediaQuery.sizeOf(context).longestSide *
      MediaQuery.devicePixelRatioOf(context);
  return pixels >= 1080 ? asset : ResizeImage(asset, width: pixels.ceil());
}

Future<void> hanokRuinPrepare(BuildContext context, String name) =>
    precacheImage(
      hanokRuinImage(context, name),
      context,
      onError: (_, _) {
        // Image's errorBuilder shows the previous state for a missing scene.
      },
    );

Widget _sceneImage(BuildContext context, String name, Alignment alignment) =>
    Image(
      key: ValueKey('hanok-ruin-art-$name'),
      image: hanokRuinImage(context, name),
      fit: BoxFit.cover,
      alignment: alignment,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, _, _) {
        final fallback = HanokRuinArt.fallback(name);
        return fallback == null
            ? const ColoredBox(color: _sky)
            : Image(
                image: hanokRuinImage(context, fallback),
                fit: BoxFit.cover,
                alignment: alignment,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const ColoredBox(color: _sky),
              );
      },
    );

/// The fixed camera. A new state fades in over the opaque previous one for a
/// second, so light and shadow travel instead of the picture blinking.
class HanokRuinPicture extends StatefulWidget {
  const HanokRuinPicture({
    super.key,
    required this.name,
    required this.semanticLabel,
  });

  final String name;
  final String semanticLabel;

  static const crossfade = Duration(milliseconds: 1000);

  /// Same crop for every state: 50 % across, 42 % down.
  static const alignment = Alignment(0, -.16);

  @override
  State<HanokRuinPicture> createState() => _HanokRuinPictureState();
}

class _HanokRuinPictureState extends State<HanokRuinPicture>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade =
      AnimationController(
        vsync: this,
        duration: HanokRuinPicture.crossfade,
        value: 1,
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && _below != null) {
          setState(() => _below = null);
        }
      });
  late String _shown = widget.name;
  String? _below;

  @override
  void didUpdateWidget(covariant HanokRuinPicture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.name != widget.name) {
      unawaited(_change(widget.name));
    }
  }

  Future<void> _change(String name) async {
    await hanokRuinPrepare(context, name);
    if (!mounted || widget.name != name || _shown == name) {
      return;
    }
    if (SoriMotion.reduceMotion(context)) {
      setState(() {
        _below = null;
        _shown = name;
      });
      _fade.value = 1;
      return;
    }
    setState(() {
      _below = _shown;
      _shown = name;
    });
    unawaited(_fade.forward(from: 0));
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  /// Foundation stones and the fitted post foot are small in the wide view.
  double get _zoom =>
      _shown == HanokRuinArt.result(3) || _shown == HanokRuinArt.result(4)
      ? 1.55
      : 1;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: widget.semanticLabel,
    child: ColoredBox(
      color: _sky,
      child: AnimatedScale(
        scale: _zoom,
        alignment: const Alignment(-.24, .12),
        duration: SoriMotion.respect(
          context,
          const Duration(milliseconds: 1500),
        ),
        curve: Curves.easeInOutCubic,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_below case final below?)
              _sceneImage(context, below, HanokRuinPicture.alignment),
            FadeTransition(
              key: ValueKey('hanok-ruin-fade-$_shown'),
              opacity: _fade,
              child: _sceneImage(context, _shown, HanokRuinPicture.alignment),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The rebuilt gate. Two painted leaves open, then the camera walks through.
class HanokRuinGateScene extends StatelessWidget {
  const HanokRuinGateScene({
    super.key,
    required this.motion,
    required this.semanticLabel,
  });

  final Animation<double> motion;
  final String semanticLabel;

  static const duration = Duration(milliseconds: 2750);

  static double _part(double value, int from, int to, [Curve? curve]) {
    final total = duration.inMilliseconds;
    final t = ((value * total - from) / (to - from)).clamp(0.0, 1.0);
    return (curve ?? Curves.linear).transform(t);
  }

  /// The yard behind the gate settles forward while the camera goes in.
  static double yardScale(double value) =>
      .9 + .1 * _part(value, 1250, 2750, Curves.easeInOutCubic);

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: semanticLabel,
    child: LayoutBuilder(
      builder: (context, bounds) {
        final scale = math.max(
          bounds.maxWidth / 1080,
          bounds.maxHeight / 1680,
        );
        final width = 1080 * scale;
        final height = 1680 * scale;
        return AnimatedBuilder(
          animation: motion,
          builder: (context, _) {
            final value = motion.value;
            return Opacity(
              opacity: 1 - _part(value, 2000, 2750),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    left: (bounds.maxWidth - width) / 2,
                    top: (bounds.maxHeight - height) * .52,
                    width: width,
                    height: height,
                    child: Transform.scale(
                      scale:
                          1 +
                          3.6 *
                              _part(value, 1250, 2750, Curves.easeInOutCubic),
                      alignment: const Alignment(.02, .18),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _sceneImage(context, 'g0', Alignment.center),
                          for (final (index, name)
                              in HanokRuinArt.gateFrames.indexed)
                            Positioned(
                              left: width * .33,
                              top: height * .34,
                              width: width * .34,
                              height: height * .41,
                              child: Opacity(
                                opacity: _part(
                                  value,
                                  150 * index + 10,
                                  150 * index + 170,
                                ),
                                child: Image.asset(
                                  HanokRuinArt.path(name),
                                  fit: BoxFit.fill,
                                  excludeFromSemantics: true,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}

/// The opened book. Letters land on the visible part of its right page.
class HanokRuinBookScene extends StatelessWidget {
  const HanokRuinBookScene({
    super.key,
    required this.placed,
    required this.joined,
    this.awake = false,
    required this.semanticLabel,
  });

  final Set<String> placed;
  final bool joined;

  /// The approved scholar stands beside the restored syllable.
  final bool awake;
  final String semanticLabel;

  static const consonant = 'ㅇ';
  static const vowel = 'ㅏ';
  static const syllable = '아';

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    image: true,
    label: semanticLabel,
    child: LayoutBuilder(
      builder: (context, bounds) {
        final side = math.max(bounds.maxWidth, bounds.maxHeight);
        final left = (bounds.maxWidth - side) / 2;
        final pageLeft = left + side * .51;
        final pageRight = math.min(bounds.maxWidth, left + side * .95);
        final ink = math.min(
          (pageRight - pageLeft) * .72,
          bounds.maxHeight * .5,
        );
        final fade = SoriMotion.respect(context, SoriMotion.verySlow);
        Widget glyph(String text, bool visible, [Offset shift = Offset.zero]) =>
            Center(
              child: AnimatedOpacity(
                opacity: visible ? 1 : 0,
                duration: fade,
                child: FractionalTranslation(
                  translation: shift,
                  child: Text(
                    text,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: IntroFonts.koreanDisplay,
                      fontSize: ink,
                      height: 1,
                      color: const Color(0xff2a1a12),
                    ),
                  ),
                ),
              ),
            );
        return Stack(
          clipBehavior: Clip.hardEdge,
          fit: StackFit.expand,
          children: [
            _sceneImage(context, 'book', const Alignment(0, -.1)),
            Positioned(
              left: (pageLeft + pageRight - ink) / 2,
              top: (bounds.maxHeight - side) * .45 + side * .48 - ink / 2,
              width: ink,
              height: ink,
              child: ExcludeSemantics(
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    if (!joined)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0x88a77a4a),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(SoriRadius.md),
                        ),
                      ),
                    glyph(
                      consonant,
                      !joined && placed.contains(consonant),
                      const Offset(-.14, -.05),
                    ),
                    glyph(
                      vowel,
                      !joined && placed.contains(vowel),
                      const Offset(.2, -.05),
                    ),
                    glyph(syllable, joined),
                  ],
                ),
              ),
            ),
            if (joined)
              Positioned(
                left: bounds.maxWidth * .03,
                top: bounds.maxHeight * .06,
                bottom: 0,
                width: bounds.maxWidth * .46,
                child: AnimatedOpacity(
                  opacity: awake ? 1 : 0,
                  duration: fade,
                  child: Image.asset(
                    PracticeScholarPose.calm.asset,
                    key: const ValueKey('hanok-ruin-talsunbi'),
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                    cacheHeight: 960,
                    excludeFromSemantics: true,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// One puff of dry earth when something in the yard is moved.
class HanokRuinDust extends StatelessWidget {
  const HanokRuinDust({super.key, required this.motion});
  final Animation<double> motion;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Align(
      alignment: const Alignment(0, .5),
      child: FractionallySizedBox(
        heightFactor: .46,
        widthFactor: 1,
        child: FadeTransition(
          opacity: TweenSequence<double>([
            TweenSequenceItem(
              tween: Tween<double>(begin: 0, end: .85),
              weight: 35,
            ),
            TweenSequenceItem(
              tween: Tween<double>(begin: .85, end: 0),
              weight: 65,
            ),
          ]).animate(motion),
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: .7,
                colors: [
                  Color(0xfff3dcb8),
                  Color(0xaaf3dcb8),
                  Color(0x00f3dcb8),
                ],
                stops: [.15, .5, 1],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
