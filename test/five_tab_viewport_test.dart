import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/material.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';
import 'package:ko_lernen_app/widgets/sori/approved_chrome_assets.dart';

void main() {
  const phoneInsets = EdgeInsets.fromLTRB(0, 38, 0, 24);
  const hinge = DisplayFeature(
    bounds: Rect.fromLTWH(356, 0, 12, 736),
    type: DisplayFeatureType.hinge,
    state: DisplayFeatureState.postureHalfOpened,
  );

  for (final (label, size, insets, feature) in [
    ('reference', const Size(540, 1080), EdgeInsets.zero, null),
    ('small phone', const Size(320, 568), const EdgeInsets.only(top: 20), null),
    ('notched phone', const Size(390, 844), phoneInsets, null),
    ('tall phone', const Size(412, 980), phoneInsets, null),
    (
      'landscape phone',
      const Size(844, 390),
      const EdgeInsets.fromLTRB(44, 0, 30, 18),
      null,
    ),
    ('small tablet', const Size(768, 1024), phoneInsets, null),
    ('separating hinge', const Size(724, 736), phoneInsets, hinge),
  ]) {
    testWidgets('Approved art and all five destinations fit the $label', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      var tab = 0;
      final actions = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: StatefulBuilder(
            builder: (context, update) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: insets,
                viewPadding: insets,
                disableAnimations: true,
                displayFeatures: [if (feature != null) feature],
              ),
              child: FiveTabArtwork(
                tabIndex: tab,
                onTabSelected: (index) => update(() => tab = index),
                onAction: actions.add,
              ),
            ),
          ),
        ),
      );
      Finder keyed(String id) => find.byKey(ValueKey(id));
      for (
        var i = 0;
        i < 80 && keyed('five-tab-nav-0').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await tester.pump();
      }
      final safe = Rect.fromLTRB(
        insets.left,
        insets.top,
        feature?.bounds.left ?? size.width - insets.right,
        size.height - insets.bottom,
      );
      Rect? cloudFrame, profileTarget;
      for (var target = 0; target < 5; target++) {
        final nav = keyed('five-tab-nav-$target');
        final hit = tester.getRect(nav);
        expect(hit.bottom, closeTo(safe.bottom, .01));
        expect(hit.width, greaterThanOrEqualTo(48));
        expect(hit.height, greaterThanOrEqualTo(48));
        expect(
          hit.center.dx,
          closeTo(safe.left + safe.width * (target + .5) / 5, .01),
        );
        await tester.tap(nav);
        await tester.pump();
        expect(tab, target);
        final cloudImage = find.byWidgetPredicate(
          (w) =>
              w is ApprovedChromeImage && w.asset == ApprovedChromeAssets.cloud,
        );
        expect(cloudImage, findsOneWidget);
        final artwork = tester.getRect(cloudImage);
        final profile = tester.getRect(keyed('five-tab-action-profile'));
        cloudFrame ??= artwork;
        profileTarget ??= profile;
        expect(artwork, cloudFrame);
        expect(profile, profileTarget);
        expect(profile.width, greaterThanOrEqualTo(48));
        expect(profile.height, greaterThanOrEqualTo(48));
        await tester.tapAt(profile.center);
        await tester.pump();
        expect(actions.last, 'profile');
        final fabric = find.image(
          const AssetImage('assets/five_tabs/art/shared-background.webp'),
        );
        expect(fabric, findsOneWidget);
        expect(keyed('five-tab-layer-green-background'), findsNothing);
        for (final node
            in find
                .byWidgetPredicate(
                  (w) =>
                      w.key is ValueKey<String> &&
                      (w.key! as ValueKey<String>).value.startsWith(
                        'five-tab-action-',
                      ),
                )
                .evaluate()) {
          final r = tester.getRect(find.byKey(node.widget.key!));
          expect(r.left, greaterThanOrEqualTo(safe.left - .01));
          expect(r.right, lessThanOrEqualTo(safe.right + .01));
          expect(r.top, greaterThanOrEqualTo(safe.top - .01));
          expect(r.bottom, lessThanOrEqualTo(hit.top + .01));
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}
