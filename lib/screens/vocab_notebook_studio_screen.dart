import '../data/canonical_companion_art.dart';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/book_page.dart';
import '../models/custom_pack.dart';
import '../motion/transitions.dart';
import '../services/custom_pack_corpus_resolver.dart';
import '../services/custom_pack_service.dart';
import '../services/vocab_deck_source.dart';
import '../services/vocab_nuance_service.dart';
import '../widgets/app_loading.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/card.dart';
import '../widgets/sori/empty_state.dart';
import '../widgets/sori/section_header.dart';
import '../widgets/sori/speakable.dart';
import '../widgets/sori/standard_page.dart';
import '../widgets/sori/tokens.dart';
import '../widgets/sori/window_class.dart';
import 'chosung_quiz_screen.dart';
import 'kkeunmari_screen.dart';
import 'cloze_game_screen.dart';
import 'custom_pack_matching_screen.dart';
import 'custom_pack_play_screen.dart';
import 'custom_pack_quiz_screen.dart';
import 'custom_pack_typing_screen.dart';
import 'pronunciation_studio_screen.dart';
import 'satz_arcade_screen.dart';
import 'scenarios_list_screen.dart';
import 'smalltalk_screen.dart';
import 'speed_match_screen.dart';
import 'vocab_nuance_screen.dart';
import 'word_web_screen.dart';

/// Lets the learner pick notebook rows and start existing games.
/// Own-meaning games use the selected cards. Corpus games use shipped
/// sentences that already name those headwords. No new sentences here.
class VocabNotebookStudioScreen extends StatefulWidget {
  const VocabNotebookStudioScreen({
    super.key,
    required this.packId,
    this.corpusLoader,
  });

  final String packId;
  final Future<CustomPackCorpusLoadResult> Function(CustomPack pack)?
  corpusLoader;

  @override
  State<VocabNotebookStudioScreen> createState() =>
      _VocabNotebookStudioScreenState();
}

class _VocabNotebookStudioScreenState extends State<VocabNotebookStudioScreen> {
  late final Set<int> _kept;
  CustomPackCorpusMatch _corpus = CustomPackCorpusMatch.empty;
  List<String> _failedSources = const <String>[];
  bool _loading = true;

  CustomPack? get _pack => CustomPackService.getById(widget.packId);

  List<ExtractedWord> get _selected {
    final pack = _pack;
    if (pack == null) {
      return const <ExtractedWord>[];
    }
    return <ExtractedWord>[
      for (var i = 0; i < pack.words.length; i++)
        if (_kept.contains(i)) pack.words[i],
    ];
  }

  CustomPackCorpusMatch get _match =>
      _corpus.restrictTo(_selected.map((word) => word.korean));

  bool get _loadFailed => _failedSources.isNotEmpty;

  @override
  void initState() {
    super.initState();
    final pack = _pack;
    _kept = <int>{for (var i = 0; i < (pack?.words.length ?? 0); i++) i};
    _loadCorpus();
  }

  Future<void> _loadCorpus() async {
    final pack = _pack;
    if (pack == null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return;
    }
    if (mounted) {
      setState(() => _loading = true);
    }
    try {
      final result = widget.corpusLoader != null
          ? await widget.corpusLoader!(pack)
          : await CustomPackCorpusResolver.forWords(
              pack.words.map((word) => word.korean),
            );
      if (!mounted) {
        return;
      }
      setState(() {
        _corpus = result.match;
        _failedSources = result.failedSources;
        _loading = false;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _corpus = CustomPackCorpusMatch.empty;
        _failedSources = const <String>['corpus'];
        _loading = false;
      });
    }
  }

  Future<void> _openPage(Widget page) async {
    await Navigator.of(context)
        .push<void>(SoriTransitions.page<void>((_) => page));
    if (mounted) {
      setState(() {});
    }
  }

  void _toggleAt(int index) {
    setState(() {
      if (_kept.contains(index)) {
        _kept.remove(index);
      } else {
        _kept.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final pack = _pack;
    if (pack == null) {
      return SoriStandardFrame(
        appBarTitle: t.vocabNotebookStudioTitle,
        maxWidth: SoriMaxWidth.form,
        padding: const EdgeInsets.all(Spacing.lg),
        builder: (context, resolvedPadding) => Padding(
          padding: resolvedPadding,
          child: Center(
            child: SoriEmptyState(
              asset: CanonicalCompanionArt.baekhoSeated,
              icon: Icons.help_outline,
              title: t.customPackNotFoundTitle,
              body: t.customPackNotFoundBody,
            ),
          ),
        ),
      );
    }

    final language = Localizations.localeOf(context).languageCode == 'en'
        ? 'en'
        : 'de';
    final selected = _selected;
    final match = _match;
    final source = VocabDeckSource(packId: pack.id, words: selected);
    final ownVocab = source.vocabulary;
    final ownChosung = source.chosung;
    final studyRelations = VocabNuanceService.studyClustersFor(selected, match.wordWeb);
    final hasNuance = studyRelations.isNotEmpty || VocabNuanceService.questionsFor(
      selected,
      language: language,
      canonical: match.wordWeb,
    ).isNotEmpty;
    final surfaces = SoriSurfaces.of(context);

    return SoriStandardPage(
      appBarTitle: t.vocabNotebookStudioTitle,
      maxWidth: SoriMaxWidth.form,
      // W10 T-V2(2026-09-05): 단어 카드 목록이 길어질 수 있는 화면이라, 짧을
      // 때만(≤6) 세로 중앙 채움을 쓴다 — 길면 기존 ListView 스크롤을 유지한다.
      fill: pack.words.length <= 6,
      children: <Widget>[
        Text(t.vocabNotebookStudioHint, style: SoriTextTheme.of(context).body),
        const SizedBox(height: Spacing.md),
        Row(
          children: <Widget>[
            Expanded(
              child: SoriButton.ghost(
                label: t.vocabNotebookStudioSelectAll,
                onTap: () => setState(() {
                  _kept
                    ..clear()
                    ..addAll(Iterable<int>.generate(pack.words.length));
                }),
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: SoriButton.ghost(
                label: t.vocabNotebookStudioSelectNone,
                onTap: () {
                  setState(() {
                    _kept.clear();
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        ...List<Widget>.generate(pack.words.length, (index) {
          final word = pack.words[index];
          final kept = _kept.contains(index);
          return Padding(
            key: ValueKey<String>('notebook-word-$index'),
            padding: const EdgeInsets.only(bottom: Spacing.sm),
            child: SoriCard(
              variant: SoriCardVariant.compact,
              accent: kept ? SoriColors.primary : SoriColors.info,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        SoriSpeakable(
                          text: word.korean,
                          child: Text(
                            word.korean,
                            style: SoriTextTheme.of(context).h3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          language == 'en' && word.translationEn.isNotEmpty
                              ? word.translationEn
                              : word.translationDe,
                          style: SoriTextTheme.of(context).bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    key: ValueKey<String>('notebook-word-toggle-$index'),
                    container: true,
                    button: true,
                    enabled: true,
                    selected: kept,
                    label: kept
                        ? t.vocabNotebookDropWord
                        : t.vocabNotebookKeepWord,
                    onTap: () => _toggleAt(index),
                    child: ExcludeSemantics(
                      child: IconButton(
                        tooltip: kept
                            ? t.vocabNotebookDropWord
                            : t.vocabNotebookKeepWord,
                        constraints: const BoxConstraints(
                          minWidth: kMinInteractiveDimension,
                          minHeight: kMinInteractiveDimension,
                        ),
                        onPressed: () => _toggleAt(index),
                        icon: Icon(
                          kept
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: kept ? SoriColors.primary : surfaces.textMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: Spacing.lg),
        Semantics(
          header: true,
          child: SoriSectionHeader(t.vocabNotebookStudioOwnGames),
        ),
        SoriButton.filled(
          label: t.wbStudyCards,
          fullWidth: true,
          onTap: selected.isEmpty
              ? null
              : () => _openPage(
                  CustomPackPlayScreen(packId: pack.id, words: selected),
                ),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.outlined(
          label: t.wbMatching,
          fullWidth: true,
          onTap: selected.length < 2
              ? null
              : () => _openPage(
                  CustomPackMatchingScreen(packId: pack.id, words: selected),
                ),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.outlined(
          label: t.wbTyping,
          fullWidth: true,
          onTap: selected.isEmpty
              ? null
              : () => _openPage(
                  CustomPackTypingScreen(packId: pack.id, words: selected),
                ),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.outlined(
          label: t.wbQuiz,
          fullWidth: true,
          onTap: selected.length < 4
              ? null
              : () => _openPage(
                  CustomPackQuizScreen(packId: pack.id, words: selected),
                ),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.outlined(
          label: t.vocabNotebookNuanceCta,
          fullWidth: true,
          accent: SoriColors.goldOnLight,
          onTap: !hasNuance
              ? null
              : () => _openPage(
                  VocabNuanceScreen(
                    packId: pack.id,
                    words: selected,
                    canonical: match.wordWeb,
                  ),
                ),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.outlined(
          label: t.vocabNotebookStudioSpeed(ownVocab.length),
          fullWidth: true,
          onTap: ownVocab.length < 2
              ? null
              : () => _openPage(SpeedMatchScreen(source: source)),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.outlined(
          label: t.vocabNotebookStudioChosung(ownChosung.length),
          fullWidth: true,
          onTap: ownChosung.isEmpty
              ? null
              : () => _openPage(ChosungQuizScreen(source: source)),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.outlined(
          label: t.kkeunmariTitle,
          fullWidth: true,
          onTap: selected.isEmpty
              ? null
              : () => _openPage(KkeunmariScreen(source: source)),
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          t.kkeunmariSelectionHint,
          style: SoriTextTheme.of(context).caption
              .copyWith(color: surfaces.textMuted),
        ),
        const SizedBox(height: Spacing.lg),
        Semantics(
          header: true,
          child: SoriSectionHeader(t.vocabNotebookStudioCorpusGames),
        ),
        Text(
          t.vocabNotebookStudioCorpusHint,
          style: SoriTextTheme.of(context).caption
              .copyWith(color: surfaces.textMuted),
        ),
        const SizedBox(height: Spacing.sm),
        if (_loading)
          Padding(
            padding: EdgeInsets.symmetric(vertical: Spacing.lg),
            child: AppLoading(message: t.vocabNotebookStudioLoading),
          )
        else ...<Widget>[
          if (_loadFailed) ...<Widget>[
            SoriCard(
              variant: SoriCardVariant.compact,
              accent: SoriColors.danger,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.sync_problem_outlined,
                          color: SoriColors.danger,
                        ),
                        const SizedBox(width: Spacing.sm),
                        Expanded(
                          child: Text(
                            t.vocabNotebookStudioLoadFailed,
                            style: SoriTextTheme.of(context).body,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  Semantics(
                    key: const ValueKey<String>('notebook-studio-retry'),
                    container: true,
                    button: true,
                    enabled: true,
                    label: t.btnRetry,
                    onTap: _loadCorpus,
                    child: ExcludeSemantics(
                      child: SoriButton.outlined(
                        label: t.btnRetry,
                        fullWidth: true,
                        onTap: _loadCorpus,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.sm),
          ],
          SoriButton.outlined(
            label: t.vocabNotebookStudioCloze(match.cloze.length),
            fullWidth: true,
            onTap: match.cloze.isEmpty
                ? null
                : () => _openPage(ClozeGameScreen(items: match.cloze)),
          ),
          const SizedBox(height: Spacing.sm),
          SoriButton.outlined(
            label: t.vocabNotebookStudioSatz(match.satz.length),
            fullWidth: true,
            onTap: match.satz.isEmpty
                ? null
                : () => _openPage(SatzArcadeScreen(items: match.satz)),
          ),
          const SizedBox(height: Spacing.sm),
          SoriButton.outlined(
            label: t.vocabNotebookStudioSmalltalk(match.smalltalk.length),
            fullWidth: true,
            onTap: match.smalltalk.isEmpty
                ? null
                : () => _openPage(SmalltalkScreen(phrases: match.smalltalk)),
          ),
          const SizedBox(height: Spacing.sm),
          SoriButton.outlined(
            label: t.vocabNotebookStudioPronunciation(
              match.pronunciation.length,
            ),
            fullWidth: true,
            onTap: match.pronunciation.isEmpty
                ? null
                : () => _openPage(
                    PronunciationStudioScreen(phrases: match.pronunciation),
                  ),
          ),
          const SizedBox(height: Spacing.sm),
          SoriButton.outlined(
            label: t.vocabNotebookStudioScenarios(match.scenarios.length),
            fullWidth: true,
            onTap: match.scenarios.isEmpty
                ? null
                : () => _openPage(
                    ScenariosListScreen(
                      scenarioIds: {
                        for (final scenario in match.scenarios) scenario.id,
                      },
                    ),
                  ),
          ),
          const SizedBox(height: Spacing.sm),
          SoriButton.outlined(
            label: t.vocabNotebookStudioWordWeb(match.wordWeb.length),
            fullWidth: true,
            onTap: match.wordWeb.isEmpty
                ? null
                : () => _openPage(
                    WordWebScreen(
                      clusterLoader: () async => match.wordWeb,
                      seenLoader: () => {
                        for (final cluster in match.wordWeb) cluster.sourceKo,
                      },
                    ),
                  ),
          ),
          if (!match.hasCuratedItems &&
              selected.isNotEmpty &&
              !_loadFailed) ...<Widget>[
            const SizedBox(height: Spacing.md),
            Semantics(
              liveRegion: true,
              child: SoriCard(
                variant: SoriCardVariant.compact,
                accent: SoriColors.info,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: SoriColors.info,
                    ),
                    const SizedBox(width: Spacing.sm),
                    Expanded(
                      child: Text(
                        t.vocabNotebookStudioNoCorpus,
                        style: SoriTextTheme.of(context).bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}
