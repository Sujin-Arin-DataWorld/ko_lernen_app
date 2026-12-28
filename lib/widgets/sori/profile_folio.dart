import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'intro_tokens.dart';
import 'pressable.dart';
import 'tokens.dart';

import '../../l10n/generated/app_localizations.dart';
import 'profile_hopae.dart';
import 'profile_navigation.dart';

// Coordinates in the original 934 × 1685 artboard. Each illustration and
// lettering run is an independent image fill in the Figma profile frame.
// https://www.figma.com/design/UIo8goMJ4TU1VrC6uJ3iVO/?node-id=382-347
typedef _Box = (double, double, double, double);
typedef _Action = ({
  String label,
  String icon,
  String lettering,
  _Box iconBox,
  _Box letteringBox,
  _Box target,
  VoidCallback tap,
});

class ProfileFolio extends StatelessWidget {
  const ProfileFolio({
    super.key,
    required this.name,
    required this.onGoal,
    required this.onLevel,
    required this.onCompanion,
    required this.onStats,
    required this.onAccount,
    this.onTraveler,
  });

  final String name;
  final VoidCallback onGoal, onLevel, onCompanion, onStats, onAccount;

  /// Optional entry in the free cloth beside the title.
  final VoidCallback? onTraveler;

  static const _green = Color(0xff073c2b);
  static const _ink = Color(0xff492b16);

  Widget _art(String key) => Image.asset(
    'assets/profile/$key.webp',
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final back = MaterialLocalizations.of(context).backButtonTooltip;
    final german = Localizations.localeOf(context).languageCode == 'de';
    final rows = <_Action>[
      (
        label: t.profileMenuGoal,
        icon: 'icon-goal',
        lettering: 'label-goal',
        iconBox: (89, 624, 201, 187),
        letteringBox: (311, 689, 244, 73),
        target: (58, 625, 817, 185),
        tap: onGoal,
      ),
      (
        label: t.profileMenuLevel,
        icon: 'icon-level',
        lettering: 'label-level',
        iconBox: (83, 805, 224, 175),
        letteringBox: (322, 855, 509, 67),
        target: (58, 810, 817, 165),
        tap: onLevel,
      ),
      (
        label: t.profileLearningCompanion,
        icon: 'icon-companion',
        lettering: 'label-companion',
        iconBox: (81, 977, 240, 189),
        letteringBox: (326, 1024, 450, 70),
        target: (58, 975, 817, 205),
        tap: onCompanion,
      ),
      (
        label: t.profileMenuStats,
        icon: 'icon-stats',
        lettering: 'label-stats',
        iconBox: (49, 1247, 327, 152),
        letteringBox: (381, 1282, 359, 76),
        target: (20, 1234, 895, 177),
        tap: onStats,
      ),
      (
        label: t.profileMenuAccount,
        icon: 'icon-account',
        lettering: 'label-account',
        iconBox: (52, 1432, 331, 179),
        letteringBox: (382, 1490, 455, 75),
        target: (19, 1418, 896, 214),
        tap: onAccount,
      ),
    ];
    void goBack() => Navigator.maybePop(context);
    void settings() => Navigator.pushNamed(context, '/settings');
    return Scaffold(
      backgroundColor: _green,
      bottomNavigationBar: const ProfileNavigation(),
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final s = math.min(
              constraints.maxWidth / 934,
              constraints.maxHeight / 1685,
            );
            if (MediaQuery.textScalerOf(context).scale(16) > 16.8 ||
                s * 152 < 40) {
              return ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: back,
                        onPressed: goBack,
                        icon: _art('back'),
                      ),
                      Expanded(
                        child: Center(
                          child: Semantics(
                            header: true,
                            child: Text(
                              t.profileTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: t.settingsTitle,
                        onPressed: settings,
                        icon: _art('settings'),
                      ),
                    ],
                  ),
                  Semantics(
                    label: name,
                    child: SizedBox(
                      height: 110,
                      child: ProfileHopae(name: name),
                    ),
                  ),
                  if (onTraveler case final openTraveler?)
                    Card(
                      color: const Color(0xffffe7c2),
                      child: ListTile(
                        key: const ValueKey('profile-traveler'),
                        leading: const SizedBox.square(
                          dimension: 48,
                          child: Icon(Icons.hiking_rounded, color: _ink),
                        ),
                        title: Text(
                          t.travelerProfileEntry,
                          style: const TextStyle(
                            color: _ink,
                            fontFamily: IntroFonts.koreanDisplay,
                          ),
                        ),
                        onTap: openTraveler,
                      ),
                    ),
                  for (final row in rows)
                    Card(
                      color: const Color(0xffffe7c2),
                      child: ListTile(
                        leading: SizedBox.square(
                          dimension: 48,
                          child: _art(row.icon),
                        ),
                        title: Text(
                          row.label,
                          style: const TextStyle(
                            color: _ink,
                            fontFamily: IntroFonts.koreanDisplay,
                          ),
                        ),
                        onTap: row.tap,
                      ),
                    ),
                ],
              );
            }
            Widget at(_Box b, Widget child) => Positioned(
              left: b.$1 * s,
              top: b.$2 * s,
              width: b.$3 * s,
              height: b.$4 * s,
              child: child,
            );
            Widget hit(_Box b, String label, VoidCallback tap) => at(
              (b.$1, b.$2, b.$3, math.max(b.$4, 48 / s)),
              Semantics(
                button: true,
                label: label,
                child: SoriPressable(
                  onTap: tap,
                  child: const SizedBox.expand(),
                ),
              ),
            );
            Widget caption(
              String asset,
              String label, {
              bool heading = false,
            }) => german
                ? _art(asset)
                : Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: IntroFonts.koreanDisplay,
                          fontWeight: FontWeight.w700,
                          fontSize: (heading ? 96 : 56) * s,
                          color: heading ? const Color(0xffffe7bf) : _ink,
                        ),
                      ),
                    ),
                  );
            return Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/profile/cloth.webp',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
                Center(
                  child: SizedBox(
                    width: 934 * s,
                    height: 1685 * s,
                    child: Stack(
                      children: [
                        at((0, 0, 934, 1685), _art('cloth')),
                        at((0, 255, 934, 978), _art('folio')),
                        at((20, 1234, 895, 177), _art('stats-paper')),
                        at((19, 1418, 896, 214), _art('account-paper')),
                        at((39, 49, 63, 78), _art('back')),
                        at((814, 38, 93, 96), _art('settings')),
                        at(
                          (38, 143, 335, 117),
                          Semantics(
                            header: true,
                            label: t.profileTitle,
                            child: ExcludeSemantics(
                              child: caption(
                                'profil',
                                t.profileTitle,
                                heading: true,
                              ),
                            ),
                          ),
                        ),
                        at(
                          (67, 311, 808, 349),
                          Semantics(
                            label: name,
                            child: ProfileHopae(name: name),
                          ),
                        ),
                        for (final row in rows) ...[
                          at(row.iconBox, _art(row.icon)),
                          at(
                            german
                                ? row.letteringBox
                                : (
                                    row.letteringBox.$1,
                                    row.letteringBox.$2,
                                    875 - row.letteringBox.$1,
                                    row.letteringBox.$4,
                                  ),
                            ExcludeSemantics(
                              child: caption(row.lettering, row.label),
                            ),
                          ),
                        ],
                        if (onTraveler case final openTraveler?)
                          at(
                            (500, 158, 375, math.max(100, 48 / s)),
                            Semantics(
                              key: const ValueKey('profile-traveler'),
                              container: true,
                              button: true,
                              label: t.travelerProfileEntry,
                              onTap: openTraveler,
                              child: ExcludeSemantics(
                                child: SoriPressable(
                                  onTap: openTraveler,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: const Color(0xffd8b06a),
                                      ),
                                      borderRadius: SoriRadius.brPill,
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 28 * s,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          t.travelerProfileEntry,
                                          style: TextStyle(
                                            fontFamily:
                                                IntroFonts.koreanDisplay,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 52 * s,
                                            color: const Color(0xffffe7bf),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        hit((0, 0, 180, 152), back, goBack),
                        hit((750, 0, 184, 152), t.settingsTitle, settings),
                        for (final row in rows)
                          hit(row.target, row.label, row.tap),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
