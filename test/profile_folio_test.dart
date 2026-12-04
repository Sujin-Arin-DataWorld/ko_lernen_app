import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/spielprofil/spielprofil_draft.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/screens/profile_screen.dart';
import 'package:ko_lernen_app/screens/app_shell.dart';
import 'package:ko_lernen_app/models/sori_stage_progression.dart';
import 'package:ko_lernen_app/services/auth_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/profile_folio.dart';
import 'package:ko_lernen_app/widgets/sori/profile_hopae.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const guest = AuthAccountSnapshot(
    providers: AuthProviderState(isGoogleLinked: false, isAppleLinked: false),
  );

  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({
      'kl_spielprofil_v1': jsonEncode({
        'step': 'complete',
        'character': 1,
        'name': 'Christian',
        'age': 24,
      }),
    });
    await Storage.init();
  });

  test('engraving belongs to the completed profile and fits the full name', () {
    expect(SpielprofilDraft.completedNameFor(guest), 'Christian');
    expect(
      SpielprofilDraft.completedNameFor(
        const AuthAccountSnapshot(
          uid: 'another-player',
          providers: AuthProviderState(
            isGoogleLinked: true,
            isAppleLinked: false,
          ),
        ),
      ),
      isNull,
    );
    expect(HopaeSize.forName('Christian', TextDirection.ltr), HopaeSize.long);
  });

  testWidgets('approved German rows open the level picker, stats and account', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 704);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        theme: AppTheme.light,
        home: const ProfileScreen(view: ProfileView.overview, account: guest),
        routes: {
          '/stats': (_) => const Scaffold(body: Text('stats destination')),
          '/profile/account': (_) => ProfileScreen(
            view: ProfileView.account,
            account: guest,
            enableCoach: false,
            loadGyeMetas: () async => [],
          ),
        },
      ),
    );
    await tester.pump();
    expect(find.bySemanticsLabel('Christian'), findsOneWidget);
    for (final label in [
      'Lernziel',
      'Startniveau ändern',
      'Lernbegleitung',
      'Lernstatistik',
      'Konto & Gruppe',
    ]) {
      expect(
        tester.getSize(find.bySemanticsLabel(label)).height,
        greaterThanOrEqualTo(48),
      );
    }
    await tester.tap(find.bySemanticsLabel('Startniveau ändern'));
    await tester.pumpAndSettle();
    expect(find.byType(SimpleDialogOption), findsNWidgets(6));
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Lernstatistik'));
    await tester.pumpAndSettle();
    expect(find.text('stats destination'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Konto & Gruppe'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('profile-account-controls')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('profile-learning-goal')), findsNothing);
  });

  testWidgets(
    'English actions remain reachable on a narrow phone with large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final hits = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: ProfileFolio(
            name: 'Michael',
            onGoal: () => hits.add('goal'),
            onLevel: () => hits.add('level'),
            onCompanion: () => hits.add('companion'),
            onStats: () => hits.add('stats'),
            onAccount: () => hits.add('account'),
          ),
        ),
      );
      for (final label in [
        'Learning goal',
        'Change starting level',
        'Learning companion',
        'Learning stats',
        'Account & group',
      ]) {
        final item = find.text(label);
        await tester.dragUntilVisible(
          item.hitTestable(),
          find.byType(ListView),
          const Offset(0, -100),
          maxIteration: 20,
        );
        await tester.pumpAndSettle();
        await tester.tap(item.hitTestable());
        await tester.pumpAndSettle();
      }
      expect(hits, ['goal', 'level', 'companion', 'stats', 'account']);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'profile navigation opens the five named destinations without stacking shells',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => AppShell.requestedStageTab.value = -1);
      final nav = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: nav,
          locale: const Locale('de'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          routes: {
            '/': (_) => const Scaffold(body: Text('shell')),
            '/profile': (_) =>
                const ProfileScreen(view: ProfileView.overview, account: guest),
            '/quests': (_) => const Scaffold(body: Text('rewards ledger')),
          },
        ),
      );
      for (final (label, destination) in [
        ('Heute', 'today'),
        ('Lernen', 'learn'),
        ('Spiele', 'games'),
        ('Hanok', 'hanok'),
        ('Belohnungen', 'rewards'),
      ]) {
        nav.currentState!.pushNamed('/profile');
        await tester.pumpAndSettle();
        final button = find.bySemanticsLabel(label);
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
        expect(tester.getSize(button).width, greaterThanOrEqualTo(48));
        await tester.tap(button);
        await tester.pumpAndSettle();
        final tab = SoriStageTab.values.asNameMap()[destination];
        if (tab != null) {
          expect(AppShell.requestedStageTab.value, tab.index);
          expect(nav.currentState!.canPop(), isFalse);
        } else {
          expect(find.text('rewards ledger'), findsOneWidget);
          nav.currentState!.pop();
          await tester.pumpAndSettle();
        }
      }
    },
  );
}
