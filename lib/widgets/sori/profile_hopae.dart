import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'intro_tokens.dart';

// The three independently illustrated blanks have matching optical heights,
// with a different amount of wood between the cord and the right bevel.
enum HopaeSize {
  short('name-blank', 1920 / 819),
  medium('name-medium', 2173 / 664),
  long('name-long', 2172 / 454);

  const HopaeSize(this.assetSuffix, this.aspectRatio);
  final String assetSuffix;
  final double aspectRatio;

  static const designHeight = 102.375;
  double get designWidth => aspectRatio * designHeight;
  Rect get writingArea => Rect.fromLTRB(45, 24, designWidth - 32, 84);

  static HopaeSize forName(String name, TextDirection direction) {
    final length = name.characters.length;
    if (length > 7) return long;
    final candidate = length <= 3 ? short : medium;
    final text = TextPainter(
      text: TextSpan(text: name, style: _engravingFont),
      textDirection: direction,
      maxLines: 1,
    )..layout();
    try {
      if (text.width <= candidate.writingArea.width) return candidate;
      return text.width <= medium.writingArea.width ? medium : long;
    } finally {
      text.dispose();
    }
  }
}

const _engravingFont = TextStyle(
  fontFamily: IntroFonts.koreanDisplay,
  fontWeight: FontWeight.w700,
  fontSize: 50,
  height: 1.08,
);

/// Draw the full name in the writing area of its own wooden nameplate.
class ProfileHopae extends StatelessWidget {
  const ProfileHopae({
    super.key,
    required this.name,
    this.size,
    this.tabHeader = false,
  });

  final String name;
  final HopaeSize? size;
  final bool tabHeader;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final plate = size ?? HopaeSize.forName(name, direction);
    final original = name == '진' && plate == HopaeSize.short;
    final asset = tabHeader
        ? 'assets/five_tabs/art/${original ? 'profile-hopae-jin' : switch (plate) {
                  HopaeSize.short => 'profile-hopae-blank',
                  HopaeSize.medium => 'profile-hopae-medium',
                  HopaeSize.long => 'profile-hopae-long',
                }}.webp'
        : 'assets/profile/${original ? 'name-jin' : plate.assetSuffix}.webp';
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: plate.designWidth,
        height: HopaeSize.designHeight,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                asset,
                excludeFromSemantics: true,
                filterQuality: FilterQuality.high,
              ),
            ),
            if (name.isNotEmpty && !original)
              Positioned.fill(
                child: CustomPaint(
                  painter: _CarvedName(name, direction, plate),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CarvedName extends CustomPainter {
  const _CarvedName(this.name, this.direction, this.plate);

  final String name;
  final TextDirection direction;
  final HopaeSize plate;

  // Fine marks in the recessed wood. Generate once in tag coordinates so
  // they stay attached to the wood as names, sizes or frames change.
  static final _pores = () {
    final seed = math.Random(91);
    return List<Offset>.generate(
      4800,
      (_) => Offset(38 + seed.nextDouble() * 428, 21 + seed.nextDouble() * 63),
    );
  }();

  @override
  void paint(Canvas canvas, Size size) {
    // The asymmetric centre leaves room for the cord. These coordinates are
    // measured on the visible wooden face of the 240-wide master.
    final inset = plate.writingArea;
    final letters = TextPainter(
      textDirection: direction,
      textAlign: TextAlign.center,
    );
    var lineWidth = double.infinity;
    void setInk(Paint ink) {
      letters.text = TextSpan(
        text: name,
        style: _engravingFont.copyWith(foreground: ink),
      );
      letters.layout(maxWidth: lineWidth);
    }

    setInk(Paint()..color = const Color(0xffedb468));
    // Very long names can use a second line when that leaves larger letters
    // than fitting the whole inscription on a single baseline.
    final unwrappedWidth = letters.width;
    if (plate == HopaeSize.long && unwrappedWidth > inset.width * 2) {
      lineWidth = unwrappedWidth * .55;
      letters.layout(maxWidth: lineWidth);
      if (inset.height / letters.height <= inset.width / unwrappedWidth) {
        lineWidth = double.infinity;
        letters.layout();
      }
    }
    final scale = math.min(
      1.0,
      math.min(inset.width / letters.width, inset.height / letters.height),
    );
    final origin = Offset(-letters.width / 2, -letters.height / 2);
    canvas.save();
    try {
      canvas.translate(inset.center.dx, inset.center.dy);
      canvas.scale(scale);
      // Light catches the lower lip. The inner face darkens the woodgrain
      // already painted underneath instead of covering it in solid brown.
      final bounds = (origin & letters.size).inflate(3);
      canvas.saveLayer(bounds, Paint());
      letters.paint(canvas, origin + const Offset(.28, .55));
      setInk(Paint()..blendMode = BlendMode.dstOut);
      letters.paint(canvas, origin);
      canvas.restore();
      canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.multiply);
      setInk(Paint()..color = const Color(0xff40200e));
      letters.paint(canvas, origin);
      setInk(
        Paint()
          ..blendMode = BlendMode.srcATop
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, letters.height),
            const [Color(0xff623722), Color(0xff704728), Color(0xff85522a)],
            const [0, .45, 1],
          ),
      );
      letters.paint(canvas, origin + const Offset(.57, .92));
      canvas.translate(-inset.center.dx, -inset.center.dy);
      canvas.drawPoints(
        ui.PointMode.points,
        _pores,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..color = const Color(0x799a7643)
          ..strokeCap = StrokeCap.round
          ..strokeWidth = .44,
      );
      canvas.restore();
    } finally {
      canvas.restore();
      letters.dispose();
    }
  }

  @override
  bool shouldRepaint(_CarvedName oldDelegate) =>
      oldDelegate.name != name ||
      oldDelegate.direction != direction ||
      oldDelegate.plate != plate;
}
