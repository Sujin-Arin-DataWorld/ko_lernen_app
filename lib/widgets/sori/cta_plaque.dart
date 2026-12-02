import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'cta_image_catalog.dart';
import 'intro_tokens.dart';
import 'tokens.dart';

enum CtaMetal { bronze, gold }

/// Presents complete ImageGen artwork. The surrounding control owns the tap,
/// focus and pressed state. Each inscription has just one shared asset.
class SoriCtaFace extends StatelessWidget {
  const SoriCtaFace({
    super.key,
    required this.label,
    this.metal = CtaMetal.bronze,
    this.compact = false,
    this.preserveImageAspect = false,
    this.accessibleFontSize,
    this.stableLabels = const [],
  });

  final String label;
  final CtaMetal metal;
  final bool compact;
  final bool preserveImageAspect;
  final double? accessibleFontSize;
  final List<String> stableLabels;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final image = ctaImageFor(
        label,
        compact: compact,
        gold: metal == CtaMetal.gold,
      );
      final minHeight = compact ? 48.0 : 52.0;
      if (image != null && IntroLayout.usesReferenceText(context)) {
        final face = _WholeImage(art: image);
        final ratio = image.face.size.aspectRatio;
        return SizedBox(
          width: double.infinity,
          height: preserveImageAspect
              ? math.max(kMinInteractiveDimension, bounds.maxWidth / ratio)
              : minHeight,
          child: Semantics(
            label: label,
            child: preserveImageAspect
                ? Center(
                    child: AspectRatio(aspectRatio: ratio, child: face),
                  )
                : face,
          ),
        );
      }
      // System text sizes and newly localized actions remain legible even
      // before artwork exists. Keep the companion choices at the same height.
      final theme = Theme.of(context);
      final style = TextStyle(
        color: theme.colorScheme.onSurface,
        fontFamily: IntroFonts.serif,
        fontSize: accessibleFontSize ?? (compact ? 20 : 28),
        fontWeight: FontWeight.w600,
        height: 1.12,
      );
      const padding = EdgeInsets.symmetric(
        horizontal: Spacing.control,
        vertical: Spacing.xs,
      );
      final width = math.max(1.0, bounds.maxWidth - padding.horizontal - 2);
      var height = minHeight;
      for (final value in [label, ...stableLabels]) {
        final painter = TextPainter(
          text: TextSpan(text: value, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: width);
        height = math.max(height, painter.height + padding.vertical + 2);
        painter.dispose();
      }
      return Container(
        width: double.infinity,
        height: height,
        padding: padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(IntroGeometry.card),
        ),
        child: Text(label, style: style, textAlign: TextAlign.center),
      );
    },
  );
}

class _WholeImage extends StatelessWidget {
  const _WholeImage({required this.art});
  final CtaArtwork art;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      // Work in the visible plate's coordinates. The transparent margins
      // belong to the original PNG and are never exported as separate parts.
      final scaleX = bounds.maxWidth / art.face.width;
      final scaleY = bounds.maxHeight / art.face.height;
      return ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: -art.face.left * scaleX,
              top: -art.face.top * scaleY,
              width: art.canvas.width * scaleX,
              height: art.canvas.height * scaleY,
              child: Image.asset(
                art.asset,
                fit: BoxFit.fill,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      );
    },
  );
}
