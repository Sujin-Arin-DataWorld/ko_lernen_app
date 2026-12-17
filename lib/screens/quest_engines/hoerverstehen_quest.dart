import '../../services/haptic_service.dart';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/scenario.dart';
import '../../services/sound_service.dart';
import '../../widgets/sori/speakable.dart';
import '../../widgets/sori/tokens.dart';
import 'quest_content.dart';
import 'quest_flow.dart';
import 'quest_layout.dart';
import 'quest_models.dart';
import 'quest_text.dart';

/// Listening quest with immediate judgment after selecting an answer.
class HoerverstehenQuest extends StatefulWidget {
  const HoerverstehenQuest({
    super.key,
    required this.data,
    required this.onComplete,
    this.audioEnabled = true,
    this.transcriptTranslation = '',
    this.onContinue,
    this.isLast = false,
    this.allowDontKnow = false,
    this.correctFeedback = const SoriQuestCorrectFeedback(),
  });

  final Map<String, dynamic> data;
  final void Function(QuestResult) onComplete;
  final bool audioEnabled;

  /// Authored translation of the audio, distinct from an inference answer.
  final String transcriptTranslation;
  final VoidCallback? onContinue;
  final bool isLast;
  final bool allowDontKnow;
  final SoriQuestCorrectFeedback correctFeedback;

  @override
  State<HoerverstehenQuest> createState() => _HoerverstehenQuestState();
}

class _HoerverstehenQuestState extends State<HoerverstehenQuest> {
  int _selected = -1;
  int _tries = 0;
  int? _lastWrong;
  bool? _resolved;
  bool _reported = false;

  List<Map<String, dynamic>> get _options {
    final raw = widget.data['options'] as List? ?? const [];
    return raw.map((e) => e as Map<String, dynamic>).toList();
  }

  int get _correctIndex => (widget.data['correctIndex'] as num?)?.toInt() ?? 0;
  String get _audioKo => (widget.data['audioKo'] as String?) ?? '';

  String _localizedDataText(String key, String languageCode) {
    final raw = widget.data[key];
    if (raw is String) return raw;
    if (raw is Map) {
      final localized = raw[languageCode] ?? raw['de'] ?? raw['en'];
      return localized is String ? localized : '';
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.audioEnabled && _hasContent) {
        SoriSpeech.speak(_audioKo);
      }
    });
  }

  Future<void> _playTts() async {
    if (!widget.audioEnabled) return;
    HapticService.selectionClick();
    await SoriSpeech.speak(_audioKo);
  }

  void _select(int index) {
    if (_resolved != null) return;
    HapticService.selectionClick();
    setState(() {
      _selected = index;
      _lastWrong = null;
    });
    _check();
  }

  void _report(bool passed) {
    if (_reported) return;
    _reported = true;
    widget.onComplete(
      QuestResult(passed: passed, firstTry: passed && _tries == 0),
    );
  }

  void _check() {
    if (_selected < 0 || _resolved != null) return;
    if (_selected == _correctIndex) {
      widget.correctFeedback.play(context);
      setState(() => _resolved = true);
      _report(true);
      return;
    }
    SoundService.wrong();
    _tries++;
    if (_tries >= 2) {
      setState(() {
        _lastWrong = _selected;
        _selected = _correctIndex;
        _resolved = false;
      });
      _report(false);
    } else {
      setState(() => _lastWrong = _selected);
    }
  }

  void _revealAnswer() {
    if (_resolved != null) return;
    HapticService.selectionClick();
    setState(() {
      _selected = _correctIndex;
      _lastWrong = null;
      _resolved = false;
    });
    _report(false);
  }

  SoriAnswerState _stateFor(int index) {
    if (_resolved != null && index == _correctIndex) {
      return SoriAnswerState.correct;
    }
    if (_lastWrong == index) return SoriAnswerState.wrong;
    if (_selected == index) return SoriAnswerState.selected;
    return SoriAnswerState.idle;
  }

  bool get _hasContent =>
      hasPlayableQuestContent(QuestType.hoerverstehen, widget.data);

  @override
  Widget build(BuildContext context) {
    if (!_hasContent) {
      return const SoriQuestEmptyState();
    }
    final t = AppL10n.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final surfaces = SoriSurfaces.of(context);
    final orderedOptions = questDisplayOrder(_options.length, _audioKo);
    final question = _localizedDataText('question', languageCode);
    final instruction = _localizedDataText('instruction', languageCode);
    final explanation = _localizedDataText('explanation', languageCode).trim();

    return QuestLayout(
      showTtsSpeed: true,
      action: ScenarioQuestAction(
        canSubmit: false,
        onSubmit: null,
        resolved: _resolved,
        onContinue: widget.onContinue,
        isLast: widget.isLast,
        pendingHint: _tries == 1 ? t.questTryAgainHint : null,
        onDontKnow: widget.allowDontKnow ? _revealAnswer : null,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoriPromptCard(
            key: const ValueKey('quest-audio'),
            sentence: _resolved != null
                ? _audioKo
                : (question.isEmpty ? t.questListeningQuestion : question),
            onReplay: widget.audioEnabled ? _playTts : null,
          ),
          if (_resolved != null) ...[
            if (widget.transcriptTranslation.trim().isNotEmpty) ...[
              const SizedBox(height: Spacing.sm),
              Text(
                widget.transcriptTranslation,
                style: SoriTextTheme.of(context).gloss,
              ),
            ],
            if (explanation.isNotEmpty) ...[
              const SizedBox(height: Spacing.sm),
              Text(explanation, style: SoriTextTheme.of(context).bodySmall),
            ],
          ],
          if (instruction.isNotEmpty) ...[
            const SizedBox(height: Spacing.xs),
            Text(
              instruction,
              style: SoriTextTheme.of(context).bodySmall
                  .copyWith(color: surfaces.textMuted),
            ),
          ],
          const SizedBox(height: SoriGaps.questionToOptions),
          for (final (position, index) in orderedOptions.indexed) ...[
            SoriAnswerTile(
              key: ValueKey('answer-$index'),
              label: languageCode == 'en'
                  ? (_options[index]['en'] as String? ?? '')
                  : (_options[index]['de'] as String? ?? ''),
              index: position,
              state: _stateFor(index),
              selected: _selected == index,
              onTap: _resolved == null ? () => _select(index) : null,
            ),
            const SizedBox(height: SoriGaps.optionGap),
          ],
        ],
      ),
    );
  }
}
