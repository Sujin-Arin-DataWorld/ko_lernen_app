import '../services/haptic_service.dart';
import '../widgets/sori/game_result_recovery.dart';
import '../widgets/sori/study_evidence_recovery.dart';
import '../widgets/sori/game_reward.dart';
import '../widgets/course_game_result.dart';
import '../models/sori_stage_progression.dart';

import 'dart:math';

import 'package:flutter/material.dart';

import '../models/vocab.dart';
import '../models/feedback_completion.dart';
import '../models/learner_level.dart';
import '../services/data_loader.dart';
import '../services/vocab_deck_source.dart';
import '../services/analytics_service.dart';
import '../services/quest_abandon_tracker.dart';
import '../services/learner_level_selection.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/sori/tokens.dart';
import '../widgets/sori/mascot_preference.dart';
import '../widgets/sori/card.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/celebration.dart';
import '../widgets/sori/content_feedback_card.dart';
import '../widgets/sori/chip.dart';
import '../widgets/sori/chrome_row.dart';
import '../widgets/sori/speakable.dart';
import '../widgets/sori/chosung_hint.dart';
import '../widgets/sori/sori_icon.dart';
import '../widgets/sori/score_pop.dart';
import '../widgets/sori/level_filter_bar.dart';
import '../widgets/sori/mascot.dart';
import '../widgets/sori/progress.dart';
import '../widgets/sori/sheet.dart';
import '../widgets/sori/wordbook_add.dart';
import '../widgets/sori/screen_coach.dart';
import '../widgets/sori/spotlight_coach.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/responsive.dart';
import '../widgets/sori/text_field.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/hangul_composer.dart';
import '../widgets/app_error.dart';
import '../widgets/app_loading.dart';
import '../widgets/sori/empty_state.dart';

// 화면 자판 배열. 자음 + 모음.
//
// 2026-08-12: 모음이 없어서 정답을 만들 수가 없었다("모음 클릭하는게 없어" —
// Jin). 자음만 있던 시절엔 ㅅ·ㅈ 을 눌러도 "ㅅㅈ" 이 될 뿐이라 채점
// (`답 == _card.korean`)을 통과할 방법이 아예 없었다. 모음 추가와
// HangulComposer 조합이 **함께** 있어야 ㅅ→ㅏ→ㅈ→ㅏ→ㅇ = "사장" 이 된다.
//
// 쌍자음(ㄲ·ㄸ·ㅃ·ㅆ·ㅉ)은 넣지 않았다 — 키가 5개 늘면 좁은 폰에서 줄이 밀리고,
// 초성이 쌍자음인 단어는 소수라 시스템 키보드로 입력할 수 있다. 필요해지면
// 여기만 늘리면 된다(조합기는 이미 쌍자음을 처리한다).
const List<String> _consonantPadKeys = [
  'ㄱ',
  'ㄴ',
  'ㄷ',
  'ㄹ',
  'ㅁ',
  'ㅂ',
  'ㅅ',
  'ㅇ',
  'ㅈ',
  'ㅊ',
  'ㅋ',
  'ㅌ',
  'ㅍ',
  'ㅎ',
];

const List<String> _vowelPadKeys = [
  'ㅏ',
  'ㅑ',
  'ㅓ',
  'ㅕ',
  'ㅗ',
  'ㅛ',
  'ㅜ',
  'ㅠ',
  'ㅡ',
  'ㅣ',
  'ㅐ',
  'ㅔ',
];

enum _State { waiting, correct, wrong }

class ChosungQuizScreen extends StatefulWidget {
  const ChosungQuizScreen({
    super.key,
    List<Vocab>? deck,
    this.source,
    this.courseWordPractice = false,
    this.courseArcade = false,
    this.vocabLoader,
  }) : assert(deck == null || source == null),
       _deck = deck;

  /// Optional notebook / pack subset. Production library play leaves this null.
  final List<Vocab>? _deck;
  final VocabDeckSource? source;
  final bool courseWordPractice;
  final bool courseArcade;
  List<Vocab>? get deck => source?.chosung ?? _deck;

  /// Optional deterministic seam. Production keeps [DataLoader.loadVocab].
  final Future<List<Vocab>> Function()? vocabLoader;

  static bool supports(Vocab word) =>
      word.korean.trim().isNotEmpty &&
      word.korean.runes.every((c) => (c >= 0xAC00 && c <= 0xD7A3) || c == 0x20);

  @override
  State<ChosungQuizScreen> createState() => _ChosungQuizScreenState();
}

class _ChosungQuizScreenState extends State<ChosungQuizScreen>
    with
        ScreenCoachMixin<ChosungQuizScreen>,
        WidgetsBindingObserver,
        GameResultRecovery<ChosungQuizScreen>,
        StudyEvidenceRecovery<ChosungQuizScreen> {
  int get _roundSize => (widget.courseArcade || widget.courseWordPractice)
      ? min(10, _deck.length)
      : 10;

  // ── 코치마크 타겟 ──
  final GlobalKey _quizCardKey = GlobalKey();
  final GlobalKey _levelRowKey = GlobalKey();
  final GlobalKey _inputFieldKey = GlobalKey();

  @override
  String get coachId => 'chosung';

  @override
  bool get coachReady => _deck.isNotEmpty;

  @override
  List<SpotlightStep> buildCoachSteps(BuildContext context) {
    final t = AppL10n.of(context);
    return [
      SpotlightStep(
        targetKey: _quizCardKey,
        title: t.coachChosungStep1Title,
        body: t.coachChosungStep1Body,
        icon: Icons.grid_view_rounded,
      ),
      SpotlightStep(
        targetKey: _levelRowKey,
        title: t.coachChosungStep2Title,
        body: t.coachChosungStep2Body,
        icon: Icons.tune_rounded,
      ),
      SpotlightStep(
        targetKey: _inputFieldKey,
        title: t.coachChosungStep3Title,
        body: t.coachChosungStep3Body,
        icon: Icons.keyboard_rounded,
      ),
    ];
  }

  List<Vocab> _deck = [];
  Map<String, int> _levelCounts = const {};
  bool _loading = true;
  bool _loadFailed = false;
  int _presentation = 0;
  int _loadGeneration = 0;
  int _idx = 0;
  int _correct = 0;
  int _wrong = 0;
  _State _state = _State.waiting;
  String _level = 'A1';
  // v2 (2026-05-29): 초성+모음 모드 추가 — 사용자가 너무 어렵다고 피드백.
  // 기본은 chosungVowel(쉬움) — 모음 보이면 추측 가능. 토글로 hard 모드 선택 가능.
  HintMode _mode = HintMode.chosungVowel;

  // Round tracking
  int _roundIndex = 0; // 0..roundSize-1
  int _roundCorrect = 0;
  int _combo = 0; // 연속 정답 (도파민 루프)
  final List<int> _roundDurationsMs = [];
  DateTime? _questionStart;
  DateTime? _lifecyclePauseStarted;
  bool _roundComplete = false;
  bool _roundNewBest = false;
  GameOutcome? _roundOutcome;
  final FeedbackCompletionSlot _feedbackCompletion = FeedbackCompletionSlot();
  late final QuestAbandonTracker _abandonTracker;

  final _ctrl = TextEditingController();
  final _focusNode = FocusNode();

  bool get _acceptsInput => studyEvidenceAcceptsInput && gameResultAcceptsInput;

  void _retireStudy() {
    retireStudyEvidence();
    retireGameResult();
  }

  bool _isCurrentQuestion(int presentation, Vocab card) =>
      _acceptsInput &&
      presentation == _presentation &&
      !_roundComplete &&
      _deck.isNotEmpty &&
      identical(_card, card);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _level =
        (widget.courseWordPractice || widget.courseArcade) &&
            widget.deck?.isNotEmpty == true
        ? widget.deck!.first.level.toUpperCase()
        : learnerLevelDisplayForStoredCode(Storage.userLevelCode);
    _load();
    scheduleCoach();
    Analytics.gameStarted(gameType: 'chosung', level: _level);
    _abandonTracker = QuestAbandonTracker(
      questType: 'chosung',
      lastStepReached: () => 'question_$_idx',
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        final pausedAt = _lifecyclePauseStarted;
        final questionStart = _questionStart;
        if (pausedAt != null && questionStart != null) {
          final now = DateTime.now();
          final overlapStart = pausedAt.isAfter(questionStart)
              ? pausedAt
              : questionStart;
          _questionStart = questionStart.add(now.difference(overlapStart));
        }
        _lifecyclePauseStarted = null;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _lifecyclePauseStarted ??= DateTime.now();
    }
  }

  Future<void> _load() async {
    final loadGeneration = ++_loadGeneration;
    ++_presentation;
    _feedbackCompletion.reset();
    resetGameResult();
    if (!_loading || _loadFailed) {
      setState(() {
        _loading = true;
        _loadFailed = false;
      });
    }
    late final List<Vocab> source;
    try {
      source =
          widget.deck ?? await (widget.vocabLoader ?? DataLoader.loadVocab)();
    } catch (_) {
      if (!mounted ||
          !studyEvidenceIsCurrent ||
          !gameResultAcceptsInput ||
          loadGeneration != _loadGeneration) {
        return;
      }
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
      return;
    }
    if (!mounted ||
        !studyEvidenceIsCurrent ||
        !gameResultAcceptsInput ||
        loadGeneration != _loadGeneration) {
      return;
    }
    final defaultLoadFailed =
        widget.deck == null &&
        widget.vocabLoader == null &&
        DataLoader.vocabError != null;
    if (defaultLoadFailed) {
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
      return;
    }
    // C1/C2 vocabulary is intentionally phrase-based. Spaces are rendered as
    // literal hint separators and remain typeable with the system keyboard
    // used above A2.
    final compatible = source.where(ChosungQuizScreen.supports).toList();
    final filtered =
        compatible
            .where(
              (v) => widget.deck != null || v.level.toUpperCase() == _level,
            )
            .toList()
          ..shuffle(Random());
    final levelCounts = {
      for (final level in LearnerLevel.values)
        level.display: compatible
            .where((v) => v.level.toUpperCase() == level.display)
            .length,
    };
    setState(() {
      _deck = filtered;
      _levelCounts = levelCounts;
      _loading = false;
      _loadFailed = false;
      _idx = 0;
      _correct = 0;
      _wrong = 0;
      _state = _State.waiting;
      _roundIndex = 0;
      _roundCorrect = 0;
      _roundDurationsMs.clear();
      _roundComplete = false;
      _roundNewBest = false;
      _roundOutcome = null;
    });
    _ctrl.clear();
    _questionStart = DateTime.now();
  }

  Future<void> _showLevelFilter(AppL10n t, int presentation) async {
    if (!_acceptsInput || presentation != _presentation) {
      return;
    }
    final next = await showSoriLevelFilterSheet(
      context: context,
      selected: _level,
      levels: LearnerLevel.values
          .map((level) => level.display)
          .toList(growable: false),
      allLabel: t.filterAll,
      countFor: (level) => _levelCounts[level] ?? 0,
    );
    if (!mounted ||
        next == null ||
        !_acceptsInput ||
        presentation != _presentation) {
      return;
    }
    setState(() => _level = next);
    await _load();
  }

  Future<void> _showModeSheet(AppL10n t, int presentation) async {
    if (!_acceptsInput || presentation != _presentation) {
      return;
    }
    await showSoriSheet<void>(
      context: context,
      builder: (sheetContext) {
        void closeCurrentSheet() {
          if (!sheetContext.mounted ||
              ModalRoute.of(sheetContext)?.isCurrent != true) {
            return;
          }
          Navigator.pop(sheetContext);
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SoriChip(
              key: const Key('chosung-mode-with-vowels'),
              label: t.chosungModeWithVowels,
              icon: Icons.lightbulb_outline,
              accent: SoriColors.warning,
              selected: _mode == HintMode.chosungVowel,
              variant: SoriChipVariant.soft,
              minInteractiveHeight: 48,
              onTap: () {
                if (_acceptsInput && presentation == _presentation) {
                  setState(() => _mode = HintMode.chosungVowel);
                }
                closeCurrentSheet();
              },
            ),
            const SizedBox(height: Spacing.sm),
            SoriChip(
              key: const Key('chosung-mode-initials-only'),
              label: t.chosungModeInitialsOnly,
              icon: Icons.flash_on_rounded,
              accent: SoriColors.danger,
              selected: _mode == HintMode.chosung,
              variant: SoriChipVariant.soft,
              minInteractiveHeight: 48,
              onTap: () {
                if (_acceptsInput && presentation == _presentation) {
                  setState(() => _mode = HintMode.chosung);
                }
                closeCurrentSheet();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _retryLoad(int presentation) async {
    if (!_acceptsInput || presentation != _presentation || !_loadFailed) {
      return;
    }
    if (widget.deck == null && widget.vocabLoader == null) {
      DataLoader.resetVocab();
    }
    await _load();
  }

  Vocab get _card => _deck[_idx % _deck.length];

  int _captureDurationMs() {
    final start = _questionStart;
    if (start == null) {
      return 0;
    }
    return DateTime.now().difference(start).inMilliseconds;
  }

  Future<void> _submit(int presentation) async {
    if (!_acceptsInput ||
        presentation != _presentation ||
        _roundComplete ||
        _state != _State.waiting ||
        _deck.isEmpty) {
      return;
    }
    final ans = _ctrl.text.trim();
    if (ans.isEmpty) {
      return;
    }
    final card = _card;
    final language = Localizations.localeOf(context).languageCode;
    final meaning = card.translationFor(language).trim().toLowerCase();
    const beefSpellings = {'쇠고기', '소고기'};
    final ok =
        ans == card.korean ||
        (buildChosungHintPlan(card.korean, _mode).fits(ans) &&
            ((beefSpellings.contains(card.korean) &&
                    beefSpellings.contains(ans)) ||
                (meaning.isNotEmpty &&
                    _deck.any(
                      (v) =>
                          v.korean == ans &&
                          v.translationFor(language).trim().toLowerCase() ==
                              meaning,
                    ))));
    // Capture answer time before persistence I/O. A rejected write retries the
    // same attempt, while this immutable sample is published only once.
    final durationMs = _captureDurationMs();
    final judgment = ++_presentation;
    final attempt = SrsReviewAttempt(id: card.korean, gotIt: ok);
    if (!widget.courseWordPractice && !await saveStudyEvidence(attempt.save)) {
      return;
    }
    if (!mounted ||
        !_isCurrentQuestion(judgment, card) ||
        _state != _State.waiting) {
      return;
    }
    setState(() {
      _roundDurationsMs.add(durationMs);
      _state = ok ? _State.correct : _State.wrong;
      if (ok) {
        _correct++;
        _roundCorrect++;
      } else {
        _wrong++;
      }
    });
    // 2.9 잔여 — 답 공개 직후(정/오답 무관) 정답 단어를 1회 자동으로 읽는다.
    // 카드 좌상단 인디케이터(_QuizCard)·탭 재생(SoriSpeakable)과 같은
    // word 텍스트를 쓰므로 in-flight dedupe 로 탭=정지 계약이 성립한다.
    SoriSpeech.speak(card.korean, voice: card.voice);
    // Persistenz + Haptik
    if (ok) {
      SoundService.correct();
      if (!widget.courseWordPractice) {
        Storage.incChosungCorrect();
      }
      _combo++;
      if (_combo >= 3) {
        SoundService.combo();
        ScorePop.show(
          context,
          AppL10n.of(context).comboPop(_combo),
          color: SoriColors.tiger,
        );
      }
    } else {
      SoundService.wrong();
      if (!widget.courseWordPractice) {
        Storage.incChosungWrong();
      }
      _combo = 0;
    }
    // 정답은 짧게(700ms) — 이미 맞은 걸 아는데 1.4s 대기는 체감상 "느리다".
    // 오답(1000ms)은 정답을 읽을 시간이 필요해 더 길게 유지한다.
    Future.delayed(
      Duration(milliseconds: ok ? 700 : 1000),
      () => _next(judgment),
    );
  }

  Future<void> _skip(int presentation) async {
    if (!_acceptsInput ||
        presentation != _presentation ||
        _roundComplete ||
        _state != _State.waiting ||
        _deck.isEmpty) {
      return;
    }
    final card = _card;
    final durationMs = _captureDurationMs();
    final judgment = ++_presentation;
    final attempt = SrsReviewAttempt(id: card.korean, gotIt: false);
    if (!widget.courseWordPractice && !await saveStudyEvidence(attempt.save)) {
      return;
    }
    if (!mounted ||
        !_isCurrentQuestion(judgment, card) ||
        _state != _State.waiting) {
      return;
    }
    setState(() {
      _roundDurationsMs.add(durationMs);
      _wrong++;
      _state = _State.wrong;
    });
    HapticService.selectionClick();
    // 2.9 잔여 — 스킵도 정답 공개이므로 동일하게 1회 자동으로 읽는다.
    SoriSpeech.speak(card.korean, voice: card.voice);
    if (!widget.courseWordPractice) {
      Storage.incChosungWrong();
    }
    _combo = 0;
    Future.delayed(const Duration(milliseconds: 1000), () => _next(judgment));
  }

  Future<void> _next(int presentation) async {
    if (!_acceptsInput ||
        presentation != _presentation ||
        _roundComplete ||
        _state == _State.waiting) {
      return;
    }
    final completedRound = _roundIndex + 1 >= _roundSize;
    if (completedRound) {
      final averageDurationMs = _roundDurationsMs.isEmpty
          ? 0
          : _roundDurationsMs.reduce((a, b) => a + b) ~/
                _roundDurationsMs.length;

      final finishingPresentation = ++_presentation;
      setState(() {
        _roundIndex = _roundSize;
        _state = _State.waiting;
        _roundComplete = true;
      });
      _ctrl.clear();
      _questionStart = null;
      // 라운드 종료 — XP 보상 + 개인 최고기록(정확도%).
      if (widget.courseWordPractice) {
        return;
      }
      final accuracy = _roundCorrect / _roundSize;
      final xp = _roundCorrect * 4;
      final outcome = await saveGameResult(
        gameId: 'chosung',
        xp: xp,
        score: (accuracy * 100).round(),
      );
      if (!mounted ||
          !studyEvidenceIsCurrent ||
          finishingPresentation != _presentation ||
          outcome == null) {
        return;
      }
      setState(() {
        _roundOutcome = outcome;
        _roundNewBest = outcome.isNewBest;
      });
      _feedbackCompletion.complete(
        () => FeedbackCompletion.chosung(
          contentLabel: AppL10n.of(context).gameChosungTitle,
          level: _level,
          correct: _roundCorrect,
          total: _roundSize,
          averageDurationMs: averageDurationMs,
        ),
      );
      Analytics.gameCompleted(
        gameType: 'chosung',
        result: accuracy >= 0.8 ? 'win' : 'lose',
        score: (accuracy * 100).round(),
      );
      _abandonTracker.markCompleted();

      // 정확도 ≥80% 때만 단청 별 burst (과한 축하 자제).
      if (accuracy >= 0.8) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_acceptsInput &&
              finishingPresentation == _presentation &&
              _roundComplete) {
            SoriCelebration.burst(context);
          }
        });
      }
      return;
    }
    setState(() {
      _presentation++;
      _idx++;
      _roundIndex++;
      _state = _State.waiting;
      _ctrl.clear();
    });
    _questionStart = DateTime.now();
    _focusNode.requestFocus();
  }

  void _startNewRound(int presentation) {
    if (!_acceptsInput ||
        presentation != _presentation ||
        !_roundComplete ||
        _feedbackCompletion.current == null) {
      return;
    }
    HapticService.selectionClick();
    _roundOutcome = null;
    _feedbackCompletion.reset();
    resetGameResult();
    setState(() {
      _presentation++;
      _idx++;
      _roundIndex = 0;
      _roundCorrect = 0;
      _roundDurationsMs.clear();
      _roundComplete = false;
      _state = _State.waiting;
    });
    _ctrl.clear();
    _questionStart = DateTime.now();
    _focusNode.requestFocus();
  }

  String? _recommendation(AppL10n t) {
    if (_roundDurationsMs.isEmpty || widget.courseArcade) return null;
    final accuracy = _roundCorrect / _roundSize;
    final levels = LearnerLevel.values.map((level) => level.display).toList();
    final idx = levels.indexOf(_level);
    if (accuracy >= 0.9 && idx < levels.length - 1) {
      return t.chosungRoundLevelUp(levels[idx + 1]);
    }
    if (accuracy < 0.5) {
      return t.chosungRoundReview(_level);
    }
    return t.chosungRoundKeepLevel(_level);
  }

  /// 화면 자판 전용 조합기. 시스템 키보드 입력은 [_syncComposer] 로 흡수한다.
  final _composer = HangulComposer();

  /// 사용자가 시스템 키보드로 직접 고쳤거나 다음 문항으로 넘어가며 _ctrl 이
  /// 비워졌으면, 조합 상태를 현재 텍스트에 맞춘다.
  ///
  /// 이 한 줄 덕분에 `_ctrl.clear()` 를 부르는 4곳(다음 문항·건너뛰기·라운드
  /// 초기화)을 따로 손보지 않아도 된다 — 어긋난 순간 다음 자판 입력에서 저절로
  /// 맞춰진다.
  void _syncComposer() {
    if (_composer.text != _ctrl.text) {
      _composer.resetTo(_ctrl.text);
    }
  }

  void _writeComposer() {
    final text = _composer.text;
    _ctrl.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _appendJamo(String jamo, int presentation) {
    if (!_acceptsInput ||
        presentation != _presentation ||
        _state != _State.waiting ||
        _roundComplete) {
      return;
    }
    _syncComposer();
    _composer.addJamo(jamo);
    _writeComposer();
  }

  void _backspaceJamo(int presentation) {
    if (!_acceptsInput ||
        presentation != _presentation ||
        _state != _State.waiting ||
        _roundComplete) {
      return;
    }
    _syncComposer();
    _composer.backspace();
    _writeComposer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _abandonTracker.dispose();
    _ctrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.courseWordPractice && _roundComplete) {
      return CourseGameResult(
        score: AppL10n.of(context).quizScore(_roundCorrect, _roundSize),
      );
    }
    final presentation = _presentation;
    final title = AppL10n.of(context).gameChosungTitle;
    final recovery =
        studyEvidenceRecoveryFrame(title) ?? gameResultRecoveryFrame(title);
    if (recovery != null) {
      return recovery;
    }
    final t = AppL10n.of(context);
    if (_loading) {
      return SoriStudyFrame(
        onLeave: _retireStudy,
        title: t.gameChosungTitle,
        padding: EdgeInsets.zero,
        child: Semantics(
          liveRegion: true,
          label: t.gameLoading,
          excludeSemantics: true,
          child: AppLoading(message: t.gameLoading),
        ),
      );
    }
    if (_loadFailed) {
      return SoriStudyFrame(
        onLeave: _retireStudy,
        title: t.gameChosungTitle,
        padding: EdgeInsets.zero,
        child: AppError(
          message: t.loadErrorTryAgain,
          onRetry: () => _retryLoad(presentation),
          messageLiveRegion: true,
        ),
      );
    }
    if (_deck.isEmpty) {
      return SoriStudyFrame(
        onLeave: _retireStudy,
        title: t.gameChosungTitle,
        padding: EdgeInsets.zero,
        child: SoriEmptyState(
          icon: Icons.abc_rounded,
          title: t.gameChosungTitle,
          body: t.chosungEmptyBody,
        ),
      );
    }

    final card = _card;
    final showPad = _level == 'PRE-A1' || _level == 'A1' || _level == 'A2';
    final roundPos =
        (_roundIndex.clamp(0, _roundSize)) + (_roundComplete ? 0 : 1);
    final roundProgress = _roundComplete
        ? 1.0
        : (_roundIndex / _roundSize).clamp(0.0, 1.0);

    return SoriStudyFrame(
      onLeave: _retireStudy,
      title: t.gameChosungTitle,
      homeEscape: SoriHomeEscape(
        confirmWhen:
            !_roundComplete && (_roundIndex > 0 || _state != _State.waiting),
      ),
      actions: [
        // Saving the revealed word preserves the lesson's contextual meaning.
        if (!widget.courseArcade || _state != _State.waiting)
          AddToWordbookButton(
            korean: card.korean,
            translationDe: card.german,
            translationEn: card.english,
            source: card.courseUnitId.isEmpty ? null : 'course_word',
            sourceUnitId: card.courseUnitId,
            audioVoice: card.voice,
            romanization: card.romanization,
            posDe: card.posDe,
            exampleKorean: card.exampleKorean,
            exampleDe: card.exampleGerman,
            compact: true,
          ),
      ],
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
      child: Column(
        children: [
          // 본문은 스크롤 가능 — autofocus 키보드 + 자음패드가 동시에 떠도
          // 하단 오버플로 없이 스크롤된다. 진행 바는 아래 고정.
          Expanded(
            child: SoriMinHeightScroll(
              minHeight: 0,
              fillViewport: true,
              intrinsic: false,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── 레벨 선택 ──────────────────────────────────────────
                  SoriChromeRow(
                    key: _levelRowKey,
                    onFilterTap:
                        widget.courseWordPractice || widget.courseArcade
                        ? null
                        : () => _showLevelFilter(t, presentation),
                    filterKey: const Key('chosung-level-selector'),
                    filterSemanticLabel: t.filterLevel,
                    meta: Semantics(
                      key: const ValueKey('chosung-round-status'),
                      label:
                          '${t.chosungCorrectCount(_correct)}. ${t.chosungWrongCount(_wrong)}. ${t.gameRoundProgress(roundPos, _roundSize)}',
                      child: Text(
                        '$_level · ${widget.courseArcade ? _deck.length : _levelCounts[_level] ?? 0}',
                        style: SoriTextTheme.of(context).meta,
                      ),
                    ),
                    trailing: IconButton(
                      key: const Key('chosung-mode-selector'),
                      tooltip: _mode == HintMode.chosungVowel
                          ? t.chosungModeWithVowels
                          : t.chosungModeInitialsOnly,
                      onPressed: () => _showModeSheet(t, presentation),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (_roundComplete) ...[
                    Builder(
                      builder: (context) {
                        final t = AppL10n.of(context);
                        return _RoundSummaryCard(
                          correct: _roundCorrect,
                          outcome: _roundOutcome,
                          total: _roundSize,
                          durationsMs: _roundDurationsMs,
                          earnedXp: _roundOutcome?.xpGained ?? 0,
                          isNewBest: _roundNewBest,
                          recommendation: _recommendation(t),
                          feedbackCompletion: _feedbackCompletion.current,
                          onContinue: () => _startNewRound(presentation),
                        );
                      },
                    ),
                  ] else ...[
                    // ── 카드 ─────────────────────────────────────────────
                    KeyedSubtree(
                      key: _quizCardKey,
                      child: _QuizCard(
                        word: card.korean,
                        voice: card.voice,
                        mode: _mode,
                        translation: card.translationFor(
                          Localizations.localeOf(context).languageCode,
                        ),
                        state: _state,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // ── 입력 ───────────────────────────────────────────────
                  if (!_roundComplete && _state == _State.waiting) ...[
                    Builder(
                      builder: (context) {
                        final t = AppL10n.of(context);
                        return Column(
                          children: [
                            SoriTextField(
                              fieldKey: _inputFieldKey,
                              controller: _ctrl,
                              focusNode: _focusNode,
                              autofocus: true,
                              textAlign: TextAlign.center,
                              hintText: t.chosungInputHint,
                              style: SoriTextTheme.of(context).caption.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                              onSubmitted: (_) => _submit(presentation),
                            ),
                            const SizedBox(height: Spacing.sm + 2),
                            Row(
                              children: [
                                Expanded(
                                  child: SoriButton.filled(
                                    label: t.chosungSubmitBtn,
                                    fullWidth: true,
                                    maxLines: 1,
                                    onTap: () => _submit(presentation),
                                  ),
                                ),
                                const SizedBox(width: Spacing.sm + 2),
                                Expanded(
                                  child: SoriButton.outlined(
                                    label: t.btnSkip,
                                    fullWidth: true,
                                    maxLines: 1,
                                    onTap: () => _skip(presentation),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    if (showPad) ...[
                      const SizedBox(height: 12),
                      _JamoPad(
                        onJamo: (jamo) => _appendJamo(jamo, presentation),
                        onBackspace: () => _backspaceJamo(presentation),
                      ),
                    ] else ...[
                      // 자판이 사라지는 게 고장처럼 보인다는 피드백
                      // ("B부터는 없다고 설명해줘야될것같아. 오류같잖아"
                      // — Jin, 2026-08-12). 의도된 난이도 설계라는 걸
                      // 한 줄로 알린다.
                      const SizedBox(height: 12),
                      Text(
                        AppL10n.of(context).chosungPadHiddenNote,
                        textAlign: TextAlign.center,
                        style: SoriTextTheme.of(context).caption.copyWith(
                          fontSize: 13.5,
                          color: SoriColors.darkTextMuted,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),

          // ── 진행 바 (하단 고정) ────────────────────────────────
          const SizedBox(height: 10),
          Semantics(
            label: t.gameRoundProgress(roundPos, _roundSize),
            value: '${(roundProgress * 100).round()}%',
            excludeSemantics: true,
            child: SoriProgressBar(
              value: roundProgress,
              thickness: 6,
              animated: true,
            ),
          ),
        ],
      ),
    );
  }
}

// ── 라운드 요약 카드 ──────────────────────────────────────────────────────────
class _RoundSummaryCard extends StatelessWidget {
  final GameOutcome? outcome;
  final int correct;
  final int total;
  final List<int> durationsMs;
  final int earnedXp;
  final bool isNewBest;
  final String? recommendation;
  final FeedbackCompletion? feedbackCompletion;
  final VoidCallback onContinue;

  const _RoundSummaryCard({
    this.outcome,
    required this.correct,
    required this.total,
    required this.durationsMs,
    required this.earnedXp,
    required this.isNewBest,
    required this.recommendation,
    required this.feedbackCompletion,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final s = SoriSurfaces.of(context);
    final feedbackScope = ContentFeedbackControllerScope.maybeOf(context);
    final accuracy = total == 0 ? 0 : ((correct / total) * 100).round();
    final avgSec = durationsMs.isEmpty
        ? '0.0'
        : (durationsMs.reduce((a, b) => a + b) / durationsMs.length / 1000)
              .toStringAsFixed(1);
    final accent = accuracy >= 80
        ? SoriColors.success
        : accuracy >= 50
        ? SoriColors.warning
        : SoriColors.danger;

    // 정확도에 따른 mascot emotion — 모두 PNG가 존재하는 4가지로만 매핑.
    final mascotEmotion = accuracy >= 80
        ? MascotEmotion.celebrate
        : accuracy >= 50
        ? MascotEmotion.surprised
        : MascotEmotion.worry;

    return Semantics(
      container: true,
      liveRegion: true,
      label: t.chosungRoundDoneTitle,
      child: SoriCard(
        variant: SoriCardVariant.hero,
        accent: accent,
        tinted: true,
        width: double.infinity,
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          children: [
            CompanionBuilder(
              builder: (context, kind) => accuracy >= 80
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Mascot(
                          kind: kind,
                          emotion: MascotEmotion.celebrate,
                          size: 76,
                          animate: true,
                        ),
                        const SizedBox(width: 8),
                        const Mascot(
                          kind: MascotKind.magpie,
                          emotion: MascotEmotion.celebrate,
                          size: 76,
                          animate: true,
                        ),
                      ],
                    )
                  : Mascot(
                      kind: kind,
                      emotion: mascotEmotion,
                      size: 88,
                      animate: true,
                    ),
              noneBuilder: (context) => Icon(
                accuracy >= 80
                    ? Icons.emoji_events_rounded
                    : Icons.insights_rounded,
                size: 82,
                color: accent,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              t.chosungRoundDoneTitle,
              style: SoriTextTheme.of(context).caption.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: accent,
              ),
            ),
            const SizedBox(height: Spacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Stat(label: t.chosungRoundAccuracy(accuracy), color: accent),
                  const SizedBox(width: Spacing.sm),
                  _Stat(label: t.chosungRoundAvgTime(avgSec), color: s.text),
                  const SizedBox(width: Spacing.sm),
                  if (outcome != null)
                    LearningRewardPresentation(
                      attempt: outcome?.attempt,
                      kind: SoriRewardKind.xp,
                      amount: earnedXp,
                      child: _Stat(
                        label: '+$earnedXp XP',
                        color: SoriColors.gold,
                      ),
                    ),
                ],
              ),
            ),
            if (outcome != null && isNewBest) ...[
              const SizedBox(height: Spacing.sm),
              LearningRewardPresentation(
                attempt: outcome?.attempt,
                kind: SoriRewardKind.personalBest,
                amount: outcome?.isNewBest == true ? 1 : 0,
                identity: 'chosung',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      SoriGlyph.record,
                      size: 15,
                      color: SoriColors.gold,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      t.gameNewBest,
                      style: SoriTextTheme.of(context).caption.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: SoriColors.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (recommendation != null) ...[
              const SizedBox(height: Spacing.md),
              Text(
                recommendation!,
                style: SoriTextTheme.of(context).caption.copyWith(
                  fontSize: 14,
                  color: s.textMuted,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (feedbackCompletion != null &&
                feedbackScope != null &&
                feedbackScope.featureGate.isEnabled) ...[
              const SizedBox(height: Spacing.lg),
              ContentFeedbackCard(
                feedbackContext: feedbackCompletion!.context,
                featureGate: feedbackScope.featureGate,
                submitFeedback: feedbackScope.submitFeedback,
                completedMissionIds: feedbackScope.completedMissionIds,
              ),
            ],
            const SizedBox(height: Spacing.lg),
            SoriButton.filled(
              label: t.chosungRoundContinue,
              accent: accent,
              fullWidth: true,
              onTap: onContinue,
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final Color color;
  const _Stat({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(SoriRadius.sm),
      ),
      child: Text(
        label,
        style: SoriTextTheme.of(context).caption
            .copyWith(color: color, fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }
}

// ── 자음 버튼 패널 ──────────────────────────────────────────────────────────────
/// 자음·모음 자판 + 지우기.
///
/// 모음 줄은 [SoriColors.info] 로 물들여 자음과 구분한다 — 초성 퀴즈라 자음이
/// 주역이고 모음은 음절을 완성하는 보조라는 걸 색으로 보여주는 편이 낫다.
class _JamoPad extends StatelessWidget {
  final void Function(String) onJamo;
  final VoidCallback onBackspace;
  const _JamoPad({required this.onJamo, required this.onBackspace});

  Widget _row(List<String> keys, {Color? accent}) => Wrap(
    spacing: Spacing.xs + 2,
    runSpacing: Spacing.xs + 2,
    alignment: WrapAlignment.center,
    children: keys
        .map(
          (c) => SoriChip(
            label: c,
            variant: SoriChipVariant.outlined,
            accent: accent,
            fontSize: 16,
            onTap: () => onJamo(c),
          ),
        )
        .toList(),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Column(
      children: [
        _row(_consonantPadKeys),
        const SizedBox(height: Spacing.xs + 2),
        _row(_vowelPadKeys, accent: SoriColors.info),
        const SizedBox(height: Spacing.xs + 2),
        SoriChip(
          label: '⌫',
          semanticLabel: t.chosungBackspace,
          variant: SoriChipVariant.outlined,
          accent: SoriColors.warning,
          fontSize: 16,
          onTap: onBackspace,
        ),
      ],
    );
  }
}

// ── 퀴즈 카드 위젯 (v3, 2026-06-03) ───────────────────────────────────────────
// 재설계: 플랫 "ㅇㅏㅃㅏ" 텍스트 → 음절 스캐폴드(초성/중성/종성 슬롯). 채울 칸은
// 점선 박스 + 모음/받침 라벨. 뜻은 힌트 게이트 없이 항상 표시(= 단서).
class _QuizCard extends StatelessWidget {
  final String voice;
  final String word; // 정답 한국어
  final HintMode mode;
  final String translation;
  final _State state;

  const _QuizCard({
    required this.word,
    required this.voice,
    required this.mode,
    required this.translation,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final s = SoriSurfaces.of(context);
    final accent = switch (state) {
      _State.correct => SoriColors.success,
      _State.wrong => SoriColors.danger,
      _State.waiting => SoriColors.primary,
    };

    final announcement = switch (state) {
      _State.correct => t.chosungCorrect,
      _State.wrong => '${t.statsWrong}. ${t.chosungAnswerLabel(word)}',
      _State.waiting => null,
    };
    // 2.9 잔여 — 좌상단 듣기 아이콘은 답이 공개된 상태(정/오답)에서만.
    // waiting 에는 정답 단어가 화면에도 음성에도 없으므로 인디케이터 자체를
    // 아예 넣지 않는다(정답 유출 방지, 위 SoriSpeakable 주석과 같은 이유).
    final revealed = state != _State.waiting;
    return Semantics(
      container: true,
      liveRegion: announcement != null,
      label: announcement,
      child: Stack(
        children: [
          SoriCard(
            variant: SoriCardVariant.hero,
            accent: accent,
            tinted: true,
            width: double.infinity,
            padding: const EdgeInsets.all(Spacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChosungHint(
                  word: word,
                  mode: mode,
                  accent: accent,
                  vowelLabel: t.chosungSlotVowel,
                  jongsungLabel: t.chosungSlotBatchim,
                ),
                const SizedBox(height: 16),
                switch (state) {
                  _State.correct => SoriSpeakable(
                    text: word,
                    voice: voice,
                    child: Text(
                      word,
                      style: SoriTextTheme.of(context).caption.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: SoriColors.success,
                      ),
                    ),
                  ),
                  _State.wrong => SoriSpeakable(
                    text: word,
                    voice: voice,
                    child: Column(
                      children: [
                        Text(
                          t.chosungAnswerLabel(word),
                          style: SoriTextTheme.of(context).caption.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: SoriColors.danger,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          translation,
                          style: SoriTextTheme.of(context).caption
                              .copyWith(fontSize: 14, color: s.textMuted),
                        ),
                      ],
                    ),
                  ),
                  // 뜻 항상 표시 — 글자를 떠올리는 핵심 단서.
                  // waiting에는 정답 단어가 아직 화면에 없으므로 SoriSpeakable을
                  // 절대 붙이지 않는다(정답 유출 방지).
                  _State.waiting => Text(
                    translation,
                    textAlign: TextAlign.center,
                    style: SoriTextTheme.of(context).caption.copyWith(
                      fontSize: 20,
                      color: s.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                },
              ],
            ),
          ),
          if (revealed)
            Positioned(
              top: Spacing.sm,
              left: Spacing.sm,
              child: SoriSpeechIndicator(
                key: const Key('chosung-quiz-speak'),
                text: word,
                voice: voice,
              ),
            ),
        ],
      ),
    );
  }
}
