import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../motion/transitions.dart';
import '../screens/quest_engines/quest_models.dart';
import '../screens/quest_engines/satz_bauen_quest.dart';
import '../services/satz_loader.dart';
import 'sori/button.dart';
import 'sori/study_frame.dart';

/// Reuse the sentence arcade's tiles with only examples shown in this lesson.
class CourseSentenceGameButton extends StatelessWidget {
  const CourseSentenceGameButton({
    super.key,
    required this.items,
    this.onResult,
  });

  final List<SatzSentence> items;
  final Future<void> Function(bool correct)? onResult;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return SoriButton.outlined(
      key: const ValueKey('course-sentence-game'),
      icon: Icons.view_module_outlined,
      label: AppL10n.of(context).courseStudyBuildSentence,
      onTap: () => Navigator.of(context).push<void>(
        SoriTransitions.page<void>((_) => _UnitSentences(items, onResult)),
      ),
    );
  }
}

class _UnitSentences extends StatefulWidget {
  const _UnitSentences(this.items, this.onResult);
  final List<SatzSentence> items;
  final Future<void> Function(bool correct)? onResult;

  @override
  State<_UnitSentences> createState() => _UnitSentencesState();
}

class _UnitSentencesState extends State<_UnitSentences> {
  int _index = 0;
  bool _saving = false;
  bool _ready = false;
  bool _roundCorrect = true;
  bool? _retry;

  Future<void> _record(bool firstTry) async {
    if (_saving) {
      return;
    }
    setState(() {
      _saving = true;
      _retry = null;
    });
    try {
      if (!firstTry || _index == widget.items.length - 1) {
        await widget.onResult?.call(_roundCorrect && firstTry);
      }
      if (mounted) {
        setState(() {
          _roundCorrect = _roundCorrect && firstTry;
          _ready = true;
          _saving = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _retry = firstTry;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final finished = _index == widget.items.length;
    return SoriStudyFrame(
      title: t.courseStudyBuildSentence,
      eyebrow: finished
          ? null
          : t.courseStudyCount(_index + 1, widget.items.length),
      child: finished
          ? Center(
              child: SoriButton.filled(
                onTap: () => Navigator.of(context).pop(),
                label: t.courseStudyCompletedPractice,
              ),
            )
          : _retry != null
          ? Center(
              child: SoriButton.filled(
                onTap: () => _record(_retry!),
                label: t.btnRetry,
              ),
            )
          : SoriAdaptiveStudyBody(
              minHeight: 520,
              child: SatzBauenQuest(
                key: ValueKey(widget.items[_index].id),
                data: widget.items[_index].toQuestData(),
                allowDontKnow: true,
                isLast: _index == widget.items.length - 1,
                onContinue: !_ready
                    ? null
                    : () => setState(() {
                        _index++;
                        _ready = false;
                      }),
                onComplete: (QuestResult result) =>
                    _record(result.passed && result.firstTry),
              ),
            ),
    );
  }
}
