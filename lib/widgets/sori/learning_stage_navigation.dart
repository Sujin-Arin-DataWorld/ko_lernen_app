import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import 'approved_chrome_assets.dart';
import '../../screens/app_shell.dart';
import 'adaptive_navigation.dart';
import 'home_action.dart';
import 'image_navigation_bar.dart';

export 'image_navigation_bar.dart' show SoriLearningNavStyle;

/// The phone folio leaves the smaller/large-type layouts their full body area.
bool soriUsesLearningFolio(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= 390 &&
      size.width < 540 &&
      size.height >= 800 &&
      MediaQuery.textScalerOf(context).scale(17) <= 19.55;
}

/// Reuses the real shell destinations for the approved mobile learning book.
/// The existing shell owns state and refresh; this never creates a second shell.
class SoriLearningStageNavigation extends StatelessWidget {
  const SoriLearningStageNavigation({
    super.key,
    this.woodenSurface = false,
    this.expandedArtwork = false,
    this.learningStyle,
    this.escape = const SoriHomeEscape(),
    this.onLeave,
    this.canLeave,
    this.enabled = true,
    this.onDestinationSelected,
    this.rail = false,
  });

  /// A pushed study screen on a landscape phone has no shell rail behind it;
  /// `true` renders the destinations as that rail instead of hiding them.
  final bool rail;
  final bool woodenSurface;
  final bool expandedArtwork;
  final SoriLearningNavStyle? learningStyle;
  final SoriHomeEscape escape;
  final VoidCallback? onLeave;
  final bool Function()? canLeave;
  final bool enabled;

  /// An embedded learning journey may own its exit instead of the shell.
  /// Called only after the same leave guard and cleanup as normal navigation.
  final ValueChanged<int>? onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final usesRail = SoriAdaptiveNavigation.usesRailForWidth(
      MediaQuery.sizeOf(context).width,
    );
    if (usesRail && !rail) {
      return const SizedBox.shrink();
    }
    final t = AppL10n.of(context);
    final navigation = SoriAdaptiveNavigation(
          selectedIndex: 1,
          expandedArtwork: expandedArtwork,
          learningStyle: learningStyle,
          onDestinationSelected: (index) async {
            if (!enabled || canLeave?.call() == false) {
              return;
            }
            if (!await showLeaveConfirmSheet(context, escape) ||
                !context.mounted ||
                canLeave?.call() == false) {
              return;
            }
            onLeave?.call();
            final destination = onDestinationSelected;
            if (destination != null) {
              destination(index);
              return;
            }
            Navigator.of(context).popUntil((route) => route.isFirst);
            AppShell.openStageTab(index);
          },
          items: [
            SoriAdaptiveNavigationItem(
              label: t.soriStageNavToday,
              icon: Icons.today_outlined,
              selectedIcon: Icons.today_rounded,
              imageAsset: ApprovedChromeAssets.fiveTabNavigation[0],
            ),
            SoriAdaptiveNavigationItem(
              label: t.soriStageNavLearn,
              icon: Icons.school_outlined,
              selectedIcon: Icons.school_rounded,
              imageAsset: ApprovedChromeAssets.fiveTabNavigation[1],
            ),
            SoriAdaptiveNavigationItem(
              label: t.soriStageNavGames,
              icon: Icons.sports_esports_outlined,
              selectedIcon: Icons.sports_esports_rounded,
              imageAsset: ApprovedChromeAssets.fiveTabNavigation[2],
            ),
            SoriAdaptiveNavigationItem(
              label: t.soriStageNavHanok,
              icon: Icons.home_work_outlined,
              selectedIcon: Icons.home_work_rounded,
              imageAsset: ApprovedChromeAssets.fiveTabNavigation[3],
            ),
            SoriAdaptiveNavigationItem(
              label: t.soriStageNavRewards,
              icon: Icons.redeem_outlined,
              selectedIcon: Icons.redeem_rounded,
              imageAsset: ApprovedChromeAssets.fiveTabNavigation[4],
            ),
          ],
        );
    if (usesRail) {
      return navigation;
    }
    return Column(mainAxisSize: MainAxisSize.min, children: [navigation]);
  }
}
