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
import 'hanok_ruin_gate.dart';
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
  /// Runs while the end of the gate film dissolves into the yard.
  late final AnimationController _gate = AnimationController(
    vsync: this,
    duration: HanokRuinGateScene.dissolve,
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

  /// Two-syllable signs that hang in the wrong order before the storehouse is
  /// built. The scene mixes them; nothing here grades the learner.
  static const _signWords = ['나무', '도구', '마루'];

  /// Name tags that are hung whole, one place after the other.
  static const _tagWords = ['문', '방', '길', '마당'];

  /// Round of the signs or tags, or the second line of a short talk.
  int _sign = 0;
  bool _signMissed = false;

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
    owned: wallet.seasonOwnedStage,
    eligible: wallet.seasonEligibleStage,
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
      _signMissed = false;
      _sign = 0;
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

  void _openGate() {
    if (_opening) {
      return;
    }
    if (SoriMotion.reduceMotion(context)) {
      setState(() => _finish(HanokRuinStep.gate));
      return;
    }
    setState(() => _opening = true);
  }

  Future<void> _enterYard() async {
    await _gate.forward(from: 0);
    // A reset during the walk returns the gate to its closed position.
    if (!mounted || !_opening) {
      return;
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
        unawaited(_speak(HanokRuinBookScene.syllable));
        setState(() {
          _joined = true;
          _finish(HanokRuinStep.book);
        });
      },
    );
  }

  /// The syllables of a sign, tapped in the order in which they are read, or
  /// one whole tag. [step] is saved after the last word.
  void _hang(HanokRuinStep step, List<String> words, String tile) {
    final word = words[_sign];
    final hung = _letters.join();
    if (hung == word || _letters.contains(tile)) {
      return;
    }
    if (!word.startsWith('$hung$tile')) {
      unawaited(_speak(word));
      setState(() => _signMissed = true);
      return;
    }
    setState(() {
      _signMissed = false;
      _letters.add(tile);
    });
    if ('$hung$tile' != word) {
      return;
    }
    unawaited(_speak(word));
    _join?.cancel();
    _join = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _letters.clear();
        if (_sign + 1 < words.length) {
          _sign++;
        } else {
          _sign = 0;
          _finish(step);
        }
      });
    });
  }

  Future<void> _speak(String korean) async {
    try {
      await SoriSpeech.speak(korean);
    } catch (_) {
      // The speaker button next to the word offers another attempt.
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

  /// Leaves what was just finished and shows what comes next.
  void _goOn() => setState(() => _showResult = false);

  HanokStageCopy? _copy(BuildContext context, int stage) => hanokRuinResultCopy(
    AppL10n.of(context),
    stage,
    construction: _construction,
    language: Localizations.localeOf(context).languageCode,
  );

  /// The finished wall stays until the learner turns to the next plot.
  void _finishWall(HanokRuinStep step) {
    _showResult = true;
    _work(step);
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
    if (_copy(context, journey.stage) == null) {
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
    final estate = journey.site != HanokRuinSite.sarangchae;
    try {
      if (estate && _unsavedSteps.isNotEmpty) {
        // The ledger opens a new house only on a plot that is known as ready.
        await _save();
      }
      result =
          await (widget.buildNext ??
              () => YeopjeonService.buildNext(
                estate ? YeopjeonBuilding.estate : YeopjeonBuilding.sarangchae,
              ))();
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
    final wallet = _wallet;
    setState(() {
      _estate = true;
      _voiceStage = null;
      _near = still;
      _plot = wallet == null
          ? HanokRuinPlot.sarangchae
          : HanokRuinPlot.of(_journey(wallet).site);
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
    final word = speaking ? _copy(context, journey.stage) : null;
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
        panelShare: word == null ? .62 : .76,
        panel: word == null
            ? _RuinPanel(view: view, busy: _busy || _opening)
            : _VoicePanel(
                key: ValueKey('hanok-ruin-voice-$_voiceAttempt'),
                word: word,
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
              owned: journey.owned,
              current: HanokRuinPlot.of(journey.site),
              selected: _plot,
              onSelected: (plot) => setState(() => _plot = plot),
            )
          else ...[
            // Keeps one element through the gate, so the yard never reloads.
            ExcludeSemantics(
              excluding: atGate || reading,
              child: HanokRuinPicture(
                name: atGate ? 'm0' : journey.picture,
                semanticLabel: title,
              ),
            ),
            if (atGate)
              FadeTransition(
                opacity: ReverseAnimation(_gate),
                child: HanokRuinGateScene(
                  opening: _opening,
                  onOpened: () => unawaited(_enterYard()),
                  semanticLabel: title,
                ),
              ),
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
            // old book on its desk, a plot that is ready for a house, the spot
            // where a box stood a moment ago and rain that does not wet it.
            if (!reading &&
                (journey.phase == HanokRuinPhase.desk ||
                    journey.phase == HanokRuinPhase.firstLesson ||
                    journey.nextStep == HanokRuinStep.changgoBox ||
                    journey.nextStep == HanokRuinStep.jungmunMemory ||
                    journey.nextStep == HanokRuinStep.araeMemory))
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
        onAction: _openGate,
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
      HanokRuinPhase.clearing => _clearingView(t, journey),
      HanokRuinPhase.moment => _momentView(t, journey),
      HanokRuinPhase.firstLesson when journey.site == HanokRuinSite.changgo =>
        _RuinView(
          title: t.hanokChanggoReadyTitle,
          term: '터',
          gloss: t.hanokChanggoReadyGloss,
          body: t.hanokChanggoReadyBody,
          note: t.hanokRuinStudyHint,
          action: t.hanokRuinStudy,
          onAction: widget.onStudy,
        ),
      HanokRuinPhase.firstLesson
          when journey.site == HanokRuinSite.jungmunganchae =>
        _RuinView(
          title: t.hanokJungmunReadyTitle,
          term: '길',
          gloss: t.hanokJungmunReadyGloss,
          body: t.hanokJungmunReadyBody,
          note: t.hanokRuinStudyHint,
          action: t.hanokRuinStudy,
          onAction: widget.onStudy,
        ),
      HanokRuinPhase.firstLesson when journey.site == HanokRuinSite.araechae =>
        _RuinView(
          title: t.hanokAraeReadyTitle,
          term: '우물',
          gloss: t.hanokAraeReadyGloss,
          body: t.hanokAraeReadyBody,
          note: t.hanokRuinStudyHint,
          action: t.hanokRuinStudy,
          onAction: widget.onStudy,
        ),
      HanokRuinPhase.firstLesson
          when journey.site == HanokRuinSite.southPrivy =>
        _RuinView(
          title: t.hanokPrivyReadyTitle,
          term: '앞마당',
          gloss: t.hanokPrivyReadyGloss,
          body: t.hanokPrivyReadyBody,
          note: t.hanokRuinStudyHint,
          action: t.hanokRuinStudy,
          onAction: widget.onStudy,
        ),
      HanokRuinPhase.firstLesson when journey.site == HanokRuinSite.anchae =>
        _RuinView(
          title: t.hanokAnchaeReadyTitle,
          term: '집터',
          gloss: t.hanokAnchaeReadyGloss,
          body: t.hanokAnchaeReadyBody,
          note: t.hanokRuinStudyHint,
          action: t.hanokRuinStudy,
          onAction: widget.onStudy,
        ),
      HanokRuinPhase.firstLesson
          when journey.site == HanokRuinSite.anchaeStore =>
        _RuinView(
          title: t.hanokStoreReadyTitle,
          term: '곳간채',
          gloss: t.hanokStoreReadyGloss,
          body: t.hanokStoreReadyBody,
          note: t.hanokRuinStudyHint,
          action: t.hanokRuinStudy,
          onAction: widget.onStudy,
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
      HanokRuinPhase.wall => switch (journey.site) {
        HanokRuinSite.sarangchae => _wallView(t, journey),
        _ => _changgoWallView(t, journey),
      },
      HanokRuinPhase.finished => _RuinView(
        title: switch (journey.site) {
          HanokRuinSite.araechae => t.hanokAraeNextTitle,
          HanokRuinSite.southPrivy => t.hanokPrivyNextTitle,
          HanokRuinSite.anchae => t.hanokAnchaeNextTitle,
          HanokRuinSite.anchaeStore => t.hanokStoreNextTitle,
          _ => t.hanokJungmunNextTitle,
        },
        body: switch (journey.site) {
          HanokRuinSite.araechae => t.hanokAraeNextBody,
          HanokRuinSite.southPrivy => t.hanokPrivyNextBody,
          HanokRuinSite.anchae => t.hanokAnchaeNextBody,
          HanokRuinSite.anchaeStore => t.hanokStoreNextBody,
          _ => t.hanokJungmunNextBody,
        },
        action: journey.hasNextSite
            ? t.hanokRuinSyllableAction
            : t.hanokRuinStudy,
        onAction: journey.hasNextSite ? _goOn : widget.onStudy,
      ),
    };
  }

  _RuinView _clearingView(AppL10n t, HanokRuinJourney journey) {
    final step = journey.nextStep!;
    void work() => _work(step);
    return switch (step) {
      HanokRuinStep.changgoStones => _RuinView(
        title: t.hanokChanggoStonesTitle,
        term: '덩굴',
        gloss: t.hanokChanggoStonesGloss,
        body: t.hanokChanggoStonesBody,
        action: t.hanokChanggoStonesButton,
        onAction: work,
      ),
      HanokRuinStep.changgoGround => _RuinView(
        title: t.hanokChanggoGroundTitle,
        term: '두꺼비',
        gloss: t.hanokChanggoGroundGloss,
        body: t.hanokChanggoGroundBody,
        action: t.hanokChanggoGroundButton,
        onAction: work,
      ),
      HanokRuinStep.jungmunTiles => _RuinView(
        title: t.hanokJungmunTilesTitle,
        body: t.hanokJungmunTilesBody,
        action: t.hanokJungmunTilesButton,
        onAction: work,
      ),
      HanokRuinStep.jungmunBranches => _RuinView(
        title: t.hanokJungmunBranchesTitle,
        term: '소리',
        gloss: t.hanokJungmunBranchesGloss,
        body: t.hanokJungmunBranchesBody,
        action: t.hanokJungmunBranchesButton,
        onAction: work,
      ),
      HanokRuinStep.jungmunPath => _RuinView(
        title: t.hanokJungmunPathTitle,
        term: '가지',
        gloss: t.hanokJungmunPathGloss,
        body: t.hanokJungmunPathBody,
        action: t.hanokJungmunPathButton,
        onAction: work,
      ),
      HanokRuinStep.araeWell => _RuinView(
        title: t.hanokAraeWellTitle,
        body: t.hanokAraeWellBody,
        action: t.hanokAraeWellButton,
        onAction: work,
      ),
      HanokRuinStep.araeGrass => _RuinView(
        title: t.hanokAraeGrassTitle,
        term: '메아리',
        gloss: t.hanokAraeGrassGloss,
        body: t.hanokAraeGrassBody,
        action: t.hanokAraeGrassButton,
        onAction: work,
      ),
      HanokRuinStep.privyHurry => _RuinView(
        title: t.hanokPrivyHurryTitle,
        term: '화장실이 어디예요?',
        gloss: t.hanokPrivyHurryGloss,
        speak: '화장실이 어디예요?',
        body: t.hanokPrivyHurryBody,
        action: t.hanokPrivyHurryButton,
        onAction: work,
      ),
      HanokRuinStep.privyGrass => _RuinView(
        title: t.hanokPrivyGrassTitle,
        term: '구석',
        gloss: t.hanokPrivyGrassGloss,
        body: t.hanokPrivyGrassBody,
        action: t.hanokPrivyGrassButton,
        onAction: work,
      ),
      HanokRuinStep.anchaeHello => _RuinView(
        title: t.hanokAnchaeHelloTitle,
        term: '계세요?',
        gloss: t.hanokAnchaeHelloGloss,
        speak: '계세요?',
        body: t.hanokAnchaeHelloBody,
        action: t.hanokAnchaeHelloButton,
        onAction: work,
      ),
      HanokRuinStep.anchaeGrass => _RuinView(
        title: t.hanokAnchaeGrassTitle,
        term: '안마당',
        gloss: t.hanokAnchaeGrassGloss,
        body: t.hanokAnchaeGrassBody,
        action: t.hanokAnchaeGrassButton,
        onAction: work,
      ),
      HanokRuinStep.storeGrass => _RuinView(
        title: t.hanokStoreGrassTitle,
        term: '맞은편',
        gloss: t.hanokStoreGrassGloss,
        body: t.hanokStoreGrassBody,
        action: t.hanokStoreGrassButton,
        onAction: work,
      ),
      _ => _RuinView(
        title: t.hanokChanggoVinesTitle,
        body: t.hanokChanggoVinesBody,
        action: t.hanokChanggoVinesButton,
        onAction: work,
      ),
    };
  }

  _RuinView _momentView(AppL10n t, HanokRuinJourney journey) {
    final step = journey.nextStep!;
    void finish() => setState(() => _finish(step));
    return switch (step) {
      HanokRuinStep.changgoBox => _RuinView(
        title: t.hanokChanggoBoxTitle,
        body: t.hanokChanggoBoxBody,
        action: t.hanokChanggoBoxButton,
        onAction: finish,
      ),
      HanokRuinStep.changgoPouch => _RuinView(
        title: t.hanokChanggoPouchTitle,
        body: t.hanokChanggoPouchBody,
        action: t.hanokChanggoPouchButton,
        onAction: finish,
      ),
      HanokRuinStep.jungmunTags => _tagsView(t),
      HanokRuinStep.jungmunGatekeeper => _gatekeeperView(t, finish),
      HanokRuinStep.jungmunAsk => _RuinView(
        title: t.hanokJungmunAskTitle,
        term: '들어가도 될까요?',
        speak: '들어가도 될까요?',
        body: t.hanokJungmunAskBody,
        action: t.hanokJungmunAskButton,
        onAction: finish,
      ),
      HanokRuinStep.jungmunMemory => _RuinView(
        title: t.hanokJungmunMemoryTitle,
        body: t.hanokJungmunMemoryBody,
        action: t.hanokChanggoBoxButton,
        onAction: finish,
      ),
      HanokRuinStep.jungmunRest => _RuinView(
        title: t.hanokJungmunRestTitle,
        body: t.hanokJungmunRestBody,
        action: t.hanokRuinSyllableAction,
        onAction: () {
          // What comes next stays on screen until the learner turns to it.
          _showResult = true;
          finish();
        },
      ),
      HanokRuinStep.araeSchedule => _scheduleView(t, finish),
      HanokRuinStep.araeMemory => _RuinView(
        title: t.hanokAraeMemoryTitle,
        body: t.hanokAraeMemoryBody,
        action: t.hanokChanggoBoxButton,
        onAction: finish,
      ),
      HanokRuinStep.araeTalk => _RuinView(
        title: t.hanokAraeTalkTitle,
        term: '아직 몰라요.',
        gloss: t.hanokAraeTalkGloss,
        speak: '아직 몰라요.',
        body: t.hanokAraeTalkBody,
        action: t.hanokAraeTalkButton,
        onAction: finish,
      ),
      HanokRuinStep.araeRest => _RuinView(
        title: t.hanokAraeRestTitle,
        body: t.hanokAraeRestBody,
        action: t.hanokRuinSyllableAction,
        onAction: () {
          _showResult = true;
          finish();
        },
      ),
      HanokRuinStep.privyBoast => _RuinView(
        title: t.hanokPrivyBoastTitle,
        term: '괜찮아요?',
        gloss: t.hanokPrivyBoastGloss,
        speak: '괜찮아요?',
        body: t.hanokPrivyBoastBody,
        action: t.hanokPrivyBoastButton,
        onAction: finish,
      ),
      HanokRuinStep.privyAdvice => _adviceView(t, finish),
      HanokRuinStep.privyKnock => _knockView(t, finish),
      HanokRuinStep.privyRest => _RuinView(
        title: t.hanokPrivyRestTitle,
        body: t.hanokPrivyRestBody,
        action: t.hanokRuinSyllableAction,
        onAction: () {
          _showResult = true;
          finish();
        },
      ),
      HanokRuinStep.anchaeLaugh => _laughView(t, finish),
      HanokRuinStep.anchaeSun => _RuinView(
        title: t.hanokAnchaeSunTitle,
        body: t.hanokAnchaeSunBody,
        action: t.hanokAnchaeSunButton,
        onAction: finish,
      ),
      HanokRuinStep.anchaeAsk => _heardView(t, finish),
      HanokRuinStep.anchaeFamily => _familyView(t, finish),
      HanokRuinStep.anchaeName => _RuinView(
        title: t.hanokAnchaeNameTitle,
        body: t.hanokAnchaeNameBody,
        action: t.hanokRuinSyllableAction,
        onAction: () {
          _showResult = true;
          finish();
        },
      ),
      HanokRuinStep.storeKnot => _knotView(t, finish),
      HanokRuinStep.storeSeeds => _seedsView(t, finish),
      HanokRuinStep.storeBloom => _bloomView(t, finish),
      HanokRuinStep.storeWonder => _RuinView(
        title: t.hanokStoreWonderTitle,
        body: t.hanokStoreWonderBody,
        action: t.hanokRuinSyllableAction,
        onAction: () {
          _showResult = true;
          finish();
        },
      ),
      _ => _signsView(t),
    };
  }

  /// A question at the gate, then the sentence that asks for it once more.
  _RuinView _gatekeeperView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokJungmunGatekeeperTitle,
    lines: [
      (
        '누구예요?',
        t.hanokJungmunGatekeeperWho,
        t.hanokJungmunGatekeeperBody,
        t.hanokJungmunGatekeeperButton,
      ),
      (
        '다시 말해 주세요.',
        t.hanokJungmunGatekeeperAgain,
        t.hanokJungmunGatekeeperWind,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// Dokkaebi's schedule names no time and then no day.
  _RuinView _scheduleView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokAraeScheduleTitle,
    lines: [
      (
        '몇 시예요?',
        t.hanokAraeScheduleTime,
        t.hanokAraeScheduleBody,
        t.hanokAraeScheduleButton,
      ),
      (
        '무슨 요일이에요?',
        t.hanokAraeScheduleDay,
        t.hanokAraeScheduleDayBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// What helps, and what to leave alone for now.
  _RuinView _adviceView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokPrivyAdviceTitle,
    lines: [
      (
        '따뜻한 물을 마셔 보세요.',
        t.hanokPrivyAdviceGloss,
        t.hanokPrivyAdviceBody,
        t.hanokPrivyAdviceButton,
      ),
      (
        '차가운 건 먹으면 안 돼요.',
        t.hanokPrivyColdGloss,
        t.hanokPrivyColdBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// A closed door is asked first, and it answers.
  _RuinView _knockView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokPrivyKnockTitle,
    lines: [
      (
        '안에 누구 있어요?',
        t.hanokPrivyKnockGloss,
        t.hanokPrivyKnockBody,
        t.hanokPrivyKnockButton,
      ),
      (
        '사람 있어요!',
        t.hanokPrivyBusyGloss,
        t.hanokPrivyBusyBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// What was heard, and what nobody knows yet.
  _RuinView _laughView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokAnchaeLaughTitle,
    lines: [
      (
        '웃음소리가 들려요.',
        t.hanokAnchaeLaughGloss,
        t.hanokAnchaeLaughBody,
        t.hanokAnchaeLaughButton,
      ),
      (
        '누군지 몰라요.',
        t.hanokAnchaeSlowGloss,
        t.hanokAnchaeSlowBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// A question about the past, and a mistake put right.
  _RuinView _heardView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokAnchaeAskTitle,
    lines: [
      (
        '들은 적이 있어요?',
        t.hanokAnchaeAskGloss,
        t.hanokAnchaeAskBody,
        t.hanokAnchaeAskButton,
      ),
      (
        '제가 잘못 말했어요.',
        t.hanokAnchaeSorryGloss,
        t.hanokAnchaeSorryBody,
        t.hanokAnchaeSorryButton,
      ),
    ],
    finish: finish,
  );

  /// The same knot, but not a name for the sender.
  _RuinView _knotView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokStoreKnotTitle,
    lines: [
      (
        '같은 매듭이에요.',
        t.hanokStoreKnotGloss,
        t.hanokStoreKnotBody,
        t.hanokStoreKnotButton,
      ),
      (
        '누가 보냈는지는 몰라요.',
        t.hanokStoreSenderGloss,
        t.hanokStoreSenderBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// News first, then only seeds. Who left them stays open.
  _RuinView _seedsView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokStoreSeedsTitle,
    lines: [
      (
        '처음에는 소식이 왔어요.',
        t.hanokStoreSeedsGloss,
        t.hanokStoreSeedsBody,
        t.hanokStoreSeedsButton,
      ),
      (
        '그 뒤로는 꽃씨만 왔어요.',
        t.hanokStoreSpringGloss,
        t.hanokStoreSpringBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// What the learner saw, told in order.
  _RuinView _bloomView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokStoreBloomTitle,
    lines: [
      (
        '씨앗을 심고 나서 물을 줬어요.',
        t.hanokStoreBloomGloss,
        t.hanokStoreBloomBody,
        t.hanokStoreBloomButton,
      ),
      (
        '봄이 오자마자 꽃이 폈어요.',
        t.hanokStoreFlowerGloss,
        t.hanokStoreFlowerBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// The child asks, and answers her own question.
  _RuinView _familyView(AppL10n t, VoidCallback finish) => _talkView(
    title: t.hanokAnchaeFamilyTitle,
    lines: [
      (
        '너는 가족이 있어?',
        t.hanokAnchaeFamilyGloss,
        t.hanokAnchaeFamilyBody,
        t.hanokAnchaeFamilyButton,
      ),
      (
        '그럼 내가 네 가족 하면 되겠다.',
        t.hanokAnchaePromiseGloss,
        t.hanokAnchaePromiseBody,
        t.hanokRuinSyllableAction,
      ),
    ],
    finish: finish,
  );

  /// Two sentences on one title, each with its meaning, the situation and the
  /// button that says it.
  _RuinView _talkView({
    required String title,
    required List<(String, String, String, String)> lines,
    required VoidCallback finish,
  }) {
    final (korean, meaning, body, action) = lines[_sign];
    return _RuinView(
      title: title,
      term: korean,
      gloss: meaning,
      speak: korean,
      body: body,
      action: action,
      onAction: () {
        if (_sign + 1 < lines.length) {
          setState(() => _sign++);
          return;
        }
        _sign = 0;
        finish();
      },
    );
  }

  _RuinView _tagsView(AppL10n t) => _wordsView(
    step: HanokRuinStep.jungmunTags,
    words: _tagWords,
    title: t.hanokJungmunTagsTitle,
    body: _signMissed ? t.hanokJungmunTagsRetry : t.hanokJungmunTagsBody,
    meaning: switch (_sign) {
      0 => t.hanokJungmunTagGate,
      1 => t.hanokJungmunTagRoom,
      2 => t.hanokJungmunReadyGloss,
      _ => t.hanokJungmunTagYard,
    },
    // Not in the order in which they are asked for.
    tiles: const ['길', '마당', '문', '방'],
    placed: {..._tagWords.take(_sign), ..._letters},
  );

  _RuinView _signsView(AppL10n t) => _wordsView(
    step: HanokRuinStep.changgoSigns,
    words: _signWords,
    title: t.hanokChanggoSignsTitle,
    body: _signMissed ? t.hanokChanggoSignsAgain : t.hanokChanggoSignsBody,
    meaning: switch (_sign) {
      0 => t.hanokChanggoSignWood,
      1 => t.hanokChanggoSignTool,
      _ => t.hanokChanggoSignFloor,
    },
    tiles: _signWords[_sign].split('').reversed.toList(),
    placed: _letters,
  );

  _RuinView _wordsView({
    required HanokRuinStep step,
    required List<String> words,
    required String title,
    required String body,
    required String meaning,
    required List<String> tiles,
    required Set<String> placed,
  }) {
    final solved = words.take(
      _letters.join() == words[_sign] ? _sign + 1 : _sign,
    );
    return _RuinView(
      title: title,
      term: solved.isEmpty ? null : solved.join(' · '),
      body: body,
      note: AppL10n.of(context).hanokChanggoSignsMeaning(meaning),
      speak: words[_sign],
      letters: [for (final tile in tiles) (tile, tile)],
      placed: placed,
      onLetter: (tile) => _hang(step, words, tile),
    );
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
      many: hanokRuinSeveralPieces(journey.stage),
      action: missing > 0
          ? t.hanokRuinStudy
          : hanokRuinSeveralPieces(journey.stage)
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
    final copy = _copy(context, journey.stage);
    final (action, onAction) = switch (journey) {
      HanokRuinJourney(complete: true, site: HanokRuinSite.sarangchae) => (
        t.hanokRuinWallGo,
        () => setState(() => _finish(HanokRuinStep.wallStones)),
      ),
      HanokRuinJourney(:final waitingMoment?) => (
        switch (waitingMoment) {
          HanokRuinStep.changgoPouch => t.hanokChanggoOpen,
          HanokRuinStep.jungmunTags => t.hanokJungmunTagsGo,
          HanokRuinStep.jungmunGatekeeper => t.hanokJungmunGatekeeperGo,
          HanokRuinStep.jungmunAsk => t.hanokJungmunAskGo,
          HanokRuinStep.araeSchedule => t.hanokAraeScheduleGo,
          HanokRuinStep.araeMemory => t.hanokAraeMemoryGo,
          HanokRuinStep.araeTalk => t.hanokAraeTalkGo,
          HanokRuinStep.privyBoast => t.hanokPrivyBoastGo,
          HanokRuinStep.privyAdvice => t.hanokPrivyAdviceGo,
          HanokRuinStep.privyKnock => t.hanokPrivyKnockGo,
          HanokRuinStep.anchaeLaugh => t.hanokAnchaeLaughGo,
          HanokRuinStep.anchaeSun => t.hanokAnchaeSunGo,
          HanokRuinStep.anchaeAsk => t.hanokAnchaeAskGo,
          HanokRuinStep.anchaeFamily => t.hanokAnchaeFamilyGo,
          HanokRuinStep.storeKnot => t.hanokStoreKnotGo,
          HanokRuinStep.storeSeeds => t.hanokStoreSeedsGo,
          HanokRuinStep.storeBloom => t.hanokStoreBloomGo,
          _ => t.hanokRuinSyllableAction,
        },
        _goOn,
      ),
      HanokRuinJourney(complete: true) => (t.hanokRuinSyllableAction, _goOn),
      HanokRuinJourney(stageAvailable: true) => (
        t.hanokRuinNextMaterial,
        _goOn,
      ),
      HanokRuinJourney(stage: 1) => (t.hanokRuinStudyFirst, widget.onStudy),
      _ => (t.hanokRuinStudy, widget.onStudy),
    };
    return _RuinView(
      title: copy?.title ?? t.fiveTabsConstructionStage(journey.siteStage),
      term: copy?.term,
      gloss: copy?.gloss,
      body: copy?.body,
      note: onAction == widget.onStudy ? t.hanokRuinStudyHint : null,
      action: action,
      onAction: onAction,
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
          onAction: () => _finishWall(HanokRuinStep.wallDone),
        ),
        _ => _RuinView(
          title: t.hanokRuinWall3Title,
          term: '돌담',
          gloss: t.hanokRuinWall3Term,
          body: t.hanokRuinWall3Body,
          action: t.hanokRuinSyllableAction,
          onAction: _goOn,
        ),
      };

  _RuinView _changgoWallView(AppL10n t, HanokRuinJourney journey) =>
      switch (journey.wallCourses) {
        0 => _RuinView(
          title: t.hanokChanggoWall1Title,
          term: '두꺼비',
          gloss: t.hanokChanggoGroundGloss,
          body: t.hanokChanggoWall1Body,
          action: t.hanokChanggoWall1Button,
          onAction: () => _work(HanokRuinStep.changgoWallStones),
        ),
        1 => _RuinView(
          title: t.hanokChanggoWall2Title,
          body: t.hanokChanggoWall2Body,
          action: t.hanokChanggoWall2Button,
          onAction: () => _finishWall(HanokRuinStep.changgoWallDone),
        ),
        _ => _RuinView(
          title: t.hanokChanggoWall3Title,
          term: '담',
          gloss: t.hanokChanggoWall3Gloss,
          body: t.hanokChanggoWall3Body,
          action: t.hanokRuinSyllableAction,
          onAction: _goOn,
        ),
      };

  _RuinView _plotView(AppL10n t, HanokRuinJourney journey) {
    final plot = _plot;
    final owned = journey.owned;
    final first = plot == HanokRuinPlot.sarangchae;
    final current = plot == HanokRuinPlot.of(journey.site);
    final done = plot.isComplete(owned);
    final room = first && done;
    return _RuinView(
      title: hanokRuinPlotName(t, plot),
      term: plot.korean,
      body: plot == HanokRuinPlot.gate
          ? t.hanokRuinPlotGate
          : done
          ? (first ? t.hanokRuinPlotDone : t.hanokRuinPlotStands)
          : plot.built(owned) > 0
          ? t.hanokRuinPlotBuilding
          : current
          ? (first ? t.hanokRuinPlotStart : t.hanokRuinPlotNext)
          : t.hanokRuinPlotEmpty(plot.index + 1, HanokRuinPlot.plotCount),
      note: current || plot.built(owned) > 0
          ? t.hanokRuinPlotStages(
              plot.built(owned),
              plot.building!.stageCount,
            )
          : null,
      link: t.cultureStoriesTitle,
      onLink: widget.onStories,
      action: room ? t.hanokRuinRoom : null,
      onAction: room ? widget.onRoom : null,
    );
  }
}
