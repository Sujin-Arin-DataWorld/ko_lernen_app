import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ko_lernen_app/data/sori_activity_catalog.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/hanok_competence.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/screens/app_shell.dart';
import 'package:ko_lernen_app/screens/sori_stage/sori_stage_catalog_screen.dart';
import 'package:ko_lernen_app/services/today_learning_snapshot.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/settings_button.dart';

import 'support/real_fonts.dart';
import 'support/sori_stage_pump.dart';

void main() {
  setUpAll(() => loadSoriRealFonts(materialIcons: true));
  for (final size in const <Size>[
    Size(320, 640),
    Size(360, 400),
    Size(390, 844),
    Size(600, 960),
    Size(720, 1024),
    Size(1280, 900),
  ]) {
    testWidgets('Sori Stage shell has no layout exception at ${size.width}dp', (
      tester,
    ) async {
      _setViewport(tester, size);
      await tester.pumpWidget(_shellApp(textScale: 1));
      await pumpUntilFound(
        tester,
        find.byKey(const ValueKey('five-tab-action-profile')),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('five-tab-action-profile')),
        findsOneWidget,
      );
      final profileSize = tester.getSize(
        find.byKey(const ValueKey('five-tab-action-profile')),
      );
      expect(profileSize.width, greaterThanOrEqualTo(48));
      expect(profileSize.height, greaterThanOrEqualTo(48));
    });
  }

  testWidgets('390dp shell remains usable at 200 percent text', (tester) async {
    _setViewport(tester, const Size(390, 844));
    await tester.pumpWidget(_shellApp(textScale: 2));
    await pumpUntilFound(tester, find.byKey(const ValueKey('five-tab-nav-4')));

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('five-tab-nav-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('five-tab-nav-4')), findsOneWidget);
  });

  for (final fixture in <({Locale locale, ThemeData theme, String name})>[
    (locale: const Locale('de'), theme: AppTheme.light, name: 'DE light'),
    (locale: const Locale('en'), theme: AppTheme.dark, name: 'EN dark'),
  ]) {
    testWidgets('${fixture.name} catalog supports reduced motion', (
      tester,
    ) async {
      _setViewport(tester, const Size(390, 844));
      await tester.pumpWidget(
        _catalogApp(
          locale: fixture.locale,
          theme: fixture.theme,
          disableAnimations: true,
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(SoriStageCatalogScreen), findsOneWidget);
      // The approved gear opens Settings, whose profile row retains the full
      // profile destination. Reduced motion keeps this entrance reachable.
      expect(find.byType(SoriSettingsButton), findsOneWidget);
    });
  }

  testWidgets('catalog meets tap target, label and contrast guidelines', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _catalogApp(
        locale: const Locale('en'),
        theme: AppTheme.light,
        disableAnimations: true,
      ),
    );
    await tester.pump();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });

  // §C-3b: 1280dp에서 카탈로그 오버플로가 재발하지 않는지 검증.
  // §C-1-4 수리 전에는 soriGridColumns가 클램프 전 전체 폭(1280)을 받아
  // 880px 안에 6열 → 18px 오버플로가 발생했다.
  testWidgets('1280dp catalog does not overflow (regression §C-1-4)', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 900));
    await tester.pumpWidget(
      _catalogApp(
        locale: const Locale('en'),
        theme: AppTheme.light,
        disableAnimations: true,
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(SoriStageCatalogScreen), findsOneWidget);
  });

  for (final size in const <Size>[
    Size(320, 640),
    Size(390, 844),
    Size(720, 1024),
    Size(1280, 900),
  ]) {
    for (final textScale in const <double>[1, 1.3, 1.6, 2]) {
      testWidgets('catalog fits ${size.width}dp at ${textScale}x text', (
        tester,
      ) async {
        _setViewport(tester, size);
        await tester.pumpWidget(
          _catalogApp(
            locale: const Locale('de'),
            theme: AppTheme.light,
            disableAnimations: true,
            textScale: textScale,
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byType(SoriStageCatalogScreen), findsOneWidget);
      });
    }
  }
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _shellApp({required double textScale}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.light,
  locale: const Locale('en'),
  supportedLocales: AppL10n.supportedLocales,
  localizationsDelegates: AppL10n.localizationsDelegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: true,
      textScaler: TextScaler.linear(textScale),
    ),
    child: child!,
  ),
  home: const AppShell(),
  onGenerateRoute: (_) => MaterialPageRoute<void>(
    builder: (_) => const Scaffold(body: Text('route')),
  ),
);

Widget _catalogApp({
  required Locale locale,
  required ThemeData theme,
  required bool disableAnimations,
  double textScale = 1,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  locale: locale,
  supportedLocales: AppL10n.supportedLocales,
  localizationsDelegates: AppL10n.localizationsDelegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: disableAnimations,
      textScaler: TextScaler.linear(textScale),
    ),
    child: child!,
  ),
  // §LAYOUT-2(J12): inject an inProgress 37/100 snapshot for every Learn
  // entry — the cell-height budget must include the real numeric progress
  // suffix (` · 37 / 100`), not just the three bare state labels.
  home: SoriStageCatalogScreen(
    tab: SoriStageTab.learn,
    loadSnapshot: () async => _inProgressSnapshot(),
  ),
  onGenerateRoute: (_) => MaterialPageRoute<void>(
    builder: (_) => const Scaffold(body: Text('route')),
  ),
);

SoriStageProgressionSnapshot _inProgressSnapshot() =>
    SoriStageProgressionSnapshot(
      today: const TodayLearningSnapshot(pick: null),
      hanokCompetence: const HanokCompetenceProjection.empty(),
      quests: const [],
      pendingBojagiCount: 0,
      stampCount: 0,
      xp: 0,
      streakDays: 0,
      todayReward: null,
      activityProgress: {
        for (final entry in soriActivityCatalog.where(
          (entry) => entry.tab == SoriStageTab.learn,
        ))
          entry.id: SoriActivityProgress(
            activityId: entry.id,
            state: SoriActivityState.inProgress,
            current: 37,
            target: 100,
          ),
      },
    );
