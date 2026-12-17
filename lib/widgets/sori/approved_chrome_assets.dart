import 'package:flutter/material.dart';

/// Standalone chrome originals and the approved five-tab navigation exports.
abstract final class ApprovedChromeAssets {
  static const cloud = 'assets/icons/chrome/cloud.png';
  static const settings = 'assets/icons/chrome/settings-gear.png';
  static const coinAngled = 'assets/icons/chrome/yeopjeon-angled.png';
  static const coinFront = 'assets/icons/chrome/yeopjeon-front.png';
  static const today = 'assets/icons/navigation/today.png';
  static const learn = 'assets/icons/navigation/learn.png';
  static const games = 'assets/icons/navigation/games.png';
  static const hanok = 'assets/icons/navigation/hanok.png';
  static const gye = 'assets/icons/navigation/gye.png';

  /// Five-tab Lernen artwork. Standalone chrome and teaching illustrations
  /// above keep their own approved originals.
  static const fiveTabNavigation = [
    'assets/five_tabs/art/nav-symbol-0.webp',
    'assets/five_tabs/art/nav-symbol-1.webp',
    'assets/five_tabs/art/nav-symbol-2.webp',
    'assets/five_tabs/art/nav-symbol-3.webp',
    'assets/five_tabs/art/nav-symbol-4.webp',
  ];
}

/// Keeps the complete transparent original, with bounded decode memory.
class ApprovedChromeImage extends StatelessWidget {
  const ApprovedChromeImage({
    super.key,
    required this.asset,
    required this.size,
  });

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    asset,
    width: size,
    height: size,
    cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
    excludeFromSemantics: true,
  );
}
