import 'package:flutter/material.dart';

import '../../widgets/sori/tokens.dart';
import 'traveler_catalog.dart';

/// The chosen traveler's open palm, reaching in from the lower left corner.
///
/// Fill a scene with it. It shows nothing while nobody is chosen, never takes
/// a tap and is silent for screen readers, because the scene already speaks.
class TravelerHand extends StatelessWidget {
  const TravelerHand({
    super.key,
    required this.traveler,
    this.widthFactor = .46,
    this.heightFactor = .42,
  });

  final Traveler? traveler;

  /// Largest share of the scene. The picture keeps its own proportions.
  final double widthFactor;
  final double heightFactor;

  @override
  Widget build(BuildContext context) {
    final chosen = traveler;
    if (chosen == null) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: Alignment.bottomLeft,
          child: FractionallySizedBox(
            widthFactor: widthFactor,
            heightFactor: heightFactor,
            alignment: Alignment.bottomLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 1, end: 0),
              duration: SoriMotion.respect(context, SoriMotion.slow),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => FractionalTranslation(
                translation: Offset(-.3 * value, .3 * value),
                child: Opacity(opacity: 1 - value, child: child),
              ),
              child: Image.asset(
                chosen.handPath,
                key: ValueKey('traveler-hand-${chosen.id}'),
                fit: BoxFit.contain,
                // The sleeve is cut flat at the picture's own lower left edge.
                alignment: Alignment.bottomLeft,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
