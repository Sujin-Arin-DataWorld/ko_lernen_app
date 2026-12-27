import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/sarangchae_construction.dart';
import '../../models/yeopjeon_wallet.dart';
import '../../services/local_data_lifetime.dart';
import '../../services/sound_service.dart';
import '../../services/storage_service.dart';
import '../../services/yeopjeon_service.dart';
import '../../services/yeopjeon_wallet_notifier.dart';
import '../../widgets/five_tab_paper.dart';
import '../../widgets/sori/approved_chrome_assets.dart';
import '../../widgets/sori/button.dart';
import '../../widgets/sori/c_gallery/c_materials.dart';
import '../../widgets/sori/pressable.dart';
import '../../widgets/sori/speakable.dart';
import '../../widgets/sori/tokens.dart';
import '../hanok_building/hanok_part_voice_step.dart';
import '../traveler/traveler_catalog.dart';
import '../traveler/traveler_hand.dart';
import '../traveler/traveler_picker.dart';
import 'hanok_ruin_estate.dart';
import 'hanok_ruin_journey.dart';
import 'hanok_ruin_material.dart';
import 'hanok_ruin_scene.dart';

part 'hanok_ruin_panel.dart';

/// The Hanok tab after the prologue: one scene, one next thing, one button.
///
/// The shell-owned ledger remains the only authority for stages and money.
/// This widget stores nothing but the free steps in [HanokRuinStep].
class HanokRuinHome extends StatefulWidget {
  const HanokRuinHome({
    super.key,
    required this.wallet,
    required this.onStudy,
    required this.onFirstLesson,
    required this.onRoom,
    required this.onStories,
    required this.onWalletChanged,
    this.buildNext,
    this.loadWallet,
    this.loadConstruction,
  });

  final YeopjeonWalletReadState wallet;

  /// Opens the Lernen tab, where the next stage is earned.
  final VoidCallback onStudy;

  /// Opens the learner's own next lesson after the yard is clean.
  final VoidCallback onFirstLesson;

  /// Opens the finished Sarangchae's study room.
  final VoidCallback onRoom;

  /// Opens the culture stories collected while learning.
  final VoidCallback onStories;

  /// Asks the shell to read the confirmed ledger again.
  final Future<void> Function() onWalletChanged;

  /// Test seams; production uses the existing services.
  final Future<YeopjeonTransactionResult> Function()? buildNext;
  final Future<YeopjeonWallet> Function()? loadWallet;
  final Future<SarangchaeConstruction> Function()? loadConstruction;

  @override
  State<HanokRuinHome> createState() => _HanokRuinHomeState();
}

class _HanokRuinHomeState extends State<HanokRuinHome>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final AnimationController _gate = AnimationController(
    vsync: this,
    duration: HanokRuinGateScene.duration,
  );
  late final AnimationController _dust = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  SarangchaeConstruction? _construction;

  /// Steps shown as done while (or although) their write is not confirmed.
  final _unsavedSteps = <String>{};
  final _letters = <String>{};
  YeopjeonWallet? _built;

  /// Chosen here while (or although) its write is not confirmed.
  Traveler? _picked;
  Timer? _join;
  Timer? _approach;
  String? _prepared;

  /// Stage whose Korean word is being said before its payment, if any.
  int? _voiceStage;

  /// Gives every attempt, also one after a failed payment, a fresh step.
  int _voiceAttempt = 0;
  bool _opening = false;
  bool _bookOpen = false;
  bool _joined = false;

  /// TalSunbi wakes after the first syllable. Purely a scene: the book step is
  /// already saved, and leaving it here loses nothing.
  bool _awake = false;
  bool _showResult = false;
  bool _busy = false;
  bool _failed = false;
  bool _estate = false;
  bool _near = false;
  HanokRuinPlot _plot = HanokRuinPlot.sarangchae;

  @override
  bool get wantKeepAlive => true;

  Traveler? get _traveler => _picked ?? Traveler.byId(Storage.travelerId);

  YeopjeonWallet? get _wallet => _built ?? widget.wallet.wallet;

  HanokRuinJourney _journey(YeopjeonWallet wallet) => HanokRuinJourney(
    steps: {...Storage.hanokRuinSteps, ..._unsavedSteps},
    owned: wallet.sarangchaeOwnedStage,
    eligible: wallet.sarangchaeEligibleStage,
    balance: wallet.balance,
    showResult: _showResult,
  );

  @override
  void initState() {
    super.initState();
    LocalDataLifetime.changes.addListener(_forget);
    unawaited(_loadConstruction());
  }

  @override
  void didUpdateWidget(covariant HanokRuinHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    final confirmed = widget.wallet.wallet;
    final built = _built;
    if (built != null && (confirmed == null || confirmed.dominates(built))) {
      _built = null;
    }
  }

  @override
  void dispose() {
    LocalDataLifetime.changes.removeListener(_forget);
    _join?.cancel();
    _approach?.cancel();
    _gate.dispose();
    _dust.dispose();
    super.dispose();
  }

  Future<void> _loadConstruction() async {
    try {
      final construction =
          await (widget.loadConstruction ?? SarangchaeConstruction.load)();
      if (mounted) {
        setState(() => _construction = construction);
      }
    } catch (_) {
      // The stage number still names the result; the picture stays correct.
    }
  }

  /// A reset or account change must not carry any of this into the next owner.
  void _forget() {
    if (!mounted) {
      return;
    }
    _join?.cancel();
    _approach?.cancel();
    _gate.value = 0;
    _dust.value = 0;
    setState(() {
      _unsavedSteps.clear();
      _letters.clear();
      _built = null;
      _picked = null;
      _opening = _bookOpen = _joined = _awake = false;
      _showResult = _busy = _failed = _estate = _near = false;
      _voiceStage = null;
      _plot = HanokRuinPlot.sarangchae;
    });
  }

  void _finish(HanokRuinStep step) {
    _unsavedSteps.add(step.id);
    unawaited(_save());
  }

  Future<void> _save() async {
    final lifetime = LocalDataLifetime.capture();
    final steps = Set.of(_unsavedSteps);
    try {
      await Storage.addHanokRuinSteps(steps);
      if (mounted && lifetime.isCurrent) {
        _unsavedSteps.removeAll(steps);
      }
    } catch (_) {
      // Free steps are repeatable. Keep them for this visit and write them
      // again together with the next one.
    }
  }

  void _travelWith(Traveler traveler) {
    setState(() => _picked = traveler);
    unawaited(_saveTraveler(traveler));
  }

  Future<void> _saveTraveler(Traveler traveler) async {
    try {
      await Storage.setTravelerId(traveler.id);
      if (mounted && _picked == traveler) {
        _picked = null;
      }
    } catch (_) {
      // The journey goes on with this person; the profile offers the choice
      // again.
    }
  }

  void _raiseDust() {
    if (!SoriMotion.reduceMotion(context)) {
      unawaited(_dust.forward(from: 0));
    }
  }

  Future<void> _openGate() async {
    if (_opening) {
      return;
    }
    if (!SoriMotion.reduceMotion(context)) {
      setState(() => _opening = true);
      await _gate.forward(from: 0);
      // A reset during the walk returns the gate to its closed position.
      if (!mounted || !_opening) {
        return;
      }
    }
    setState(() {
      _opening = false;
      _finish(HanokRuinStep.gate);
    });
  }

  void _place(String letter) {
    if (_joined || _letters.contains(letter)) {
      return;
    }
    setState(() => _letters.add(letter));
    if (_letters.length < 2) {
      return;
    }
    _join?.cancel();
    _join = Timer(
      SoriMotion.respect(context, const Duration(milliseconds: 650)),
      () {
        if (!mounted) {
          return;
        }
        // Hearing the syllable is enough. Missing audio never blocks the yard.
        unawaited(_speak());
        setState(() {
          _joined = true;
          _finish(HanokRuinStep.book);
        });
      },
    );
  }

  Future<void> _speak() async {
    try {
      await SoriSpeech.speak(HanokRuinBookScene.syllable);
    } catch (_) {
      // The speaker button next to the syllable offers another attempt.
    }
  }

  void _closeBook() => setState(() {
    _join?.cancel();
    _bookOpen = _joined = _awake = false;
    _letters.clear();
  });

  void _work(HanokRuinStep step) {
    _raiseDust();
    setState(() => _finish(step));
  }

  bool _speaking(HanokRuinJourney journey) =>
      !_estate &&
      journey.phase == HanokRuinPhase.material &&
      _voiceStage == journey.stage;

  /// The build button first offers the Korean word. Without its catalog the
  /// word is unknown, and that must not keep a stage from being built.
  void _startBuild(HanokRuinJourney journey) {
    if (_busy) {
      return;
    }
    if (_construction == null) {
      unawaited(_build(journey));
      return;
    }
    setState(() {
      _failed = false;
      _voiceStage = journey.stage;
      _voiceAttempt++;
    });
  }

  Future<void> _build(HanokRuinJourney journey) async {
    // The ledger repeats both checks under its own lock.
    if (_busy ||
        journey.phase != HanokRuinPhase.material ||
        journey.balance < YeopjeonWallet.nextConstructionCost) {
      return;
    }
    final lifetime = LocalDataLifetime.capture();
    setState(() {
      _busy = true;
      _failed = false;
    });
    YeopjeonTransactionResult? result;
    try {
      result =
          await (widget.buildNext ??
              () => YeopjeonService.buildNext(YeopjeonBuilding.sarangchae))();
    } catch (_) {
      result = null;
    }
    if (!mounted || !lifetime.isCurrent) {
      return;
    }
    final built = result?.status == YeopjeonTransactionStatus.built
        ? result?.wallet
        : null;
    setState(() {
      _busy = false;
      _voiceStage = null;
      _failed = built == null;
      if (built != null) {
        _built = built;
        _showResult = true;
      }
    });
    if (built != null) {
      SoundService.complete();
      _raiseDust();
    }
    unawaited(widget.onWalletChanged());
  }

  Future<void> _retryWallet() async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await (widget.loadWallet ?? YeopjeonService.loadCurrent)();
    } catch (_) {
      // The shell's next read keeps showing the same retry.
    }
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);
    unawaited(widget.onWalletChanged());
  }

  void _toggleEstate() {
    _approach?.cancel();
    if (_estate) {
      setState(() => _estate = _near = false);
      return;
    }
    final still = SoriMotion.reduceMotion(context);
    setState(() {
      _estate = true;
      _voiceStage = null;
      _near = still;
      _plot = HanokRuinPlot.sarangchae;
    });
    if (!still) {
      _approach = Timer(const Duration(milliseconds: 900), () {
        if (mounted && _estate) {
          setState(() => _near = true);
        }
      });
    }
  }

  void _prepareNext(HanokRuinJourney journey) {
    final next = journey.nextPicture;
    if (next == null || next == _prepared) {
      return;
    }
    _prepared = next;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(hanokRuinPrepare(context, next));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final wallet = _wallet;
    if (wallet == null) {
      return _WalletGap(
        loading: widget.wallet.loading || _busy,
        onRetry: _retryWallet,
      );
    }
    final journey = _journey(wallet);
    if (journey.phase == HanokRuinPhase.gate && _traveler == null) {
      return TravelerPicker(
        actionLabel: AppL10n.of(context).travelerStart,
        onConfirm: _travelWith,
      );
    }
    if (!_estate) {
      _prepareNext(journey);
    }
    final view = _view(context, journey);
    final speaking = _speaking(journey);
    final stage = speaking ? _construction?.stage(journey.stage) : null;
    return PopScope(
      canPop: !_estate && !_bookOpen && !speaking,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }
        if (_estate) {
          _toggleEstate();
        } else if (_bookOpen) {
          _closeBook();
        } else if (speaking && !_busy) {
          setState(() => _voiceStage = null);
        }
      },
      child: FiveTabPicturePanel(
        picture: _picture(context, journey, view.title),
        panelShare: stage == null ? .62 : .76,
        panel: stage == null
            ? _RuinPanel(view: view, busy: _busy || _opening)
            : _VoicePanel(
                key: ValueKey('hanok-ruin-voice-$_voiceAttempt'),
                stage: stage,
                onPlaced: () => unawaited(_build(journey)),
              ),
      ),
    );
  }

  Widget _picture(
    BuildContext context,
    HanokRuinJourney journey,
    String title,
  ) {
    final t = AppL10n.of(context);
    final atGate = journey.phase == HanokRuinPhase.gate;
    final reading = _bookOpen && journey.owned == 0;
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_estate)
            HanokRuinEstate(
              near: _near,
              selected: _plot,
              onSelected: (plot) => setState(() => _plot = plot),
            )
          else ...[
            // Keeps one element through the gate, so the yard never reloads.
            ExcludeSemantics(
              excluding: atGate || reading,
              child: AnimatedBuilder(
                animation: _gate,
                builder: (context, child) => Transform.scale(
                  scale: atGate
                      ? HanokRuinGateScene.yardScale(_gate.value)
                      : 1,
                  child: child,
                ),
                child: HanokRuinPicture(
                  name: atGate ? 'm0' : journey.picture,
                  semanticLabel: title,
                ),
              ),
            ),
            if (atGate)
              HanokRuinGateScene(motion: _gate, semanticLabel: title),
            if (reading)
              HanokRuinBookScene(
                placed: _letters,
                joined: _joined,
                awake: _awake,
                semanticLabel: _awake
                    ? title
                    : _joined
                    ? HanokRuinBookScene.syllable
                    : t.hanokRuinBookScene,
              ),
            // An open palm belongs where something is offered or shown: the
            // old book on its desk and the yard that is ready for a house.
            if (!reading &&
                (journey.phase == HanokRuinPhase.desk ||
                    journey.phase == HanokRuinPhase.firstLesson))
              TravelerHand(
                key: ValueKey('hanok-ruin-hand-${journey.phase.name}'),
                traveler: _traveler,
              ),
            HanokRuinDust(motion: _dust),
          ],
          if (!atGate && !reading)
            Positioned(
              top: Spacing.sm,
              left: Spacing.sm,
              right: Spacing.sm,
              child: Align(
                alignment: Alignment.topRight,
                child: _EstateButton(
                  label: _estate ? t.hanokRuinEstateBack : t.hanokRuinEstate,
                  onTap: _toggleEstate,
                ),
              ),
            ),
        ],
      ),
    );
  }

  _RuinView _view(BuildContext context, HanokRuinJourney journey) {
    final t = AppL10n.of(context);
    if (_estate) {
      return _plotView(t, journey);
    }
    if (_bookOpen && journey.owned == 0) {
      if (_awake) {
        return _RuinView(
          title: t.hanokRuinWakeTitle,
          body: t.hanokRuinWakeBody,
          action: t.hanokRuinWakeAction,
          onAction: _closeBook,
        );
      }
      return _joined
          ? _RuinView(
              title: t.hanokRuinSyllableTitle,
              body: t.hanokRuinSyllableBody,
              speak: HanokRuinBookScene.syllable,
              action: t.hanokRuinSyllableAction,
              onAction: () => setState(() => _awake = true),
            )
          : _RuinView(
              title: t.hanokRuinLettersTitle,
              letters: [
                (HanokRuinBookScene.consonant, t.hanokRuinLetterCircle),
                (HanokRuinBookScene.vowel, t.hanokRuinLetterVowel),
              ],
              placed: _letters,
              onLetter: _place,
            );
    }
    return switch (journey.phase) {
      HanokRuinPhase.gate => _RuinView(
        title: t.hanokRuinGateTitle,
        body: t.hanokRuinGateBody,
        note: t.hanokRuinGateNote,
        action: t.hanokRuinGateAction,
        onAction: () => unawaited(_openGate()),
      ),
      HanokRuinPhase.desk => _RuinView(
        title: t.hanokRuinDeskTitle,
        body: t.hanokRuinDeskBody,
        action: t.hanokRuinDeskAction,
        onAction: () => setState(() => _bookOpen = true),
      ),
      HanokRuinPhase.sortStones => _RuinView(
        title: t.hanokRuinStonesTitle,
        body: t.hanokRuinStonesBody,
        action: t.hanokRuinStonesAction,
        onAction: () => _work(HanokRuinStep.stones),
      ),
      HanokRuinPhase.cutWeeds => _RuinView(
        title: t.hanokRuinWeedsTitle,
        term: '돌',
        gloss: t.hanokRuinWeedsTerm,
        body: t.hanokRuinWeedsBody,
        action: t.hanokRuinWeedsAction,
        onAction: () => _work(HanokRuinStep.weeds),
      ),
      HanokRuinPhase.sweepYard => _RuinView(
        title: t.hanokRuinSweepTitle,
        term: '풀',
        gloss: t.hanokRuinSweepTerm,
        body: t.hanokRuinSweepBody,
        action: t.hanokRuinSweepAction,
        onAction: () => _work(HanokRuinStep.yard),
      ),
      HanokRuinPhase.firstLesson => _RuinView(
        title: t.hanokRuinCleanTitle,
        term: '마당',
        gloss: t.hanokRuinCleanTerm,
        body: t.hanokRuinCleanBody,
        action: t.hanokRuinCleanAction,
        onAction: widget.onFirstLesson,
      ),
      HanokRuinPhase.material => _materialView(t, journey),
      HanokRuinPhase.result => _resultView(context, t, journey),
      HanokRuinPhase.wall => _wallView(t, journey),
    };
  }

  _RuinView _materialView(AppL10n t, HanokRuinJourney journey) {
    const cost = YeopjeonWallet.nextConstructionCost;
    final missing = cost - journey.balance;
    final (title, body) = hanokRuinMaterialCopy(t, journey.stage);
    return _RuinView(
      title: title,
      body: body,
      note: _failed
          ? t.yeopjeonSaveFailed
          : missing > 0
          ? t.yeopjeonNeedCoins(missing)
          : null,
      cost: missing > 0 ? null : cost,
      many: hanokRuinSeveralPieces.contains(journey.stage),
      action: missing > 0
          ? t.hanokRuinStudy
          : hanokRuinSeveralPieces.contains(journey.stage)
          ? t.hanokRuinPayThem(cost, t.hanokRuinCoinName)
          : t.hanokRuinPay(cost, t.hanokRuinCoinName),
      onAction: missing > 0 ? widget.onStudy : () => _startBuild(journey),
    );
  }

  _RuinView _resultView(
    BuildContext context,
    AppL10n t,
    HanokRuinJourney journey,
  ) {
    final stage = _construction?.stage(journey.stage);
    final language = Localizations.localeOf(context).languageCode;
    return _RuinView(
      title:
          stage?.text('title', language) ??
          t.fiveTabsConstructionStage(journey.stage),
      term: stage?.term,
      gloss: stage?.text('gloss', language),
      body: stage?.text('caption', language),
      note: journey.complete || journey.stageAvailable
          ? null
          : t.hanokRuinStudyHint,
      action: journey.complete
          ? t.hanokRuinWallGo
          : journey.stageAvailable
          ? t.hanokRuinNextMaterial
          : journey.stage == 1
          ? t.hanokRuinStudyFirst
          : t.hanokRuinStudy,
      onAction: journey.complete
          ? () => setState(() => _finish(HanokRuinStep.wallStones))
          : journey.stageAvailable
          ? () => setState(() => _showResult = false)
          : widget.onStudy,
    );
  }

  _RuinView _wallView(AppL10n t, HanokRuinJourney journey) =>
      switch (journey.wallCourses) {
        1 => _RuinView(
          title: t.hanokRuinWall1Title,
          body: t.hanokRuinWall1Body,
          action: t.hanokRuinWall1Action,
          onAction: () => _work(HanokRuinStep.wallCourse),
        ),
        2 => _RuinView(
          title: t.hanokRuinWall2Title,
          term: '돌',
          gloss: t.hanokRuinWeedsTerm,
          body: t.hanokRuinWall2Body,
          action: t.hanokRuinWall2Action,
          onAction: () => _work(HanokRuinStep.wallDone),
        ),
        _ => _RuinView(
          title: t.hanokRuinWall3Title,
          term: '돌담',
          gloss: t.hanokRuinWall3Term,
          body: t.hanokRuinWall3Body,
          action: t.hanokRuinStudy,
          onAction: widget.onStudy,
        ),
      };

  _RuinView _plotView(AppL10n t, HanokRuinJourney journey) {
    final plot = _plot;
    final site = plot == HanokRuinPlot.sarangchae;
    return _RuinView(
      title: hanokRuinPlotName(t, plot),
      term: plot.korean,
      body: switch (plot) {
        HanokRuinPlot.gate => t.hanokRuinPlotGate,
        HanokRuinPlot.sarangchae =>
          journey.complete
              ? t.hanokRuinPlotDone
              : journey.owned == 0
              ? t.hanokRuinPlotStart
              : t.hanokRuinPlotBuilding,
        _ => t.hanokRuinPlotEmpty(plot.index + 1, HanokRuinPlot.plotCount),
      },
      note: site
          ? t.hanokRuinPlotStages(journey.owned, HanokRuinJourney.stageCount)
          : null,
      link: t.cultureStoriesTitle,
      onLink: widget.onStories,
      action: site && journey.complete ? t.hanokRuinRoom : null,
      onAction: site && journey.complete ? widget.onRoom : null,
    );
  }
}
