import '../data/canonical_companion_art.dart';
import '../services/haptic_service.dart';
import '../widgets/sori/study_evidence_recovery.dart';
import 'dart:async';
import '../services/learning_journey.dart';
import 'package:flutter/material.dart';

import '../data/hanja_lexicon.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/book_page.dart';
import '../models/custom_pack.dart';
import '../models/feedback_completion.dart';
import '../services/custom_pack_service.dart';
import '../services/data_loader.dart';
import '../services/saved_word_localization.dart';
import '../services/korean_romanization.dart';
import '../services/storage_service.dart';
import '../widgets/flip_card.dart';
import '../widgets/flashcard_romanization_action.dart';
import '../widgets/managed_media_image.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/approved_games/approved_game_material.dart';
import '../widgets/sori/mascot_preference.dart';
import '../widgets/sori/card.dart';
import '../widgets/sori/chip.dart';
import '../widgets/sori/content_feed.dart';
import '../widgets/sori/confirmed_choice_action.dart';
import '../widgets/sori/deck_coach.dart';
import '../widgets/sori/content_share_recovery.dart';
import '../services/liked_content_service.dart';
import '../widgets/sori/content_feedback_card.dart';
import '../widgets/sori/empty_state.dart';
import '../widgets/sori/mascot.dart';
import '../widgets/sori/pressable.dart';
import '../widgets/sori/responsive.dart';
import '../widgets/sori/screen_coach.dart';
import '../widgets/sori/scroll_if_needed.dart';
import '../widgets/sori/spotlight_coach.dart';
import '../widgets/sori/speakable.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/tokens.dart';
import '../widgets/sori/tts_speed_control.dart';

/// Phase 5.1 (stately-rising-jongga) — CustomPack 학습 화면.
///
/// 단순 FlipCard 흐름:
///   - 앞면: 한국어 + 로마자 + TTS
///   - 뒷면: 독일어 + 예문 + 예문 번역
///   - "Gewusst" → addVokSeen + 다음. "다시" → 다음.
///   - 마지막 카드 끝나면 결과 카드.
///
/// 일반 vocab pack 의 3단계 (learn/quiz/boss) 와는 의도적으로 다름 —
/// 사용자 정의 단어는 양이 작고, 어휘 마스터 보다는 "이 페이지의 단어가 뭐였지?"
/// 빠르게 훑는 용도.
///
/// The Karten candidates headed "Meine Wörter" map to this /custom_pack/play
/// route. MyWordsScreen is the separate search/shelf/difficult-words hub.
class CustomPackPlayScreen extends StatefulWidget {
  final String packId;
  final List<ExtractedWord>? words;
  const CustomPackPlayScreen({super.key, required this.packId, this.words});

  @override
  State<CustomPackPlayScreen> createState() => _CustomPackPlayScreenState();
}

class _CustomPackPlayScreenState extends State<CustomPackPlayScreen>
    with
        ScreenCoachMixin<CustomPackPlayScreen>,
        StudyEvidenceRecovery<CustomPackPlayScreen> {
  CustomPack? _pack;
  int _idx = 0;
  bool _flipped = false;
  bool _romanizationOnFront = Storage.flashcardRomanizationOnFront;
  // 앞면으로 다시 돌아와도 이 카드의 답을 이미 본 사실은 유지한다.
  // 판정/스킵으로 다음 카드가 서빙될 때만 초기화한다.
  bool _cardRevealed = false;
  // FlipCard re-key용 서빙 카운터 — 카드 전환 시 뒷면(뜻) 선노출 방지
  // (계약: flip_card.dart doc-comment).
  int _serve = 0;
  int _learned = 0;
  bool _editing = false;
  int _translationGeneration = 0;
  // Accepted writes must finish even when a tab visit covers this route.
  // Visibility gates new input separately from the accepted card's lifetime.
  bool _cardIsCurrent(int presentation) =>
      studyEvidenceAcceptsInput &&
      !_editing &&
      presentation == _serve &&
      _pack != null &&
      _idx < _pack!.words.length;
  bool _canUseCard(int presentation) =>
      _cardIsCurrent(presentation) &&
      (ModalRoute.of(context)?.isCurrent ?? true);
  final FeedbackCompletionSlot _feedbackCompletion = FeedbackCompletionSlot();
  late final ConfirmedChoiceActionOwner _choiceOwner;

  // ── 코치마크 타겟 ──
  final GlobalKey _cardKey = GlobalKey();

  @override
  String get coachId => 'cpPlay';

  @override
  bool get coachReady => _pack != null && (_pack!.words.isNotEmpty);

  @override
  List<SpotlightStep> buildCoachSteps(BuildContext context) {
    final t = AppL10n.of(context);
    return [
      SpotlightStep(
        targetKey: _cardKey,
        title: t.coachCpPlayTitle,
        body: t.coachCpPlayBody,
        icon: Icons.style_outlined,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _choiceOwner = ConfirmedChoiceActionOwner(
      isCurrentSource: () =>
          mounted && (ModalRoute.of(context)?.isActive ?? false),
      onConfirmed: () {
        if (mounted) {
          setState(() {});
        }
      },
    );
    final pack = CustomPackService.getById(widget.packId);
    _pack = pack == null || widget.words == null
        ? pack
        : pack.copyWith(words: widget.words);
    scheduleCoach();
    // ignore: discarded_futures
    _loadSavedTranslations();
  }

  @override
  void didUpdateWidget(covariant CustomPackPlayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.packId != widget.packId ||
        !identical(oldWidget.words, widget.words)) {
      _choiceOwner.replaceSource();
      _translationGeneration++;
      _serve++;
      _idx = 0;
      _learned = 0;
      _flipped = false;
      _cardRevealed = false;
      final pack = CustomPackService.getById(widget.packId);
      _pack = pack == null || widget.words == null
          ? pack
          : pack.copyWith(words: widget.words);
      unawaited(_loadSavedTranslations());
    }
  }

  Future<void> _loadSavedTranslations() async {
    final generation = ++_translationGeneration;
    try {
      final catalog = await DataLoader.loadVocab();
      if (!studyEvidenceIsCurrent ||
          generation != _translationGeneration ||
          _pack == null ||
          catalog.isEmpty) {
        return;
      }
      setState(() {
        _pack = _pack!.copyWith(
          words: [
            for (final word in _pack!.words) localizeSavedWord(word, catalog),
          ],
        );
      });
    } catch (error) {
      // Optional catalog enrichment must not block the user's saved words.
      debugPrint('Saved-word translation enrichment unavailable: $error');
    }
  }

  Future<void> _editTranslation(int presentation) async {
    if (!_canUseCard(presentation)) return;
    _editing = true;
    _serve++;
    _translationGeneration++;
    final selected = _pack!.words.map((word) => word.korean).toSet();
    try {
      await Navigator.of(
        context,
      ).pushNamed('/custom_pack/edit', arguments: widget.packId);
      if (!studyEvidenceIsCurrent) return;
      final updated = CustomPackService.getById(widget.packId);
      if (updated == null) return;
      setState(() {
        _pack = widget.words == null
            ? updated
            : updated.copyWith(
                words: updated.words
                    .where((word) => selected.contains(word.korean))
                    .toList(),
              );
        if (_idx >= _pack!.words.length) _idx = 0;
        _flipped = false;
        _cardRevealed = false;
      });
      unawaited(_loadSavedTranslations());
    } finally {
      if (mounted) setState(() => _editing = false);
    }
  }

  // §P2-5 플립 게이트 힌트 칩 트리거.
  final ValueNotifier<int> _flipHintTrigger = ValueNotifier<int>(0);

  @override
  void dispose() {
    _choiceOwner.dispose();
    _flipHintTrigger.dispose();
    super.dispose();
  }

  Future<void> _gotIt(int presentation) async {
    if (!_canUseCard(presentation) || !_cardRevealed) return;
    final word = _pack!.words[_idx];
    final attempt = SrsReviewAttempt(id: word.korean, gotIt: true);
    final progress = VocabProgressAttempt(seenId: word.korean);
    if (!await saveStudyEvidence(() async {
          if (!await attempt.save()) {
            return false;
          }
          if (!studyEvidenceIsCurrent) {
            return false;
          }
          return progress.save();
        }) ||
        !_cardIsCurrent(presentation)) {
      return;
    }
    HapticService.lightImpact();
    _learned++;
    _advance();
  }

  Future<void> _dontKnow(int presentation) async {
    if (!_canUseCard(presentation) || !_cardRevealed) return;
    final word = _pack!.words[_idx];
    final attempt = SrsReviewAttempt(id: word.korean, gotIt: false);
    final progress = VocabProgressAttempt(wrongCountId: word.korean);
    if (!await saveStudyEvidence(() async {
          if (!await attempt.save()) {
            return false;
          }
          if (!studyEvidenceIsCurrent) {
            return false;
          }
          return progress.save();
        }) ||
        !_cardIsCurrent(presentation)) {
      return;
    }
    HapticService.selectionClick();
    _advance();
  }

  /// Deferring advances without creating learning evidence.
  void _defer(int presentation) {
    if (!_canUseCard(presentation)) return;
    HapticService.selectionClick();
    _advance();
  }

  void _restart(int presentation) {
    if (!studyEvidenceAcceptsInput ||
        _editing ||
        presentation != _serve ||
        _pack == null ||
        _idx < _pack!.words.length) {
      return;
    }
    setState(() {
      _idx = 0;
      _learned = 0;
      _flipped = false;
      _cardRevealed = false;
      _serve++;
      _feedbackCompletion.reset();
    });
  }

  Future<void> _likeCurrent(int presentation) async {
    final pack = _pack;
    if (pack == null || !_canUseCard(presentation)) {
      return;
    }
    final word = pack.words[_idx];
    await _choiceOwner.toggle(
      context,
      ConfirmedChoiceTarget.liked(
        label: word.korean,
        kind: LikedContentService.vocab,
        id: word.korean,
      ),
    );
  }

  Future<void> _shareCurrent() async {
    if (!_canUseCard(_serve)) {
      return;
    }
    final pack = _pack;
    if (pack == null || _idx >= pack.words.length) {
      return;
    }
    final w = pack.words[_idx];
    await shareContentStoryWithRecovery(
      context: context,
      korean: w.korean,
      gloss: w.translationFor(Localizations.localeOf(context).languageCode),
    );
  }

  void _advance() {
    if (!studyEvidenceAcceptsInput || _editing) return;
    final pack = _pack;
    if (pack == null) return;
    setState(() {
      _flipped = false;
      _cardRevealed = false;
      _idx++;
      _serve++;
      if (_idx >= pack.words.length) {
        if (pack.words.isNotEmpty) {
          LearningJourneyObserver.beginAttempt()?.complete();
        }
        _feedbackCompletion.complete(
          () => FeedbackCompletion.customPackPlay(
            packId: pack.id,
            learned: _learned,
            total: pack.totalWords,
          ),
        );
      }
    });
  }

  void _toggleFlip(int presentation) {
    if (!_canUseCard(presentation)) return;
    HapticService.selectionClick();
    setState(() {
      if (!_flipped) {
        _cardRevealed = true;
      }
      _flipped = !_flipped;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final recovery = studyEvidenceRecoveryFrame(t.customPackPlayTitle);
    if (recovery != null) return recovery;
    final presentation = _serve;

    if (_pack == null) {
      return SoriStudyFrame(
        onLeave: retireStudyEvidence,
        title: t.customPackPlayTitle,
        child: Center(
          child: SoriEmptyState(
            asset: CanonicalCompanionArt.baekhoSeated,
            icon: Icons.help_outline,
            title: t.customPackNotFoundTitle,
            body: t.customPackNotFoundBody,
          ),
        ),
      );
    }
    final pack = _pack!;

    if (pack.words.isEmpty) {
      return SoriStudyFrame(
        onLeave: retireStudyEvidence,
        title: t.customPackPlayTitle,
        child: Center(
          child: SoriEmptyState(
            asset: CanonicalCompanionArt.magpieGuide,
            icon: Icons.style_outlined,
            title: t.customPackEmptyTitle,
            body: t.customPackEmptyBody,
          ),
        ),
      );
    }

    // 끝
    if (_idx >= pack.words.length) {
      return _buildDone(t, pack);
    }

    final w = pack.words[_idx];

    // §P2-5: 4방향 덱 코치 — 기존 cpPlay 코치가 이미 표시된 뒤에만 (겹침 방지).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        maybeShowSoriDeckCoach(
          context,
          targetKey: _cardKey,
          afterCoachIds: const ['cpPlay'],
          supportsSave: false,
        );
      }
    });

    return SoriStudyFrame(
      onLeave: retireStudyEvidence,
      title: pack.displayName(),
      bottomNavigationBar: ColoredBox(
        color: const Color(0xff003e30),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ApprovedGameNavigation(
                onSelected: (index) => openApprovedGameTab(context, index),
              ),
            ),
          ),
        ),
      ),
      actions: [
        FlashcardRomanizationAction(
          onFront: _romanizationOnFront,
          onChanged: (value) {
            setState(() => _romanizationOnFront = value);
            // ignore: discarded_futures
            Storage.setFlashcardRomanizationOnFront(value);
          },
        ),
        const TtsSpeedAction(),
      ],
      child: SoriAdaptiveStudyBody(
        minHeight: 560,
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Spacing.sm,
              runSpacing: Spacing.sm,
              children: [
                SoriChip(
                  label: '${_idx + 1} / ${pack.words.length}',
                  accent: SoriColors.info,
                ),
                Text(
                  t.vocabPackTapToFlip,
                  style: SoriTextTheme.of(context).caption,
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            Expanded(
              child: SoriContentFeed(
                judgmentsEnabled: _cardRevealed,
                onBlockedJudgment: () {
                  if (_canUseCard(presentation)) _flipHintTrigger.value++;
                },
                flipHintTrigger: _flipHintTrigger,
                onNext: () => _gotIt(presentation),
                onHard: () => _dontKnow(presentation),
                onSkip: () => _defer(presentation),
                onLike: () => _likeCurrent(presentation),
                onShare: _shareCurrent,
                onFlip: () => _toggleFlip(presentation),
                showBookmark: false,
                liked: LikedContentService.isLiked(
                  kind: LikedContentService.vocab,
                  id: w.korean,
                ),
                underlay: _idx + 1 < pack.words.length
                    ? _faceSlot(pack, pack.words[_idx + 1])
                    : null,
                knowLabel: t.btnGewusst,
                hardLabel: t.btnNichtGewusst,
                skipLabel: t.btnSkip,
                child: Center(
                  child: FractionallySizedBox(
                    heightFactor: 0.82,
                    child: SizedBox(
                      key: const ValueKey('deck-card-slot'),
                      width: double.infinity,
                      child: KeyedSubtree(
                        key: _cardKey,
                        child: FlipCard(
                          key: ValueKey('cp-$_serve'),
                          flipped: _flipped,
                          onTap: () => _toggleFlip(presentation),
                          front: _Front(
                            word: w,
                            deckKoreans: [for (final x in pack.words) x.korean],
                            romanizationOnFront: _romanizationOnFront,
                          ),
                          back: _Back(
                            word: w,
                            romanizationOnFront: _romanizationOnFront,
                            onAddTranslation: () =>
                                _editTranslation(presentation),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 덱 스택 underlay 용 앞면 슬롯 — 본 카드와 동일한 지오메트리 경로.
  Widget _faceSlot(CustomPack pack, ExtractedWord word) {
    return Center(
      child: FractionallySizedBox(
        heightFactor: 0.82,
        child: SizedBox(
          width: double.infinity,
          child: _Front(
            word: word,
            deckKoreans: [for (final x in pack.words) x.korean],
            romanizationOnFront: _romanizationOnFront,
          ),
        ),
      ),
    );
  }

  void _closeResult(int presentation) {
    if (!studyEvidenceAcceptsInput ||
        presentation != _serve ||
        _pack == null ||
        _idx < _pack!.words.length) {
      return;
    }
    retireStudyEvidence();
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name == '/bookshelf' || route.isFirst);
  }

  Widget _buildDone(AppL10n t, CustomPack pack) {
    final presentation = _serve;
    final feedbackScope = ContentFeedbackControllerScope.maybeOf(context);
    return SoriStudyFrame(
      onLeave: retireStudyEvidence,
      title: t.customPackResultTitle,
      automaticallyImplyLeading: false,
      padding: EdgeInsets.zero,
      child: SoriCenterClamp(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: ListView(
            children: [
              const SizedBox(height: Spacing.xl),
              CompanionBuilder(
                builder: (context, kind) => Mascot(
                  kind: kind,
                  emotion: MascotEmotion.celebrate,
                  size: 96,
                  animate: true,
                ),
                noneBuilder: (context) => const Icon(
                  Icons.celebration_rounded,
                  size: 88,
                  color: SoriColors.success,
                ),
              ),
              const SizedBox(height: Spacing.md),
              Text(
                t.customPackResultDone,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              Text(
                t.customPackResultStats(_learned, pack.totalWords),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: SoriSurfaces.of(context).textMuted,
                ),
              ),
              if (_feedbackCompletion.current != null &&
                  feedbackScope != null &&
                  feedbackScope.featureGate.isEnabled) ...[
                const SizedBox(height: Spacing.xl),
                ContentFeedbackCard(
                  feedbackContext: _feedbackCompletion.current!.context,
                  featureGate: feedbackScope.featureGate,
                  submitFeedback: feedbackScope.submitFeedback,
                  completedMissionIds: feedbackScope.completedMissionIds,
                ),
              ],
              const SizedBox(height: Spacing.xl),
              SoriButton(
                label: t.customPackResultAgain,
                icon: Icons.refresh_rounded,
                variant: SoriButtonVariant.filled,
                accent: SoriColors.primary,
                fullWidth: true,
                onTap: () => _restart(presentation),
              ),
              const SizedBox(height: Spacing.sm),
              SoriButton(
                label: t.customPackResultBack,
                icon: Icons.menu_book_outlined,
                variant: SoriButtonVariant.outlined,
                accent: SoriColors.info,
                fullWidth: true,
                onTap: () => _closeResult(presentation),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Front extends StatelessWidget {
  final ExtractedWord word;
  final bool romanizationOnFront;

  /// 팩 전체 표제어 — 제시어 크기를 덱에서 가장 긴 단어 기준으로 한 번 정해
  /// 카드마다 크기가 요동치지 않게 한다 ([soriUniformFitSize]).
  final List<String> deckKoreans;
  const _Front({
    required this.word,
    required this.deckKoreans,
    required this.romanizationOnFront,
  });

  @override
  Widget build(BuildContext context) {
    // §A3 지시서 2.9: 듣기 아이콘은 카드박스 상단 왼쪽 구석. _FlipFront
    // (vocab_pack_screen.dart)와 같은 패턴 — 카드 자체를 Stack 으로 감싸
    // content_feed.dart topAccessory 와 같은 좌표계(카드 렌더 rect 기준)로
    // Positioned(top/left: Spacing.sm) 를 얹는다. 본문엔 인디케이터 높이만큼
    // 위 패딩을 더해 헤드라인과 겹치지 않게 한다.
    return Stack(
      fit: StackFit.passthrough,
      children: [
        SoriCard(
          variant: SoriCardVariant.hero,
          accent: SoriColors.info,
          tinted: true,
          // P1 이중 안전벨트: 슬롯 핀과 별개로 카드 자체도 항상 가용폭을 채운다.
          width: double.infinity,
          // 카드 안쪽 높이를 폰트·간격 기준으로 삼아 텍스트가 카드에 비례해
          // 커지고(기기 무관 균일 충전율) 세로는 spaceEvenly 로 카드를 채운다.
          // 콘텐츠가 카드보다 커지는 드문 경우엔 SingleChildScrollView 가
          // 스크롤로 받아낸다.
          child: Padding(
            padding: const EdgeInsets.only(top: Spacing.xxxl),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final h = constraints.maxHeight.isFinite
                    ? constraints.maxHeight
                    // FlipCard._fitFace scroll-wraps this face → maxHeight is unbounded;
                    // the real card height arrives as minHeight from its ConstrainedBox,
                    // so text scales with the device instead of a fixed 360 baseline.
                    : (constraints.minHeight.isFinite &&
                              constraints.minHeight > 0
                          ? constraints.minHeight
                          : 360.0);
                return SingleChildScrollView(
                  physics: kSoriCardFacePhysics,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: h),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (word.imagePath.isNotEmpty)
                          ManagedMediaImage(
                            reference: word.imagePath,
                            width: 220,
                            height: 120,
                            borderRadius: BorderRadius.circular(SoriRadius.md),
                          ),
                        // 단어 — 카드를 채우는 대형 헤드라인. 크기는 덱 공유값 하나로
                        // 고정 (단어 길이별 요동 금지) — FittedBox 는 실측 오차용
                        // 안전망일 뿐 정상 경로에서는 개입하지 않는다.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            word.korean,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: soriUniformFitSize(
                                context,
                                texts: deckKoreans,
                                maxWidth: constraints.maxWidth,
                                cap: soriFillSize(h, 0.19, 34, 92),
                                min: 30,
                                letterSpacing: -0.5,
                              ),
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        if (romanizationOnFront && word.romanization.isNotEmpty)
                          Text(
                            '[${word.romanization}]',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: soriFillSize(h, 0.052, 14, 30),
                              color: Colors.black54,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Positioned(
          top: Spacing.sm,
          left: Spacing.sm,
          child: SoriSpeechIndicator(text: word.korean, voice: word.audioVoice),
        ),
      ],
    );
  }
}

class _Back extends StatelessWidget {
  final ExtractedWord word;
  final bool romanizationOnFront;
  final VoidCallback onAddTranslation;
  const _Back({
    required this.word,
    required this.romanizationOnFront,
    required this.onAddTranslation,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final meaning = word.translationFor(languageCode);
    final example = word.exampleFor(languageCode);
    final pos = word.posFor(languageCode);
    return SoriCard(
      variant: SoriCardVariant.hero,
      accent: SoriColors.success,
      tinted: true,
      // P1 이중 안전벨트 — _Front 와 동일 계약.
      width: double.infinity,
      // 앞면과 동일: 카드 안쪽 높이 기준으로 텍스트를 키우고 spaceEvenly 로 채운다.
      child: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              // FlipCard._fitFace scroll-wraps this face → maxHeight is unbounded;
              // the real card height arrives as minHeight from its ConstrainedBox,
              // so text scales with the device instead of a fixed 360 baseline.
              : (constraints.minHeight.isFinite && constraints.minHeight > 0
                    ? constraints.minHeight
                    : 360.0);
          return SingleChildScrollView(
            physics: kSoriCardFacePhysics,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // 뜻(헤드라인) + 품사를 한 묶음으로 → spaceEvenly 가 흩뜨리지 않는다.
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 뜻은 고정 크기 + 줄바꿈 — FittedBox 축소는 뜻 길이마다
                      // 카드 글씨를 요동치게 한다 (단어 길이별 크기 변동 금지).
                      Text(
                        meaning.isNotEmpty ? meaning : word.korean,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: soriFillSize(h, 0.085, 22, 38),
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                      if (meaning.isEmpty) ...[
                        const SizedBox(height: Spacing.sm),
                        Text(
                          AppL10n.of(context).savedTranslationUnavailable,
                          textAlign: TextAlign.center,
                          style: SoriTextTheme.of(context).bodySmall,
                        ),
                        TextButton(
                          onPressed: onAddTranslation,
                          child: Text(AppL10n.of(context).savedAddTranslation),
                        ),
                      ],
                      if ((HanjaLexicon.lookup(word.korean)?.hanja ?? '')
                          .isNotEmpty) ...[
                        SizedBox(height: soriFillSize(h, 0.012, 4, 10)),
                        Text(
                          HanjaLexicon.lookup(word.korean)!.hanja,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: soriFillSize(h, 0.05, 13, 24),
                            fontWeight: FontWeight.w700,
                            // 한자는 보상이 아니라 메타데이터다 — 황금색은
                            // XP/스트릭 전용이고 카드에서는 뺀다.
                            color: SoriSurfaces.of(context).textMuted,
                          ),
                        ),
                      ],
                      if (pos.isNotEmpty) ...[
                        SizedBox(height: soriFillSize(h, 0.014, 4, 12)),
                        Text(
                          pos,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: soriFillSize(h, 0.05, 13, 30),
                            color: Colors.black54,
                          ),
                        ),
                      ],
                      if (!romanizationOnFront &&
                          word.romanization.isNotEmpty) ...[
                        SizedBox(height: soriFillSize(h, 0.014, 4, 12)),
                        Text(
                          '[${word.romanization}]',
                          textAlign: TextAlign.center,
                          style: SoriTextTheme.of(context).bodySmall.copyWith(
                            fontSize: soriFillSize(h, 0.05, 13, 30),
                            color: SoriSurfaces.of(context).textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                  // 예문(한국어 + 번역)을 한 묶음으로 — 탭하면 예문 발음,
                  // 길게 누르면 느리게 (인라인 스피커 아이콘이 affordance).
                  if (word.exampleKorean.isNotEmpty)
                    SoriPressable(
                      haptic: SoriHaptic.light,
                      onTap: () {
                        // ignore: discarded_futures
                        SoriSpeech.speak(word.exampleKorean);
                      },
                      onLongPress: () {
                        // ignore: discarded_futures
                        SoriSpeech.speakSlow(word.exampleKorean);
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text.rich(
                            TextSpan(
                              children: [
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Icon(
                                    Icons.volume_up_rounded,
                                    size: soriFillSize(h, 0.055, 16, 26),
                                    color: SoriColors.primary,
                                  ),
                                ),
                                const WidgetSpan(child: SizedBox(width: 6)),
                                TextSpan(text: word.exampleKorean),
                              ],
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: soriFillSize(h, 0.078, 16, 40),
                              fontWeight: FontWeight.w600,
                              height: 1.25,
                            ),
                          ),
                          SizedBox(height: soriFillSize(h, 0.012, 4, 14)),
                          Text(
                            romanizeKorean(word.exampleKorean),
                            textAlign: TextAlign.center,
                            style: SoriTextTheme.of(context).bodySmall.copyWith(
                              fontSize: soriFillSize(h, 0.042, 13, 24),
                              color: SoriSurfaces.of(context).textMuted,
                            ),
                          ),
                          if (example.isNotEmpty) ...[
                            SizedBox(height: soriFillSize(h, 0.012, 4, 14)),
                            Text(
                              example,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: soriFillSize(h, 0.05, 13, 30),
                                color: Colors.black54,
                                fontStyle: FontStyle.italic,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
