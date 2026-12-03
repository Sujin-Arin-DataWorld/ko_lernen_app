import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/sori_stage_progression.dart';
import '../../screens/app_shell.dart';

enum _Destination {
  today('nav-symbol-0', 30, 12, 48, 56),
  learn('nav-symbol-1', 129, 21, 66, 48),
  games('nav-symbol-2', 238, 14, 64, 61),
  hanok('nav-symbol-3', 345, 12, 66, 56),
  rewards('nav-symbol-4', 457, 14, 59, 52);

  const _Destination(this.asset, this.x, this.y, this.w, this.h);
  final String asset;
  final double x, y, w, h;

  String label(AppL10n t) => switch (this) {
    today => t.soriStageNavToday,
    learn => t.soriStageNavLearn,
    games => t.soriStageNavGames,
    hanok => t.soriStageNavHanok,
    rewards => t.profileNavRewards,
  };

  void open(BuildContext context) {
    final navigator = Navigator.of(context);
    final stage = SoriStageTab.values.asNameMap()[name];
    if (stage != null) {
      navigator.popUntil((r) => r.isFirst);
      AppShell.openStageTab(stage.index);
    } else {
      // The released shell has Gye in slot five. Open the real rewards
      // ledger there; shells with a rewards tab take the branch above.
      navigator.pushNamedAndRemoveUntil('/quests', (r) => r.isFirst);
    }
  }
}

/// The approved Lernen navigation without an active marker on the profile.
class ProfileNavigation extends StatelessWidget {
  const ProfileNavigation({super.key}) : _accountSheet = false;
  const ProfileNavigation.accountSheet({super.key}) : _accountSheet = true;
  final bool _accountSheet;

  // Visible ink bounds in the 390-wide account master, adjusted for each
  // navigation image's transparent margins. Touch areas remain equal columns.
  static const _accountIcons = [
    Rect.fromLTWH(22, 10, 39, 43),
    Rect.fromLTWH(91, 16, 53, 38),
    Rect.fromLTWH(171, 10, 50, 48),
    Rect.fromLTWH(248, 8, 53, 45),
    Rect.fromLTWH(329, 11, 43, 40),
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final width = math.min(MediaQuery.sizeOf(context).width, 540.0);
    final s = width / 540;
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: SizedBox(
          width: width,
          height: math.max(48.0, _accountSheet ? 74 * width / 390 : 93 * s),
          child: DecoratedBox(
            decoration: _accountSheet
                ? const BoxDecoration()
                : BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(9.7 * s),
                    ),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xfff8e0bc),
                        Color(0xfffbe6c7),
                        Color(0xfff7dfb9),
                      ],
                    ),
                  ),
            child: Stack(
              children: [
                if (_accountSheet)
                  Positioned.fill(
                    child: Image.asset(
                      'assets/settings/account/footer.webp',
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                  ),
                for (final tab in _Destination.values)
                  Positioned(
                    left: _accountSheet
                        ? _accountIcons[tab.index].left * width / 390
                        : tab.x * s,
                    top: _accountSheet
                        ? _accountIcons[tab.index].top * width / 390
                        : tab.y * s,
                    width: _accountSheet
                        ? _accountIcons[tab.index].width * width / 390
                        : tab.w * s,
                    height: _accountSheet
                        ? _accountIcons[tab.index].height * width / 390
                        : tab.h * s,
                    child: Image.asset(
                      _accountSheet
                          ? 'assets/settings/account/${tab.asset}.webp'
                          : 'assets/five_tabs/art/${tab.asset}.webp',
                      fit:
                          _accountSheet &&
                              tab != _Destination.games &&
                              tab != _Destination.hanok
                          ? BoxFit.contain
                          : BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true,
                    ),
                  ),
                Row(
                  children: [
                    for (final tab in _Destination.values)
                      Expanded(
                        child: Semantics(
                          label: tab.label(t),
                          button: true,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => tab.open(context),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
