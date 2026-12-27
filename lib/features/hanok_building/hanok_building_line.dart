import 'package:flutter/material.dart';

import '../../widgets/sori/tokens.dart';

/// The single sentence that names the next building step.
class HanokBuildingLine extends StatelessWidget {
  const HanokBuildingLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: SoriTextTheme.of(context).body);
}

/// The same sentence on the green Today artwork. It keeps the learner's text
/// size and shrinks only when the given space runs out.
class HanokBuildingArtworkLine extends StatelessWidget {
  const HanokBuildingArtworkLine(this.text, {super.key});

  final String text;

  static TextStyle _style(BuildContext context) =>
      SoriTextTheme.of(context).label.copyWith(
        height: 1.25,
        color: const Color(0xfff8e6c6),
      );

  /// Whether [text] fits [size] at the learner's own text size.
  static bool fits(BuildContext context, String text, Size size) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: _style(context)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: size.width);
    final height = painter.height;
    painter.dispose();
    return height <= size.height;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.bottomLeft,
      child: SizedBox(
        width: bounds.maxWidth,
        child: Text(text, style: _style(context)),
      ),
    ),
  );
}
