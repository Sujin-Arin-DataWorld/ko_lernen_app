import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import 'course_study_exercise.dart';
import 'sori/button.dart';
import 'sori/tokens.dart';

class CourseReadingCards extends StatefulWidget {
  const CourseReadingCards({
    super.key,
    required this.readings,
    required this.speak,
  });
  final List<CourseStudyReading> readings;
  final CourseStudySpeak speak;

  @override
  State<CourseReadingCards> createState() => _CourseReadingCardsState();
}

class _CourseReadingCardsState extends State<CourseReadingCards> {
  int _index = 0;
  bool _checked = false;

  @override
  void didUpdateWidget(CourseReadingCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.readings != oldWidget.readings) {
      _index = 0;
      _checked = false;
    }
  }

  void _move(int step) => setState(() {
    _index += step;
    _checked = false;
  });

  @override
  Widget build(BuildContext context) {
    if (widget.readings.isEmpty) {
      return const SizedBox.shrink();
    }
    final t = AppL10n.of(context);
    final card = widget.readings[_index];
    final showAudio = card.modelFirst || _checked;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.inset),
        child: Column(
          children: [
            Text(card.modelFirst ? t.courseReadModelFirst : t.courseReadFirst),
            Semantics(
              liveRegion: true,
              child: Text(
                card.text,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            if (showAudio) ...[
              if (card.sound case final sound?) Text(sound),
              if (card.audio.isNotEmpty)
                CourseStudyAudioButtons(
                  key: ValueKey(card.text),
                  lines: card.audio,
                  speak: widget.speak,
                ),
            ] else
              SoriButton.ghost(
                onTap: () => setState(() => _checked = true),
                label: t.courseCheckReading,
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: t.legacyVocabPrevious,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _index == 0 ? null : () => _move(-1),
                ),
                Text('${_index + 1} / ${widget.readings.length}'),
                IconButton(
                  tooltip: t.btnNext,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _index + 1 == widget.readings.length
                      ? null
                      : () => _move(1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
