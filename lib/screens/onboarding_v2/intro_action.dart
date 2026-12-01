import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../widgets/sori/button.dart';
import '../../widgets/sori/cta_plaque.dart';
import '../../widgets/sori/intro_motion.dart';
import '../../widgets/sori/intro_tokens.dart';
import '../../widgets/sori/tokens.dart';

/// Centers a single action. Larger native labels can use the full reading width.
class IntroActionWidth extends StatelessWidget {
  const IntroActionWidth({
    super.key,
    required this.child,
    this.secondary = false,
  });

  final Widget child;
  final bool secondary;

  @override
  Widget build(BuildContext context) => Align(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: IntroLayout.usesReferenceText(context)
            ? secondary
                  ? 264
                  : 308
            : double.infinity,
      ),
      child: child,
    ),
  );
}

/// The plaque moves as one surface. Its accessible action and hit target stay fixed.
class IntroAction extends StatelessWidget {
  const IntroAction({
    super.key,
    required this.label,
    required this.onTap,
    this.hint,
    this.selected = false,
    this.busy = false,
    this.compact = false,
    this.preserveImageAspect = false,
    this.stableLabelCandidates = const [],
  });

  final String label;
  final VoidCallback? onTap;
  final String? hint;
  final bool selected, busy, compact;
  final bool preserveImageAspect;
  final List<String> stableLabelCandidates;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: label,
      hint: hint,
      onTap: onTap,
      child: ExcludeSemantics(
        child: IntroPressable(
          onTap: onTap,
          child: Opacity(
            opacity: onTap == null && !busy ? .48 : 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SoriCtaFace(
                  label: label,
                  metal: label == AppL10n.of(context).onboardingV2Next
                      ? CtaMetal.gold
                      : CtaMetal.bronze,
                  compact: compact,
                  preserveImageAspect: preserveImageAspect,
                  accessibleFontSize: 20,
                  stableLabels: stableLabelCandidates,
                ),
                if (busy)
                  const Positioned(
                    right: Spacing.comfortable,
                    child: SizedBox.square(
                      dimension: 18,
                      child: SoriLoadingIndicator(color: Color(0xffdee8ca)),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
