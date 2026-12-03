import '../data/canonical_companion_art.dart';

import 'dart:async';

import '../widgets/sori/game_result_recovery.dart';
import '../widgets/sori/study_evidence_recovery.dart';

import 'package:flutter/material.dart';

import '../data/cloze_topic_groups.dart';
import '../l10n/cloze_topic_group_localizations.dart';
import '../l10n/generated/app_localizations.dart';
import '../widgets/app_error.dart';
import '../widgets/app_loading.dart';
import '../models/feedback_completion.dart';
import '../models/course_practice_context.dart';
import '../models/curriculum.dart';
import '../models/vocab.dart';
import '../services/analytics_service.dart';
import '../services/cloze_loader.dart';
import '../widgets/course_game_result.dart';
import '../services/course_activity_reporter.dart';
import '../services/curriculum_catalog.dart';
import '../services/data_loader.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/chip.dart';
import '../widgets/sori/chrome_row.dart';
import '../widgets/sori/cloze_prompt.dart';
import '../widgets/sori/empty_state.dart';
import '../widgets/sori/game_reward.dart';
import '../widgets/sori/level_filter_bar.dart';
import '../widgets/sori/mascot.dart';
import '../widgets/sori/pressable.dart';
import '../widgets/sori/responsive.dart';
import '../widgets/sori/sheet.dart';
import '../widgets/sori/speakable.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/tokens.dart';
import '../widgets/sori/tts_speed_control.dart';

/// **Lückentext (Cloze)** — das fehlende Wort im echten Satz wählen.
///
/// Kontext-Abruf schlägt isolierte Karteikarten (Forschung), füllt aktiv die
/// anspruchsvolle B1-C2-Inhalte und ist für Erwachsene zufriedenstellender
/// als reines
/// Wiedererkennen. Sätze + Übersetzungen stammen aus geprüften Vokabel-
/// Beispielen (assets/data/cloze.json).
class ClozeGameScreen extends StatefulWidget {
  /// Optional test fixture; production loads the curated cloze asset.
  final List<ClozeItem>? items;

  /// Workbook tiles may be inflected fragments, unsuitable as SRS headwords.
  final bool courseSentencePractice;
  final bool courseArcade;

  /// When opened from a course mission, only graph-linked items are drawn.
  /// Library entry keeps the existing all-level behavior.
  final String? courseUnitId;
  final CoursePracticeContext? courseContext;

  const ClozeGameScreen({
    super.key,
    this.items,
    this.courseSentencePractice = false,
    this.courseArcade = false,
    this.courseUnitId,
    this.courseContext,
  });

  @override
  State<ClozeGameScreen> createState() => _ClozeGameScreenState();
}

class _ClozeGameScreenState extends State<ClozeGameScreen>
    with
        GameResultRecovery<ClozeGameScreen>,
        StudyEvidenceRecovery<ClozeGameScreen> {
  static const _roundSize = 10;
  static const _levels = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];
  static const _allLevels = '';
  static const _allGroups = '';

  List<ClozeItem> _all = const [];
  Map<String, Vocab> _vocabById = const {};
  Map<String, Vocab> _vocabByKo = const {};
  bool _loading = true;
  String? _level; // null = alle
  ClozeTopicGroupId? _group; // null = all topic groups
  int _roundId = 0;
  int _presentation = 0;
  int _loadGeneration = 0;

  List<ClozeItem> _round = const [];
  int _idx = 0;
  int _score = 0;
  String? _picked;

  /// 현재 문제에서 이미 한 번 틀렸는가 — 재시도로 맞혀도 첫 시도 결과가
  /// 점수·SRS·코스 숙달도에 반영되도록 [_pick] 이 읽는다.
  bool _retried = false;
  GameOutcome? _outcome;
  CoursePracticeContext? _missionContext;
  Set<String>? _linkedCourseClozeIds;
  bool _courseRouteRejected = false;
  final FeedbackCompletionSlot _feedbackCompletion = FeedbackCompletionSlot();

  bool get _acceptsInput => studyEvidenceAcceptsInput && gameResultAcceptsInput;

  bool get _workbook => widget.courseSentencePractice || widget.courseArcade;

  Vocab? _vocabFor(ClozeItem item) =>
      item.resolveVocab(byId: _vocabById, byKorean: _vocabByKo);

  void _retireStudy() {
    retireStudyEvidence();
    retireGameResult();
  }

  bool _isCurrentQuestion(int presentation, ClozeItem item) =>
      _acceptsInput && _canFlushQuestion(presentation, item);

  bool _canFlushQuestion(int presentation, ClozeItem item) =>
      mounted &&
      studyEvidenceIsCurrent &&
      gameResultAcceptsInput &&
      presentation == _presentation &&
      _idx >= 0 &&
      _idx < _round.length &&
      identical(_round[_idx], item);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loadGeneration = ++_loadGeneration;
    ++_presentation;
    final loaded = widget.items ?? await ClozeLoader.load();
    final all = List<ClozeItem>.of(loaded);
    // Notebook routes inject canonical items with explicit vocabulary links.
    // Unlinked legacy fixtures stay independent of an unrelated asset load.
    final vocab =
        widget.items == null ||
            all.any((item) => item.sourceVocabId.trim().isNotEmpty)
        ? await DataLoader.loadVocab()
        : const <Vocab>[];
    final courseUnitId =
        widget.courseContext?.courseUnitId ?? widget.courseUnitId;
    final catalog = courseUnitId == null
        ? null
        : await CurriculumCatalog.load();
    if (!mounted ||
        !studyEvidenceIsCurrent ||
        !gameResultAcceptsInput ||
        loadGeneration != _loadGeneration) {
      return;
    }
    // Startlevel = Nutzerlevel, falls es dafür Items gibt; sonst alle.
    final user = Storage.browseLevelCode ?? Storage.placementLevelCode;
    final start = (user != null && all.any((c) => c.level == user))
        ? user
        : null;
    final courseIds = catalog == null
        ? const <String>{}
        : catalog
              .linksForCourseUnit(courseUnitId!)
              .where((link) => link.contentKind == CurriculumContentKind.cloze)
              .map((link) => link.contentId)
              .toSet();
    final scoped = catalog == null
        ? all
        : all.where((item) => courseIds.contains(item.id)).toList();
    final requestedContext = widget.courseContext;
    final missionContext =
        catalog == null ||
            requestedContext == null ||
            !requestedContext.isFor(CurriculumContentKind.cloze) ||
            !catalog
                .linksForCourseUnit(courseUnitId!)
                .any(
                  (link) =>
                      link.id == requestedContext.contentLinkId &&
                      link.contentKind == CurriculumContentKind.cloze &&
                      link.contentId == requestedContext.initialContentId,
                )
        ? null
        : requestedContext;
    if (requestedContext != null && missionContext == null) {
      setState(() {
        _loading = false;
        _courseRouteRejected = true;
        _missionContext = null;
        _linkedCourseClozeIds = null;
      });
      return;
    }
    setState(() {
      _all = scoped;
      _vocabById = {for (final v in vocab) v.id: v};
      _vocabByKo = {for (final v in vocab) v.korean: v};
      _level = catalog == null && widget.items == null ? start : null;
      _missionContext = missionContext;
      _linkedCourseClozeIds = widget.items != null && courseUnitId == null
          ? const <String>{}
          : catalog?.contentLinks
                .where(
                  (link) => link.contentKind == CurriculumContentKind.cloze,
                )
                .map((link) => link.contentId)
                .toSet();
      _courseRouteRejected = false;
      _loading = false;
    });
    _newRound();
    if (_round.isNotEmpty) {
      // ignore: discarded_futures
      Analytics.gameStarted(gameType: 'cloze', level: _level);
    }
  }

  void _newRound([int? expectedPresentation]) {
    if (expectedPresentation != null &&
        (!_acceptsInput || expectedPresentation != _presentation)) {
      return;
    }
    final pool = ClozeTopicGroups.filterItems(
      _all,
      level: _level,
      group: _group,
    )..shuffle();
    final sourceId = _missionContext?.initialContentId;
    if (sourceId != null) {
      final sourceIndex = pool.indexWhere((item) => item.id == sourceId);
      if (sourceIndex > 0) {
        pool.insert(0, pool.removeAt(sourceIndex));
      }
    }
    setState(() {
      _presentation++;
      _roundId++;
      _round = pool.take(_roundSize).toList();
      _idx = 0;
      _score = 0;
      _picked = null;
      _retried = false;
      _outcome = null;
      _feedbackCompletion.reset();
      resetGameResult();
    });
    if (_round.isNotEmpty && !_workbook) {
      unawaited(SoriSpeech.speak(_round.first.fullKo));
    }
  }

  void _setLevel(String? level, int presentation) {
    if (!_acceptsInput || presentation != _presentation) {
      return;
    }
    _level = level;
    _newRound(presentation);
  }

  void _setGroup(ClozeTopicGroupId? group, int presentation) {
    if (!_acceptsInput || presentation != _presentation) {
      return;
    }
    _group = group;
    _newRound(presentation);
  }

  int _levelCount(String level) => level == _allLevels
      ? _all.length
      : _all.where((item) => item.level == level).length;

  Future<void> _showLevelFilter(AppL10n t) async {
    if (!_acceptsInput) {
      return;
    }
    final presentation = _presentation;
    final next = await showSoriLevelFilterSheet(
      context: context,
      selected: _level ?? _allLevels,
      levels: const [_allLevels, ..._levels],
      allLabel: t.clozeLevelAll,
      countFor: _levelCount,
    );
    if (!mounted ||
        next == null ||
        !_acceptsInput ||
        presentation != _presentation) {
      return;
    }
    _setLevel(next == _allLevels ? null : next, presentation);
  }

  Future<void> _showGroupFilter(AppL10n t) async {
    if (!_acceptsInput) {
      return;
    }
    final presentation = _presentation;
    final levelItems = ClozeTopicGroups.filterItems(_all, level: _level);
    final counts = ClozeTopicGroups.countsForLevel(_all, level: _level);
    final next = await showSoriSheet<String>(
      context: context,
      builder: (sheetContext) {
        void closeCurrentSheet(String selection) {
          if (!sheetContext.mounted ||
              ModalRoute.of(sheetContext)?.isCurrent != true) {
            return;
          }
          Navigator.of(sheetContext).pop(selection);
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.clozeGroupFilterLabel,
              style: SoriTextTheme.of(sheetContext).h3,
            ),
            const SizedBox(height: Spacing.md),
            _ClozeGroupChoice(
              choiceKey: const ValueKey('cloze-group-sheet-all'),
              label: t.clozeGroupAll,
              count: levelItems.length,
              selected: _group == null,
              onTap: _group == null
                  ? null
                  : () => closeCurrentSheet(_allGroups),
            ),
            for (final group in ClozeTopicGroups.ordered) ...[
              const SizedBox(height: Spacing.xs),
              _ClozeGroupChoice(
                choiceKey: ValueKey('cloze-group-sheet-${group.name}'),
                label: group.localizedLabel(t),
                description: group.localizedDescription(t),
                count: counts[group]!,
                selected: _group == group,
                onTap: _group == group || counts[group] == 0
                    ? null
                    : () => closeCurrentSheet(group.name),
              ),
            ],
          ],
        );
      },
    );
    if (!mounted ||
        next == null ||
        !_acceptsInput ||
        presentation != _presentation) {
      return;
    }
    _setGroup(
      next == _allGroups ? null : ClozeTopicGroupId.values.byName(next),
      presentation,
    );
  }

  Widget _levelChrome(AppL10n t, int presentation) {
    if (widget.courseContext != null || widget.courseUnitId != null) {
      return const SizedBox.shrink();
    }
    final levelLabel = _level == null ? t.clozeLevelAll : _level!.toUpperCase();
    final groupLabel = _group == null
        ? t.clozeGroupAll
        : _group!.localizedLabel(t);
    final groupCount = ClozeTopicGroups.filterItems(
      _all,
      level: _level,
      group: _group,
    ).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: SoriChromeRow(
        onFilterTap: () {
          if (_acceptsInput && presentation == _presentation) {
            _showLevelFilter(t);
          }
        },
        filterSemanticLabel: t.clozeLevelLabel,
        meta: SoriChip(
          key: const Key('cloze-group-filter'),
          label: '$levelLabel · $groupLabel · $groupCount',
          semanticLabel: '${t.clozeGroupFilterLabel}: $groupLabel, $groupCount',
          accent: SoriColors.info,
          selected: _group != null,
          variant: SoriChipVariant.soft,
          minInteractiveHeight: SoriLayout.chromeRowTouchHeight,
          onTap: () {
            if (_acceptsInput && presentation == _presentation) {
              _showGroupFilter(t);
            }
          },
        ),
      ),
    );
  }

  Future<void> _pick(ClozeItem item, String option, int presentation) async {
    if (!_isCurrentQuestion(presentation, item) || _picked != null) {
      return;
    }
    final ok = item.accepts(option);
    // 첫 시도 여부를 **기록 전에** 잡는다 — 재시도로 맞혀도 점수·SRS·코스
    // 숙달도는 첫 시도 결과를 따른다. 안 그러면 재시도 허용이 곧 전원 만점이
    // 되어 `n / 10 richtig` 카운터가 의미를 잃는다.
    final firstTry = !_retried;
    final judgment = ++_presentation;
    if (firstTry && !_workbook) {
      // SRS uses Korean headwords, so keep the existing word's review history.
      final srsAttempt = SrsReviewAttempt(
        id: _vocabFor(item)?.korean ?? item.answer,
        gotIt: ok,
      );
      final courseAttempt = CourseContentAttempt(
        kind: CurriculumContentKind.cloze,
        contentId: item.id,
        isCorrect: ok,
        isApplicable: _linkedCourseClozeIds?.contains(item.id),
        courseContext: _missionContext?.initialContentId == item.id
            ? _missionContext
            : null,
        errorReason: ok ? null : MasteryErrorReason.vocabularyRecall,
      );
      final saved = await saveStudyEvidence(() async {
        if (!await srsAttempt.save()) {
          return false;
        }
        if (!_canFlushQuestion(judgment, item)) {
          return false;
        }
        final result = await courseAttempt.save();
        return result == CourseContentAttemptResult.persisted ||
            result == CourseContentAttemptResult.notApplicable;
      });
      if (!saved || !_isCurrentQuestion(judgment, item)) {
        return;
      }
    }
    if (!_isCurrentQuestion(judgment, item)) {
      return;
    }
    setState(() {
      _picked = option;
      if (firstTry && ok) {
        _score++;
      }
    });
    // A workbook retry still has to recall the tile. Reveal its target audio
    // only after it has been solved. Free listening rounds keep their audio cue.
    final speech = !_workbook || ok
        ? SoriSpeech.speak(item.fullKo)
        : Future.value(false);

    if (ok) {
      SoundService.correct();
      await Future.wait<void>([
        speech.then<void>((_) {}),
        Future<void>.delayed(const Duration(milliseconds: 1100)),
      ]);
      if (!_isCurrentQuestion(judgment, item) || _picked != option) {
        return;
      }
      setState(() {
        _presentation++;
        _idx++;
        _picked = null;
        _retried = false;
      });
      if (_idx >= _round.length) {
        _finish(_presentation);
      } else if (!_workbook) {
        unawaited(SoriSpeech.speak(_round[_idx].fullKo));
      }
      return;
    }

    // 오답 — Jin 2026-08-07 지시: 빈칸에 빨갛게 들어갔다가 되돌아오고 계속
    // 고를 수 있다(재시도 허용). 예전에는 오답도 그대로 다음 문제로 넘어가
    // 무엇이 맞는 답이었는지 손으로 확인할 기회가 없었다.
    SoundService.wrong();
    await Future.wait<void>([
      speech.then<void>((_) {}),
      Future<void>.delayed(const Duration(milliseconds: 700)),
    ]);
    if (!_isCurrentQuestion(judgment, item) || _picked != option) {
      return;
    }
    setState(() {
      _presentation++;
      _picked = null;
      _retried = true;
    });
  }

  Future<void> _finish(int presentation) async {
    if (!_acceptsInput ||
        presentation != _presentation ||
        _idx < _round.length) {
      return;
    }
    if (widget.courseSentencePractice) {
      return;
    }
    final pct = _round.isEmpty ? 0 : ((_score / _round.length) * 100).round();
    final outcome = await saveGameResult(
      gameId: 'cloze',
      xp: _score * 5,
      score: pct,
    );
    if (!mounted ||
        !studyEvidenceIsCurrent ||
        presentation != _presentation ||
        outcome == null) {
      return;
    }
    _feedbackCompletion.complete(
      () => FeedbackCompletion.cloze(
        contentLabel: AppL10n.of(context).clozeTitle,
        level: _level,
        correct: _score,
        total: _round.length,
      ),
    );
    if (mounted) setState(() => _outcome = outcome);
  }

  @override
  Widget build(BuildContext context) {
    final presentation = _presentation;
    final recovery =
        studyEvidenceRecoveryFrame(AppL10n.of(context).clozeTitle) ??
        gameResultRecoveryFrame(AppL10n.of(context).clozeTitle);
    if (recovery != null) {
      return recovery;
    }
    final t = AppL10n.of(context);

    if (_loading) {
      return SoriStudyFrame(
        onLeave: _retireStudy,
        title: t.clozeTitle,
        padding: EdgeInsets.zero,
        child: const AppLoading(),
      );
    }

    if (_courseRouteRejected) {
      return SoriStudyFrame(
        onLeave: _retireStudy,
        title: t.clozeTitle,
        padding: EdgeInsets.zero,
        child: AppError(
          message: t.courseCheckpointSaveError,
          onRetry: () {
            if (_acceptsInput && _courseRouteRejected && !_loading) {
              setState(() {
                _loading = true;
                _courseRouteRejected = false;
              });
              _load();
            }
          },
        ),
      );
    }

    if (_round.isEmpty) {
      final selectedGroup = _group;
      return SoriStudyFrame(
        onLeave: _retireStudy,
        title: t.clozeTitle,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            if (widget.items == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                child: _levelChrome(t, presentation),
              ),
            Expanded(
              child: Center(
                child: SoriEmptyState(
                  asset: CanonicalCompanionArt.magpieGuide,
                  icon: Icons.menu_book_outlined,
                  title: selectedGroup == null
                      ? t.clozeTitle
                      : selectedGroup.localizedLabel(t),
                  body: selectedGroup == null
                      ? t.clozeEmptyBody
                      : t.clozeGroupEmptyBody,
                  ctaLabel: selectedGroup == null ? null : t.clozeGroupAll,
                  onCta: selectedGroup == null
                      ? null
                      : () => _setGroup(null, presentation),
                  secondaryLabel: selectedGroup == null
                      ? null
                      : t.clozeGroupChooseAnother,
                  onSecondary: selectedGroup == null
                      ? null
                      : () {
                          if (_acceptsInput && presentation == _presentation) {
                            _showGroupFilter(t);
                          }
                        },
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_idx >= _round.length) {
      return _buildDone(t, presentation);
    }

    final s = SoriSurfaces.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final item = _round[_idx];
    final options = item.options(_roundId * 100 + _idx);
    final instruction = _workbook
        ? t.courseClozeMeaningInstruction
        : t.clozeInstruction;
    final revealed = _picked != null;
    final promptCard = ClozePromptCard(
      item: item,
      lang: lang,
      gloss: _vocabFor(item)?.translationFor(lang),
      picked: _picked,
      allowAnswerAudio: !_workbook || item.accepts(_picked ?? ''),
      pickedWrong: _picked != null && !item.accepts(_picked!),
    );
    final prompt = revealed && (!_workbook || item.accepts(_picked!))
        ? SoriSpeakable(text: item.fullKo, child: promptCard)
        : promptCard;
    final choices = ClozeOptionsList(
      options: options,
      acceptedAnswers: item.acceptedAnswers,
      picked: _picked,
      revealed: revealed,
      onPick: (opt) => _pick(item, opt, presentation),
    );
    final window = MediaQuery.sizeOf(context);
    final focusedTallWindow =
        window.width >= 600 &&
        window.height >= 900 &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3;

    return SoriStudyFrame(
      onLeave: _retireStudy,
      title: t.clozeTitle,
      homeEscape: SoriHomeEscape(
        confirmWhen: _idx > 0 || _picked != null || _retried,
      ),
      eyebrow:
          '${_idx + 1} / ${_round.length} · ${t.quizScore(_score, _round.length)}',
      actions: const [TtsSpeedAction()],
      child: _workbook
          ? SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    instruction,
                    style: SoriTextTheme.of(context).meta
                        .copyWith(color: s.textMuted),
                  ),
                  const SizedBox(height: Spacing.md),
                  prompt,
                  const SizedBox(height: Spacing.md),
                  choices,
                ],
              ),
            )
          : SoriAdaptiveStudyBody(
              minHeight: 520,
              child: focusedTallWindow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.items == null) _levelChrome(t, presentation),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              child: Column(
                                key: const ValueKey('cloze-focus-group'),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    instruction,
                                    style: SoriTextTheme.of(context).meta
                                        .copyWith(color: s.textMuted),
                                  ),
                                  const SizedBox(height: Spacing.md),
                                  prompt,
                                  const SizedBox(height: Spacing.xl),
                                  SizedBox(height: 256, child: choices),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.items == null) _levelChrome(t, presentation),
                        Text(
                          instruction,
                          style: SoriTextTheme.of(context).meta
                              .copyWith(color: s.textMuted),
                        ),
                        const SizedBox(height: Spacing.md),
                        Flexible(
                          flex: 3,
                          child: SingleChildScrollView(child: prompt),
                        ),
                        const SizedBox(height: Spacing.xl),
                        Expanded(flex: 4, child: choices),
                      ],
                    ),
            ),
    );
  }

  Widget _buildDone(AppL10n t, int presentation) {
    if (widget.courseSentencePractice) {
      return CourseGameResult(score: t.quizScore(_score, _round.length));
    }
    final pct = _round.isEmpty ? 0 : ((_score / _round.length) * 100).round();
    return SoriStudyFrame(
      onLeave: _retireStudy,
      automaticallyImplyLeading: false,
      title: t.clozeTitle,
      padding: EdgeInsets.zero,
      child: SoriCenterClamp(
        child: GameOverCard(
          outcome: _outcome,
          rewardReady: _outcome != null,
          headline: t.quizResultTitle,
          scoreLabel: t.quizScore(_score, _round.length),
          feedbackContext: _feedbackCompletion.current?.context,
          xpGained: _outcome?.xpGained ?? 0,
          isNewBest: _outcome?.isNewBest ?? false,
          newBestLabel: t.gameNewBest,
          bestLabel: t.gameBestAccuracy(Storage.gameBest('cloze')),
          mascotKind: pct >= 50 ? MascotKind.magpie : MascotKind.tiger,
          mascotEmotion: pct >= 50
              ? MascotEmotion.celebrate
              : MascotEmotion.worry,
          celebrate: pct >= 50, // schlechte Runde → kein Konfetti (Tonalität)
          actions: [
            SoriButton(
              label: t.quizAgain,
              icon: Icons.refresh_rounded,
              variant: SoriButtonVariant.filled,
              accent: SoriColors.contentCta,
              fullWidth: true,
              onTap: () => _newRound(presentation),
            ),
            SoriButton(
              label: t.btnClose,
              variant: SoriButtonVariant.ghost,
              fullWidth: true,
              onTap: () {
                if (_acceptsInput &&
                    presentation == _presentation &&
                    _outcome != null) {
                  Navigator.of(context).maybePop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ClozeGroupChoice extends StatelessWidget {
  const _ClozeGroupChoice({
    required this.choiceKey,
    required this.label,
    this.description,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final Key choiceKey;
  final String label;
  final String? description;
  final int count;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = SoriSurfaces.of(context);
    final description = this.description;
    final semanticsLabel = [
      label,
      if (description != null) description,
      '$count',
    ].join('. ');
    return Semantics(
      key: choiceKey,
      container: true,
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: semanticsLabel,
      onTap: onTap,
      child: ExcludeSemantics(
        child: SoriPressable(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected
                    ? SoriColors.info.withValues(alpha: 0.14)
                    : s.surfaceAlt,
                borderRadius: BorderRadius.circular(SoriRadius.md),
                border: Border.all(
                  color: selected ? SoriColors.info : s.border,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.md,
                  vertical: Spacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: SoriTextTheme.of(context).label),
                          if (description != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              description,
                              style: SoriTextTheme.of(context).meta
                                  .copyWith(color: s.textMuted),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Text(
                      '$count',
                      style: SoriTextTheme.of(context).meta.copyWith(
                        color: count == 0 ? s.textDim : SoriColors.info,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
