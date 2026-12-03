import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/generated/app_localizations.dart';
import 'profile_navigation.dart';

const _art = 'assets/settings/account';
const _ink = Color(0xff402211);

double _folioScale(double width) =>
    (math.min(width, 540) / 390).clamp(.84, 1.38).toDouble();

/// Account artwork and text are independent so the guest sheet can reflow for
/// linked accounts, translated labels, and system text scaling.
class AccountSettingsFolio extends StatelessWidget {
  const AccountSettingsFolio({
    super.key,
    required this.statusTitle,
    required this.statusBody,
    required this.pending,
    required this.providers,
    required this.accountTools,
    required this.onPrivacy,
    required this.onDiscoverability,
    required this.onReset,
    required this.deleteAction,
  });

  final String statusTitle;
  final Widget statusBody, pending, providers, deleteAction;
  final List<Widget> accountTools;
  final VoidCallback onPrivacy, onDiscoverability, onReset;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: const Color(0xff073826),
          child: _illustration('cloth', fit: BoxFit.cover),
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: const ProfileNavigation.accountSheet(),
          body: SafeArea(
            bottom: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    final scale = _folioScale(bounds.maxWidth);
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: 5 * scale,
                                top: 6 * scale,
                              ),
                              child: IconButton(
                                tooltip: MaterialLocalizations.of(context)
                                    .backButtonTooltip,
                                constraints: BoxConstraints.tightFor(
                                  width: math.max(48, 48 * scale),
                                  height: math.max(48, 48 * scale),
                                ),
                                iconSize: 48 * scale,
                                padding: EdgeInsets.zero,
                                icon: Transform.translate(
                                  offset: Offset(0, 2 * scale),
                                  child: SvgPicture.asset(
                                    '$_art/back.svg',
                                    width: 48 * scale,
                                    height: 48 * scale,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                                onPressed: () => Navigator.maybePop(context),
                              ),
                            ),
                          ),
                          _AccountTitle(
                            label: t.accountFolioTitle,
                            scale: scale,
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4 * scale,
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: _illustration(
                                    'paper',
                                    fit: BoxFit.fill,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    19 * scale,
                                    34 * scale,
                                    19 * scale,
                                    19 * scale,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: 86 * scale,
                                        ),
                                        child: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Positioned(
                                              left: -scale,
                                              top: 9 * scale,
                                              width: 97 * scale,
                                              height: 74 * scale,
                                              child: _illustration('seal'),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.only(
                                                left: 99 * scale,
                                                top: 14 * scale,
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    statusTitle,
                                                    style: _type(19.1 * scale),
                                                  ),
                                                  SizedBox(
                                                    height:
                                                        (24 - 19.1 * 1.09) *
                                                        scale,
                                                  ),
                                                  DefaultTextStyle(
                                                    style: _type(
                                                      14.7 * scale,
                                                      bold: false,
                                                    ),
                                                    child: ConstrainedBox(
                                                      constraints:
                                                          BoxConstraints(
                                                            maxWidth:
                                                                180 * scale,
                                                          ),
                                                      child: statusBody,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 4 * scale),
                                      pending,
                                      providers,
                                      ...accountTools,
                                      SizedBox(height: 12 * scale),
                                      AccountFolioAction(
                                        icon: 'privacy',
                                        label: t.settingsPrivacySection,
                                        onTap: onPrivacy,
                                      ),
                                      AccountFolioAction(
                                        icon: 'discover',
                                        label: t.accountFolioDiscovery,
                                        onTap: onDiscoverability,
                                      ),
                                      AccountFolioAction(
                                        icon: 'reset',
                                        label: t.accountFolioLocalReset,
                                        onTap: onReset,
                                      ),
                                      deleteAction,
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountTitle extends StatelessWidget {
  const _AccountTitle({required this.label, required this.scale});
  final String label;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(30) / 30;
    final german = Localizations.localeOf(context).languageCode == 'de';
    if (german && textScale <= 1.2) {
      final width = 228 * scale * textScale;
      return Semantics(
        label: label,
        header: true,
        child: SizedBox(
          height: 40 * scale * textScale,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 20 * scale,
                top: -20 * scale * textScale,
                width: width,
                height: 75 * scale * textScale,
                child: _illustration('title'),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.fromLTRB(24 * scale, 0, 20, 7 * scale),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: _type(33 * scale, color: const Color(0xffffefd3)).copyWith(
            shadows: const [
              Shadow(
                offset: Offset(0, 2),
                blurRadius: 2,
                color: Color(0xff332112),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

TextStyle _type(double size, {bool bold = true, Color color = _ink}) =>
    TextStyle(
      fontFamily: 'Lora',
      fontSize: size,
      height: 1.09,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: color,
    );

Widget _illustration(
  String name, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.contain,
}) => Image.asset(
  '$_art/$name.webp',
  width: width,
  height: height,
  fit: fit,
  filterQuality: FilterQuality.high,
  excludeFromSemantics: true,
);

class AccountFolioProvider extends StatelessWidget {
  const AccountFolioProvider({
    super.key,
    required this.brand,
    required this.label,
    required this.onTap,
  });
  final String brand, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = _folioScale(MediaQuery.sizeOf(context).width);
    // Figma marks are positioned relative to each 51-unit paper row.
    final (left, top, size, fontSize) = switch (brand) {
      'google' => (30.35, 10.77, 29.25, 19.1),
      'apple' => (26.05, 4.65, 38.4, 18.8),
      'facebook' => (30.33, 10.25, 29.2, 18.6),
      _ => (30.0, 10.0, 30.0, 19.0),
    };
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: math.max(48, 51 * scale)),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: LayoutBuilder(
                      builder: (context, row) => OverflowBox(
                        minHeight: 0,
                        maxHeight: double.infinity,
                        child: _illustration(
                          'strip',
                          width: row.maxWidth,
                          height: math.max(
                            113 * scale,
                            row.maxHeight * 113 / 51,
                          ),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: left * scale,
                  top: top * scale,
                  width: size * scale,
                  height: size * scale,
                  child: SvgPicture.asset(
                    '$_art/$brand.svg',
                    excludeFromSemantics: true,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    79 * scale,
                    14 * scale,
                    12 * scale,
                    9 * scale,
                  ),
                  child: Text(label, style: _type(fontSize * scale)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountFolioAction extends StatelessWidget {
  const AccountFolioAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });
  final String icon, label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scale = _folioScale(MediaQuery.sizeOf(context).width);
    // Local coordinates within each row of frame 414:347. The second icon
    // crosses its divider. Its painted bounds do not change the touch target.
    final (art, labelOffset, fontSize, rowHeight) = switch (icon) {
      'privacy' => (
        const Rect.fromLTWH(10, 9, 64, 59),
        const Offset(95, 26),
        20.5,
        72.0,
      ),
      'discover' => (
        const Rect.fromLTWH(2, -3, 85, 72),
        const Offset(97, 23),
        21.0,
        68.0,
      ),
      'reset' => (
        const Rect.fromLTWH(6, 1, 79, 75),
        const Offset(96, 17),
        20.2,
        73.0,
      ),
      _ => (
        const Rect.fromLTWH(10, 8, 66, 60),
        const Offset(96, 16),
        20.6,
        69.0,
      ),
    };
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(48, rowHeight * scale),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: .65 * scale,
                  child: const ColoredBox(color: Color(0xffc6a173)),
                ),
                Positioned(
                  left: art.left * scale,
                  top: art.top * scale,
                  width: art.width * scale,
                  height: art.height * scale,
                  child: _illustration(icon),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    labelOffset.dx * scale,
                    labelOffset.dy * scale,
                    8 * scale,
                    4 * scale,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 188 * scale),
                    child: Text(
                      label,
                      style: _type(
                        fontSize * scale,
                        color: destructive ? const Color(0xff781f12) : _ink,
                      ),
                    ),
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
