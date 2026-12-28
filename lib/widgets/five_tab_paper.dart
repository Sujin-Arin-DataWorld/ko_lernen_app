import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'sori/c_gallery/c_materials.dart';
import 'sori/tokens.dart';

/// Original materials of the five main tabs for live content: picture slot,
/// torn lip, paper and the engraved gold plate. Live scenes supply only what
/// is inside; they never draw a frame, card or button of their own.
abstract final class FiveTabMaterial {
  static const _folder = 'assets/illustrations/hanok_ruin';
  static const lip = '$_folder/lip.webp';
  static const paper = '$_folder/panel.webp';
  static const gold = '$_folder/gold.webp';

  /// The lettering face of the tab headings, with the app's Korean face for
  /// Hangul it does not contain.
  static const headingFamily = 'FiveHeading';
  static const ink = Color(0xff382518);
  static const softInk = Color(0xff594730);

  static TextStyle heading(BuildContext context, {double size = 24}) =>
      SoriTextTheme.of(context).h2.copyWith(
        fontFamily: headingFamily,
        fontFamilyFallback: SoriLocaleFonts.fallback,
        fontSize: size,
        height: 1.15,
        fontWeight: FontWeight.w400,
        color: ink,
      );
}

/// Picture above paper, joined by the torn lip, as on every page of the tab.
/// Wide or short panes put them side by side. An unbounded height, used with
/// large text and in sheets, gives the picture a fixed share instead.
class FiveTabPicturePanel extends StatelessWidget {
  const FiveTabPicturePanel({
    super.key,
    required this.picture,
    required this.panel,
    this.panelShare = .62,
    this.freePictureHeight,
  });

  final Widget picture;
  final Widget panel;

  /// Largest part of a bounded height the paper may take.
  final double panelShare;

  /// Picture height where the parent leaves it open; default 4 : 5.
  final double? freePictureHeight;

  static const _lipRatio = 850 / 104;

  Widget _slot() => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.vertical(top: Radius.circular(SoriRadius.xxs)),
      border: Border.fromBorderSide(
        BorderSide(color: Color(0xfff1d3a0), width: 2),
      ),
    ),
    position: DecorationPosition.foreground,
    child: ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(SoriRadius.xxs),
      ),
      child: picture,
    ),
  );

  Widget _stacked(double width, double? pictureHeight, double? panelLimit) {
    // The lip covers the seam: most of it on the picture, a little on paper.
    final lip = width / _lipRatio;
    final slot = Padding(
      padding: EdgeInsets.symmetric(horizontal: width * .018),
      child: _slot(),
    );
    final paper = FiveTabPaper(topInset: lip * .4, child: panel);
    return Column(
      mainAxisSize: pictureHeight == null
          ? MainAxisSize.max
          : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pictureHeight == null)
          Expanded(child: slot)
        else
          SizedBox(height: pictureHeight, child: slot),
        _LipSeam(
          height: lip,
          child: panelLimit == null
              ? paper
              : ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: panelLimit),
                  child: paper,
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      if (!bounds.hasBoundedHeight) {
        return _stacked(
          bounds.maxWidth,
          freePictureHeight ?? bounds.maxWidth * 1.25,
          null,
        );
      }
      final width = bounds.maxWidth;
      final height = bounds.maxHeight;
      if (width >= 520 && width > height * 1.25) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: math.max(520, height * 1.9)),
            child: Row(
              children: [
                Expanded(flex: 3, child: SizedBox.expand(child: _slot())),
                const SizedBox(width: Spacing.sm),
                Expanded(flex: 2, child: FiveTabPaper(child: panel)),
              ],
            ),
          ),
        );
      }
      final column = math.min(width, math.max(560.0, height * .8));
      return Center(
        child: SizedBox(
          width: column,
          child: _stacked(column, null, height * panelShare),
        ),
      );
    },
  );
}

/// Draws the lip across the upper edge of [child] without taking space.
class _LipSeam extends StatelessWidget {
  const _LipSeam({required this.height, required this.child});
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        left: 0,
        right: 0,
        top: -height * .6,
        height: height,
        child: IgnorePointer(
          child: Image.asset(
            FiveTabMaterial.lip,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
    ],
  );
}

/// The original paper sheet of the tab.
class FiveTabPaper extends StatelessWidget {
  const FiveTabPaper({super.key, required this.child, this.topInset = 0});
  final Widget child;
  final double topInset;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            FiveTabMaterial.paper,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) =>
                const ColoredBox(color: Color(0xfff5dfb9)),
          ),
        ),
        Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              bounds.maxWidth * .07,
              topInset + Spacing.md,
              bounds.maxWidth * .07,
              Spacing.lg,
            ),
            child: child,
          ),
        ),
      ],
    ),
  );
}

/// The engraved gold plate of the tab with a live inscription.
class FiveTabGoldAction extends StatelessWidget {
  const FiveTabGoldAction({
    super.key,
    required this.label,
    required this.onTap,
    this.inscription,
  });

  final String label;
  final VoidCallback? onTap;

  /// Replaces the plain text, for example by one with a coin in it.
  final InlineSpan? inscription;

  @override
  Widget build(BuildContext context) {
    // Large text may cover the carved flowers, and stops growing before a
    // long label would push everything else off a small phone.
    final scaler = MediaQuery.textScalerOf(context);
    final large = scaler.scale(19) > 19 * 1.3;
    return LayoutBuilder(
      builder: (context, bounds) => Opacity(
        opacity: onTap == null ? .55 : 1,
        child: CMaterialAction(
          label: label,
          exactSurface: true,
          surfaceTexture: Image.asset(
            FiveTabMaterial.gold,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => const ColoredBox(color: CPalette.brass),
          ),
          // The carved flowers take 21 % at both ends of the plate.
          contentPadding: EdgeInsets.symmetric(
            horizontal: bounds.maxWidth * (large ? .13 : .21),
            vertical: Spacing.md,
          ),
          onTap: onTap,
          child: Text.rich(
            inscription ?? TextSpan(text: label),
            textAlign: TextAlign.center,
            textScaler: scaler.clamp(maxScaleFactor: 1.5),
            style: FiveTabMaterial.heading(
              context,
              size: 19,
            ).copyWith(color: const Color(0xff40220e)),
          ),
        ),
      ),
    );
  }
}
