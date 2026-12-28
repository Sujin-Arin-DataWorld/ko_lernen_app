import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'sori/tokens.dart';
import 'sori/intro_tokens.dart';

/// Artwork has separate ink for emerald cloth and light paper. The localized
/// label also supplies a reflowable version when the user enlarges text.
class QuestWordmark extends StatelessWidget {
  const QuestWordmark(
    this.assetId, {
    super.key,
    this.label,
    this.darkSurface = false,
    this.size,
    this.alignment = Alignment.centerLeft,
    this.status = false,
  });

  final String assetId;
  final String? label;
  final bool darkSurface;
  final double? size;
  final Alignment alignment;
  final bool status;

  @override
  Widget build(BuildContext context) {
    final size = this.size;
    final label = this.label;
    final scaler = MediaQuery.textScalerOf(context);
    if (size != null && label != null && scaler.scale(16) > 18) {
      return QuestInkText(
        label,
        size: size,
        darkSurface: darkSurface,
        status: status,
        textAlign: alignment == Alignment.center
            ? TextAlign.center
            : TextAlign.start,
      );
    }
    final language = Localizations.localeOf(context).languageCode;
    final suffix = darkSurface ? 'dark' : 'light';
    final image = Image.asset(
      'assets/quests/lettering/$language/${assetId}_$suffix.png',
      height: size == null ? null : scaler.scale(size),
      fit: BoxFit.contain,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    if (label == null) return image;
    return Semantics(label: label, child: image);
  }
}

/// Live counts and reflowable descriptions use the bundled quest glyphs.
/// FiveQuest is a colour font, so tint its painted mask on each surface.
class QuestInkText extends StatelessWidget {
  const QuestInkText(
    this.text, {
    super.key,
    required this.size,
    this.darkSurface = false,
    this.status = false,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final double size;
  final bool darkSurface;
  final bool status;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: ColorFilter.mode(
      darkSurface
          ? (status ? const Color(0xffabead4) : const Color(0xfffae6c6))
          : (status ? const Color(0xff184b45) : const Color(0xff402735)),
      BlendMode.srcIn,
    ),
    child: Text(
      text,
      textAlign: textAlign,
      style: TextStyle(
        inherit: false,
        fontFamily: SoriFonts.questLettering,
        fontFamilyFallback: const [IntroFonts.serif, SoriFonts.korean],
        color: Colors.white,
        fontSize: size,
        height: 1.35,
        decoration: TextDecoration.none,
      ),
    ),
  );
}

/// The three marks follow the three independent grant/completion records.
class QuestProgressMarks extends StatelessWidget {
  const QuestProgressMarks(
    this.states, {
    super.key,
    required this.size,
    this.darkSurface = false,
  });

  final List<bool?> states;
  final double size;
  final bool darkSurface;

  @override
  Widget build(BuildContext context) {
    final color = darkSurface
        ? const Color(0xffabead4)
        : const Color(0xff245746);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, state) in states.indexed) ...[
          if (index > 0) SizedBox(width: size * .20),
          SizedBox.square(
            dimension: size,
            child: Center(
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: size * (state == null ? .22 : .64),
                  height: size * (state == null ? .22 : .64),
                  decoration: BoxDecoration(
                    color: state == false ? null : color,
                    border: state == false
                        ? Border.all(color: color, width: 1.1)
                        : null,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
