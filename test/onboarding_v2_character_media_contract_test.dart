import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ko_lernen_app/data/canonical_companion_art.dart';
import 'package:ko_lernen_app/features/onboarding_v2/first_run_coordinator.dart';
import 'package:ko_lernen_app/features/onboarding_v2/onboarding_journey_repository.dart';
import 'package:ko_lernen_app/features/onboarding_v2/onboarding_journey_state.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/learner_level.dart';
import 'package:ko_lernen_app/screens/intro_gate_screen.dart';
import 'package:ko_lernen_app/screens/spielprofil/spielprofil_screen.dart';
import 'package:ko_lernen_app/screens/onboarding_v2/onboarding_character_media.dart';
import 'package:ko_lernen_app/screens/onboarding_v2/c_intro_art.dart';
import 'package:ko_lernen_app/screens/onboarding_v2/onboarding_companion_screen.dart';
import 'package:ko_lernen_app/screens/onboarding_v2/onboarding_v2_copy.dart';
import 'package:ko_lernen_app/screens/onboarding_v2/onboarding_v2_journey_screen.dart';
import 'package:ko_lernen_app/screens/onboarding_v2/onboarding_v2_presentation.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/character_clip.dart';
import 'package:ko_lernen_app/widgets/sori/tiger_video.dart';

import 'support/einleitung_capture_assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadEinleitungFonts);

  testWidgets(
    'companion choices retain the approved whole Taego and Joy portraits',
    (tester) async {
      await _pump(tester, const _CompanionHarness(selectedCompanionId: null));
      await _pumpFinite(tester);

      _expectWholePortraits(tester);
      expect(
        find.byKey(const ValueKey('onboarding-character-neutral-fallback')),
        findsNothing,
        reason:
            'Both approved portraits load without substituting generic media.',
      );
      _expectNoLegacyMediaOrTint();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('minimal companion selection keeps media disabled', (
    tester,
  ) async {
    await _pump(
      tester,
      const _CompanionHarness(
        selectedCompanionId: OnboardingV2Ids.companionJoy,
        mediaEnabled: false,
      ),
    );
    await _pumpFinite(tester);
    _expectWholePortraits(tester);
    _expectNoLegacyMediaOrTint();
    await tester.tap(
      find.byKey(const ValueKey('onboarding-v2-companion-continue')),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'selected companion updates its check while portraits and bounds stay fixed',
    (tester) async {
      await _pump(
        tester,
        const _CompanionHarness(
          selectedCompanionId: OnboardingV2Ids.companionJoy,
        ),
      );
      await _pumpFinite(tester);

      final semantics = tester.ensureSemantics();
      final taego = find.byKey(const ValueKey('onboarding-v2-companion-taego'));
      final joy = find.byKey(const ValueKey('onboarding-v2-companion-joy'));
      final before = [tester.getRect(taego), tester.getRect(joy)];
      expect(_isSelected(tester, OnboardingV2Ids.companionJoy), isTrue);
      expect(_isSelected(tester, OnboardingV2Ids.companionTaego), isFalse);
      await tester.tap(taego);
      await tester.pumpAndSettle();
      expect(_isSelected(tester, OnboardingV2Ids.companionTaego), isTrue);
      expect(_isSelected(tester, OnboardingV2Ids.companionJoy), isFalse);
      expect([tester.getRect(taego), tester.getRect(joy)], before);
      _expectWholePortraits(tester);
      _expectNoLegacyMediaOrTint();
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets(
    'journey keeps the 30th rapid choice while delayed saves serialize',
    (tester) async {
      final semantics = tester.ensureSemantics();
      Storage.resetForTesting();
      SharedPreferences.setMockInitialValues({'kl_consent_accepted': true});
      await Storage.init();
      final initialState =
          OnboardingJourneyState.initial(DateTime.utc(2026, 9, 10, 12))
              .copyWith(
                phase: OnboardingPhase.companion,
                storyPage: StoryPageId.heritageJourney,
                purposeDraft: OnboardingPurpose.dailyTravel,
                levelDraft: LearnerLevel.a1,
              );
      final repository = _DelayedJourneyRepository(initialState);
      final coordinator = FirstRunCoordinator(
        repository: repository,
        legacyStateReader: _LegacyReader(
          const LegacyOnboardingSnapshot(
            consentAccepted: true,
            hasCompletedOnboarding: false,
          ),
        ),
        commitGateway: _CommitGateway(),
        clock: () => DateTime.utc(2026, 9, 10, 12),
      );

      await _pump(
        tester,
        OnboardingV2JourneyScreen(
          firstRunCoordinator: coordinator,
          initialResolution: FirstRunResolution(
            entry: FirstRunEntry.companion,
            state: initialState,
            migratedLegacyState: false,
          ),
        ),
      );
      await tester.pump();

      final taego = find.byKey(const ValueKey('onboarding-v2-companion-taego'));
      final joy = find.byKey(const ValueKey('onboarding-v2-companion-joy'));
      for (var index = 0; index < 30; index++) {
        final choice = index.isEven ? joy : taego;
        await tester.ensureVisible(choice);
        expect(choice.hitTestable(), findsOneWidget);
        await tester.pump();
        await tester.tap(choice);
      }
      await tester.pump();

      expect(
        tester
            .getSemantics(
              find.byKey(
                const ValueKey('onboarding-v2-companion-semantics-taego'),
              ),
            )
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        Tristate.isTrue,
      );
      _expectWholePortraits(tester);
      _expectNoLegacyMediaOrTint();

      await _releaseSaves(tester, repository, count: 29, failAt: 9);
      expect(
        repository.attemptedStates,
        hasLength(29),
        reason:
            'The choice immediately after the failed Taego write is Joy, '
            'which still matches durable state and needs no duplicate write.',
      );
      expect(repository.state?.companionDraft, OnboardingCompanion.taego);
      expect(tester.takeException(), isNull);

      await tester.tap(
        find.byKey(const ValueKey('onboarding-v2-companion-continue')),
      );
      await tester.pump();
      await _releaseSaves(tester, repository, count: 6);
      await tester.pump();

      expect(repository.state?.phase, OnboardingPhase.complete);
      expect(repository.state?.companionDraft, OnboardingCompanion.taego);
      expect(find.byType(OnboardingCompanionConfirmationScreen), findsNothing);
      expect(find.byType(IntroGateScreen), findsNothing);
      expect(find.byType(SpielprofilScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets(
    'latest failed choice restores durable companion and retry continues',
    (tester) async {
      final semantics = tester.ensureSemantics();
      Storage.resetForTesting();
      SharedPreferences.setMockInitialValues({'kl_consent_accepted': true});
      await Storage.init();
      final initialState =
          OnboardingJourneyState.initial(DateTime.utc(2026, 9, 10, 12))
              .copyWith(
                phase: OnboardingPhase.companion,
                storyPage: StoryPageId.heritageJourney,
                purposeDraft: OnboardingPurpose.dailyTravel,
                levelDraft: LearnerLevel.a1,
              );
      final repository = _DelayedJourneyRepository(initialState);
      final coordinator = FirstRunCoordinator(
        repository: repository,
        legacyStateReader: _LegacyReader(
          const LegacyOnboardingSnapshot(
            consentAccepted: true,
            hasCompletedOnboarding: false,
          ),
        ),
        commitGateway: _CommitGateway(),
        clock: () => DateTime.utc(2026, 9, 10, 12),
      );

      await _pump(
        tester,
        OnboardingV2JourneyScreen(
          firstRunCoordinator: coordinator,
          initialResolution: FirstRunResolution(
            entry: FirstRunEntry.companion,
            state: initialState,
            migratedLegacyState: false,
          ),
        ),
      );
      await tester.pump();

      final taego = find.byKey(const ValueKey('onboarding-v2-companion-taego'));
      final joy = find.byKey(const ValueKey('onboarding-v2-companion-joy'));
      final continueButton = find.byKey(
        const ValueKey('onboarding-v2-companion-continue'),
      );

      await tester.tap(taego);
      await tester.pump();
      await _releaseSaves(tester, repository, count: 1);
      expect(repository.state?.companionDraft, OnboardingCompanion.taego);

      await tester.ensureVisible(joy);
      expect(joy.hitTestable(), findsOneWidget);
      await tester.pump();
      await tester.tap(joy);
      await tester.pump();
      expect(_isSelected(tester, OnboardingV2Ids.companionJoy), isTrue);
      await tester.tap(continueButton);
      await tester.pump();
      // Keyboard/semantic activation can reach callbacks while pointer input
      // is absorbed. A finalization in flight must also reject those changes.
      tester
          .widget<OnboardingCompanionScreen>(
            find.byType(OnboardingCompanionScreen),
          )
          .onCompanionChanged(OnboardingV2Ids.companionTaego);
      await _releaseSaves(tester, repository, count: 1, failAt: 1);
      await _pumpFinite(tester);

      expect(repository.state?.phase, OnboardingPhase.companion);
      expect(repository.state?.companionDraft, OnboardingCompanion.taego);
      expect(_isSelected(tester, OnboardingV2Ids.companionTaego), isTrue);
      expect(
        find.byType(OnboardingCompanionConfirmationScreen),
        findsNothing,
        reason: 'Continue must not confirm an unpersisted failed choice.',
      );
      expect(tester.takeException(), isNull);

      await tester.tap(continueButton);
      await tester.pump();
      await _releaseSaves(tester, repository, count: 6);
      await tester.pump();

      expect(repository.state?.phase, OnboardingPhase.complete);
      expect(repository.state?.companionDraft, OnboardingCompanion.taego);
      expect(find.byType(OnboardingCompanionConfirmationScreen), findsNothing);
      expect(find.byType(IntroGateScreen), findsNothing);
      expect(find.byType(SpielprofilScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );

  for (final testCase in const <({String companionId, String characterId})>[
    (companionId: OnboardingV2Ids.companionTaego, characterId: 'tiger'),
    (companionId: OnboardingV2Ids.companionJoy, characterId: 'magpie'),
  ]) {
    testWidgets('${testCase.companionId} confirmation shows canonical '
        '${testCase.characterId} still and keeps both actions available', (
      tester,
    ) async {
      var starts = 0;
      var changes = 0;
      await _pump(
        tester,
        Builder(
          builder: (context) => OnboardingCompanionConfirmationScreen(
            copy: onboardingV2Copy(AppL10n.of(context)),
            companionId: testCase.companionId,
            onStart: () => starts++,
            onChange: () => changes++,
          ),
        ),
      );
      await _pumpFinite(tester);

      final media = tester.widget<OnboardingCharacterMedia>(
        find.byType(OnboardingCharacterMedia),
      );
      expect(media.characterId, testCase.characterId);
      expect(media.motion, OnboardingCharacterMotion.confirm);
      expect(media.active, isTrue);
      final expectedPoster = testCase.characterId == 'tiger'
          ? CanonicalCompanionArt.baekhoStanding
          : CanonicalCompanionArt.magpieStanding;
      expect(media.resolvedPosterAsset, expectedPoster);
      expect(media.resolvedAnimationAsset, isNull);
      expect(
        find.byKey(const ValueKey('onboarding-character-neutral-fallback')),
        findsNothing,
      );
      expect(
        find.byKey(
          ValueKey('onboarding-character-poster-${media.resolvedPosterAsset}'),
        ),
        findsOneWidget,
      );
      final poster = tester.widget<Image>(
        find.byKey(ValueKey('onboarding-character-poster-$expectedPoster')),
      );
      expect(poster.fit, BoxFit.contain);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is RawImage &&
              widget.key is ValueKey<String> &&
              (widget.key! as ValueKey<String>).value.startsWith(
                'onboarding-character-animation-',
              ),
        ),
        findsNothing,
      );
      expect(
        starts,
        0,
        reason: 'A poster cannot advance onboarding by itself.',
      );
      expect(changes, 0);
      await tester.tap(
        find.byKey(const ValueKey('onboarding-v2-confirmation-change')),
      );
      await tester.pump();
      expect(changes, 1);
      expect(starts, 0);
      await tester.tap(
        find.byKey(const ValueKey('onboarding-v2-confirmation-start')),
      );
      await tester.pump();
      expect(
        starts,
        1,
        reason: 'Start stays available without media completion.',
      );
      expect(changes, 1);
      _expectNoLegacyMediaOrTint();
      expect(tester.takeException(), isNull);
    });
  }
}

void _expectWholePortraits(WidgetTester tester) {
  for (final entry in {'taego': 'taego-close', 'joy': 'joy-close'}.entries) {
    final portrait = find.descendant(
      of: find.byKey(ValueKey('onboarding-v2-companion-${entry.key}')),
      matching: find.byWidgetPredicate(
        (widget) => widget is CIntroArt && widget.name == entry.value,
      ),
    );
    expect(portrait, findsOneWidget);
    final image = tester.widget<Image>(
      find.descendant(of: portrait, matching: find.byType(Image)),
    );
    expect(
      (image.image as AssetImage).assetName,
      '${CIntroArt.directory}/intro-${entry.value}.png',
    );
    expect(image.fit, BoxFit.contain);
  }
  expect(find.byType(OnboardingCharacterMedia), findsNothing);
}

void _expectNoLegacyMediaOrTint() {
  expect(find.byType(CharacterClipPlayer), findsNothing);
  expect(find.byType(TigerStageVideo), findsNothing);
  expect(find.byType(ColorFiltered), findsNothing);
}

bool _isSelected(WidgetTester tester, String companionId) =>
    tester
        .getSemantics(
          find.byKey(
            ValueKey('onboarding-v2-companion-semantics-$companionId'),
          ),
        )
        .getSemanticsData()
        .flagsCollection
        .isSelected ==
    Tristate.isTrue;

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(720, 1152);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('en'),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    ),
  );
}

Future<void> _pumpFinite(WidgetTester tester) async {
  for (var attempt = 0; attempt < 8; attempt++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
}

Future<void> _releaseSaves(
  WidgetTester tester,
  _DelayedJourneyRepository repository, {
  required int count,
  int? failAt,
}) async {
  final target = repository.completedSaves + count;
  final maxPumps = 100 + count * 32;
  for (
    var attempt = 0;
    attempt < maxPumps && repository.completedSaves < target;
    attempt++
  ) {
    await tester.pump();
    if (repository.hasPendingSave) {
      final next = repository.completedSaves;
      repository.completeNext(fail: failAt == next);
    }
  }
  expect(repository.completedSaves, target);
  await tester.pump();
}

class _CompanionHarness extends StatefulWidget {
  const _CompanionHarness({
    required this.selectedCompanionId,
    this.mediaEnabled = true,
  });

  final String? selectedCompanionId;
  final bool mediaEnabled;

  @override
  State<_CompanionHarness> createState() => _CompanionHarnessState();
}

class _CompanionHarnessState extends State<_CompanionHarness> {
  late String? selectedCompanionId = widget.selectedCompanionId;

  @override
  Widget build(BuildContext context) => OnboardingCompanionScreen(
    copy: onboardingV2Copy(AppL10n.of(context)),
    mediaEnabled: widget.mediaEnabled,
    selectedCompanionId: selectedCompanionId,
    onCompanionChanged: (value) {
      setState(() => selectedCompanionId = value);
    },
    onContinue: (_) {},
  );
}

class _DelayedJourneyRepository implements OnboardingJourneyRepository {
  _DelayedJourneyRepository(this.state);

  OnboardingJourneyState? state;
  final List<OnboardingJourneyState> attemptedStates = [];
  final List<Completer<void>> _gates = [];
  int completedSaves = 0;

  bool get hasPendingSave =>
      _gates.length > completedSaves && !_gates[completedSaves].isCompleted;

  void completeNext({bool fail = false}) {
    final gate = _gates[completedSaves];
    if (fail) {
      gate.completeError(StateError('synthetic delayed-save failure'));
    } else {
      state = attemptedStates[completedSaves];
      gate.complete();
    }
    completedSaves += 1;
  }

  @override
  Future<void> clear() async {
    state = null;
  }

  @override
  Future<OnboardingJourneyState?> load() async => state;

  @override
  Future<void> save(
    OnboardingJourneyState next, {
    void Function()? assertCurrentWrite,
  }) async {
    assertCurrentWrite?.call();
    attemptedStates.add(next);
    final gate = Completer<void>();
    _gates.add(gate);
    await gate.future;
  }
}

class _LegacyReader implements LegacyOnboardingStateReader {
  const _LegacyReader(this.snapshot);

  final LegacyOnboardingSnapshot snapshot;

  @override
  Future<LegacyOnboardingSnapshot> read() async => snapshot;
}

class _CommitGateway implements OnboardingCommitGateway {
  OnboardingPurpose? purpose;
  LearnerLevel? placement;
  LearnerLevel? browse;
  OnboardingCompanion? companion;

  @override
  Future<bool> hasConsent() async => true;

  @override
  Future<void> initializePlacement(
    LearnerLevel level, {
    String? expectedGeneration,
  }) async {
    placement = level;
  }

  @override
  Future<bool> isLegacyOnboardingComplete() async => true;

  @override
  Future<void> markLegacyOnboardingComplete() async {}

  @override
  Future<OnboardingCompanion?> readCompanion() async => companion;

  @override
  Future<OnboardingPlacementSnapshot> readPlacement() async {
    return OnboardingPlacementSnapshot(
      placementLevel: placement,
      browseLevel: browse,
    );
  }

  @override
  Future<OnboardingPurpose?> readPurpose() async => purpose;

  @override
  Future<void> saveCompanion(OnboardingCompanion companion) async {
    this.companion = companion;
  }

  @override
  Future<void> savePurpose(OnboardingPurpose purpose) async {
    this.purpose = purpose;
  }

  @override
  Future<void> synchronizeBrowseLevel(LearnerLevel level) async {
    browse = level;
  }
}
