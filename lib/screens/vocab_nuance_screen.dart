import '../data/canonical_companion_art.dart';
import '../motion/transitions.dart';
import 'word_web_study_screen.dart';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/book_page.dart';
import '../models/word_relation.dart';
import '../services/word_relation_service.dart';
import '../services/custom_pack_service.dart';
import '../services/sound_service.dart';
import '../services/vocab_nuance_service.dart';
import '../widgets/app_loading.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/card.dart';
import '../widgets/sori/empty_state.dart';
import '../widgets/sori/quiz_choice.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/tokens.dart';

/// Playful comparison of synonyms, register, and Hanja roots using only
/// the words already in the learner's notebook pack.
class VocabNuanceScreen extends StatefulWidget {
  const VocabNuanceScreen({
    super.key,
    required this.packId,
    this.words,
    this.canonical,
  });

  final String packId;
  final List<ExtractedWord>? words;
  final List<WordRelationCluster>? canonical;

  @override
  State<VocabNuanceScreen> createState() => _VocabNuanceScreenState();
}

class _VocabNuanceScreenState extends State<VocabNuanceScreen> {
  int _index = 0;
  int _score = 0;
  String? _picked;
  List<WordRelationCluster>? _roundCanonical;
  late final List<ExtractedWord> _source;

  @override
  void initState() {
    super.initState();
    _source =
        widget.words ??
        CustomPackService.getById(widget.packId)?.words ??
        const [];
  }

  void _pick(
    VocabNuanceQuestion question,
    String korean,
    List<WordRelationCluster> canonical,
  ) {
    if (_picked != null) {
      return;
    }
    final correct = korean == question.correctKorean;
    if (correct) {
      SoundService.correct();
    } else {
      SoundService.wrong();
    }
    setState(() {
      // New catalog data must not replace a question the learner has answered.
      _roundCanonical ??= canonical;
      _picked = korean;
      if (correct) {
        _score++;
      }
    });
  }

  void _continue() {
    setState(() {
      _index++;
      _picked = null;
    });
  }

  String _optionLabel(
    VocabNuanceQuestion question,
    VocabNuanceOption option,
    AppL10n t,
  ) {
    switch (question.kind) {
      case VocabNuanceQuestionKind.sharedMeaning:
        return option.hanja.isEmpty ? t.vocabNotebookNoHanja : option.hanja;
      case VocabNuanceQuestionKind.hanjaRoot:
        if (option.meaning.isEmpty) {
          return option.korean;
        }
        return '${option.korean}  ${option.meaning}';
      case VocabNuanceQuestionKind.relation:
      case VocabNuanceQuestionKind.register:
        return option.korean;
    }
  }

  @override
  Widget build(BuildContext context) {
    final canonical = widget.canonical;
    if (canonical != null) return _buildQuiz(context, _roundCanonical ?? canonical);
    return FutureBuilder<List<WordRelationCluster>>(
      future: WordRelationService.loadFromBundle(
        DefaultAssetBundle.of(context),
      ),
      builder: (context, snapshot) => _buildQuiz(
        context,
        _roundCanonical ?? snapshot.data ?? const [],
        loading: _roundCanonical == null && snapshot.connectionState != ConnectionState.done,
      ),
    );
  }

  Widget _buildQuiz(
    BuildContext context,
    List<WordRelationCluster> canonical, {
    bool loading = false,
  }) {
    final t = AppL10n.of(context);
    final language = Localizations.localeOf(context).languageCode == 'en'
        ? 'en'
        : 'de';
    final pack = CustomPackService.getById(widget.packId);
    if (pack == null) {
      return SoriStudyFrame(
        title: t.vocabNotebookNuanceTitle,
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
    final questions = VocabNuanceService.questionsFor(
      _source,
      language: language,
      canonical: canonical,
    );
    if (questions.isEmpty) {
      if (loading && _source.isNotEmpty) return const AppLoading();
      final study = VocabNuanceService.studyClustersFor(_source, canonical);
      if (study.length == 1) return WordWebStudyScreen(cluster: study.single);
      if (study.isNotEmpty) {
        return SoriStudyFrame(title: t.wordWebTitle, child: ListView(children: [
          for (final cluster in study) ListTile(
            title: Text(cluster.sourceKo),
            subtitle: Text(cluster.sourceGloss(language)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context,
                SoriTransitions.page<void>((_) => WordWebStudyScreen(cluster: cluster))),
          ),
        ]));
      }
      return SoriStudyFrame(
        title: t.vocabNotebookNuanceTitle,
        child: Center(
          child: SoriEmptyState(
            asset: CanonicalCompanionArt.baekhoSeated,
            icon: Icons.compare_arrows_rounded,
            title: t.vocabNotebookNuanceEmptyTitle,
            body: t.vocabNotebookNuanceEmptyBody,
          ),
        ),
      );
    }
    if (_index >= questions.length) {
      final scoreLabel = t.quizScore(_score, questions.length);
      return SoriStudyFrame(
        title: t.vocabNotebookNuanceTitle,
        child: SoriAdaptiveStudyBody(
          minHeight: 300,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Semantics(
                  container: true,
                  liveRegion: true,
                  label: '${t.customPackResultDone} $scoreLabel',
                  excludeSemantics: true,
                  child: Column(
                    children: <Widget>[
                      Text(
                        t.customPackResultDone,
                        style: SoriTextTheme.of(context).h2,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: Spacing.md),
                      Text(
                        scoreLabel,
                        style: SoriTextTheme.of(context).body,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spacing.lg),
                SoriButton.filled(
                  label: t.customPackResultAgain,
                  fullWidth: true,
                  onTap: () => setState(() {
                    _index = 0;
                    _score = 0;
                    _picked = null;
                    _roundCanonical = null;
                  }),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = questions[_index];
    return SoriStudyFrame(
      title: t.vocabNotebookNuanceTitle,
      homeEscape: SoriHomeEscape(confirmWhen: _index > 0 || _picked != null),
      eyebrow: '${_index + 1} / ${questions.length}',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SoriCard(
              variant: SoriCardVariant.hero,
              accent: SoriColors.goldOnLight,
              child: Text(
                question.promptFor(language),
                style: SoriTextTheme.of(context).h3,
              ),
            ),
            const SizedBox(height: Spacing.md),
            ...question.options.map((option) {
              final selected = _picked == option.korean;
              final correct = option.korean == question.correctKorean;
              return Padding(
                padding: const EdgeInsets.only(bottom: Spacing.sm),
                child: QuizChoice(
                  text: _optionLabel(question, option, t),
                  isSelected: selected,
                  revealed: _picked != null,
                  isCorrect: correct,
                  idleBorderColor: SoriColors.primary,
                  semanticTapEnabled: true,
                  onSelected: _picked == null
                      ? () => _pick(question, option.korean, canonical)
                      : null,
                ),
              );
            }),
            if (_picked != null) ...<Widget>[
              const SizedBox(height: Spacing.sm),
              Semantics(
                liveRegion: true,
                label: question.explanationFor(language),
                excludeSemantics: true,
                child: Text(
                  question.explanationFor(language),
                  style: SoriTextTheme.of(context).body,
                ),
              ),
              const SizedBox(height: Spacing.md),
              SoriButton.filled(
                label: t.btnNext,
                fullWidth: true,
                onTap: _continue,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
