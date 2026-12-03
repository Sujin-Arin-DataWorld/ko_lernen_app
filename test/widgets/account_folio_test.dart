import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/onboarding_v2/first_run_runtime.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/main.dart';
import 'package:ko_lernen_app/screens/settings_screen.dart';
import 'package:ko_lernen_app/services/account/account_ui_operations.dart';
import 'package:ko_lernen_app/services/account/account_switch_coordinator.dart';
import 'package:ko_lernen_app/services/account/account_transition_coordinator.dart';
import 'package:ko_lernen_app/services/account/cloud_backup_deletion.dart';
import 'package:ko_lernen_app/services/auth_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/account_settings_folio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/real_fonts.dart';

class _Links implements AccountUiOperations {
  final attempted = <AccountLinkProvider>[];
  @override
  bool get appleSignInAvailable => true;
  @override
  Future<AccountUiLinkResult> link(AccountLinkProvider provider) async {
    attempted.add(provider);
    return const AccountUiLinkCancelled();
  }

  @override
  Future<AccountSwitchResult> switchToExisting(
    ExistingAccountLinkConflict conflict,
  ) => throw UnimplementedError();
}

Future<void> _capture(
  WidgetTester tester,
  GlobalKey frame,
  String variable,
) async {
  final path = Platform.environment[variable];
  if (path == null) return;
  final ctx = tester.element(find.byType(AccountSettingsFolio));
  final images = tester
      .widgetList<Image>(find.byType(Image))
      .map((w) => w.image)
      .toList();
  await tester.runAsync(
    () => Future.wait(images.map((im) => precacheImage(im, ctx))),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        frame.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File(path).writeAsBytes(png!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadSoriRealFonts(materialIcons: true));
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  testWidgets(
    'settings directory opens the approved account page on the app router',
    (tester) async {
      tester.view.physicalSize = const Size(390, 780);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      final frame = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: frame,
          child: KoLernenApp(
            splashDisplayDuration: const Duration(seconds: 2),
            firstRunCoordinator: FirstRunRuntime.createCoordinator(),
          ),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamedAndRemoveUntil('/settings', (route) => false);
      await tester.pumpAndSettle();
      final t = AppL10n.of(tester.element(find.byType(SettingsScreen)));
      expect(find.text(t.settingsCloudSignInPrompt), findsNothing);
      final entry = find.text(t.accountFolioTitle);
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byType(AccountSettingsFolio), findsOneWidget);
      expect(find.text(t.settingsCloudSignInPrompt), findsOneWidget);
      expect(find.text(t.accountFolioApple), findsOneWidget);
      expect(find.text(t.accountFolioFacebook), findsOneWidget);
      await _capture(tester, frame, 'HANGUL_SORI_SETTINGS_CAPTURE');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(entry, findsOneWidget);
      expect(find.byType(AccountSettingsFolio), findsNothing);
    },
  );
  for (final (width, height, zoom, locale) in [
    (390.0, 780.0, 1.0, 'de'),
    (320.0, 568.0, 2.0, 'en'),
  ]) {
    testWidgets('Account folio at ${width}dp, $zoom text, $locale', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, height);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final frame = GlobalKey();
      final links = _Links();
      final journal = ValueNotifier(CloudBackupDeletionJournalState.clear);
      addTearDown(journal.dispose);
      final t = lookupAppL10n(Locale(locale));
      await tester.pumpWidget(
        RepaintBoundary(
          key: frame,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: Locale(locale),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(zoom)),
              child: child!,
            ),
            home: SettingsScreen(
              initialFocus: SettingsInitialFocus.account,
              account: const AuthAccountSnapshot(
                providers: AuthProviderState(
                  isGoogleLinked: false,
                  isAppleLinked: false,
                ),
              ),
              accountOperations: links,
              cloudDataDeletionJournalState: journal,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(t.accountFolioLocalTitle), findsOneWidget);
      if (width == 390) {
        Finder art(String name) => find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName ==
                  'assets/settings/account/$name.webp',
        );
        expect(
          tester.getRect(art('seal')),
          const Rect.fromLTWH(22, 137, 97, 74),
        );
        expect(
          tester.getRect(art('privacy')),
          const Rect.fromLTWH(33, 392, 64, 59),
        );
        expect(
          tester.getRect(art('discover')),
          const Rect.fromLTWH(25, 452, 85, 72),
        );
        expect(
          tester.getRect(art('reset')),
          const Rect.fromLTWH(29, 524, 79, 75),
        );
        expect(
          tester.getRect(art('delete')),
          const Rect.fromLTWH(33, 604, 66, 60),
        );
        for (final (name, slot) in [
          ('cloth', const Rect.fromLTWH(0, 0, 390, 780)),
          ('title', const Rect.fromLTWH(20, 34, 228, 75)),
          ('paper', const Rect.fromLTWH(4, 94, 382, 590)),
          ('footer', const Rect.fromLTWH(0, 706, 390, 74)),
          ('nav-symbol-0', const Rect.fromLTWH(22, 716, 39, 43)),
          ('nav-symbol-1', const Rect.fromLTWH(91, 722, 53, 38)),
          ('nav-symbol-2', const Rect.fromLTWH(171, 716, 50, 48)),
          ('nav-symbol-3', const Rect.fromLTWH(248, 714, 53, 45)),
          ('nav-symbol-4', const Rect.fromLTWH(329, 717, 43, 40)),
        ]) {
          expect(
            tester.getRect(art(name)),
            rectMoreOrLessEquals(slot),
            reason: name,
          );
        }
        for (final (brand, slot) in [
          ('google', const Rect.fromLTWH(53.35, 228.77, 29.25, 29.25)),
          ('apple', const Rect.fromLTWH(49.05, 273.65, 38.4, 38.4)),
          ('facebook', const Rect.fromLTWH(53.33, 330.25, 29.2, 29.2)),
        ]) {
          final provider = find.byWidgetPredicate(
            (w) => w is AccountFolioProvider && w.brand == brand,
          );
          final mark = find.descendant(
            of: provider,
            matching: find.byType(SvgPicture),
          );
          expect(
            tester.getRect(mark),
            rectMoreOrLessEquals(slot),
            reason: brand,
          );
        }
        await _capture(tester, frame, 'HANGUL_SORI_ACCOUNT_FOLIO_CAPTURE');
      }
      for (final (label, provider) in [
        (t.settingsCloudSignInPrompt, AccountLinkProvider.google),
        (t.accountFolioApple, AccountLinkProvider.apple),
        (t.accountFolioFacebook, AccountLinkProvider.facebook),
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(t.accountSafeConnectTitle), findsOneWidget);
        await tester.ensureVisible(find.text(t.accountSafeConnectConfirm));
        await tester.tap(find.text(t.accountSafeConnectConfirm));
        await tester.pumpAndSettle();
        expect(links.attempted.last, provider);
      }
      for (final (row, detail) in [
        (t.accountFolioDiscovery, t.accountFolioDiscoveryUnavailable),
        (t.settingsPrivacySection, t.settingsAnalyticsTitle),
      ]) {
        await tester.ensureVisible(find.text(row));
        await tester.tap(find.text(row));
        await tester.pumpAndSettle();
        expect(find.text(detail), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
