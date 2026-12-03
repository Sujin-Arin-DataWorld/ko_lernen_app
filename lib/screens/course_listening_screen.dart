import 'package:flutter/material.dart';

import '../features/content_learning/course_listening_tasks.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../services/course_activity_scope.dart';
import '../widgets/course_study_exercise.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/speakable.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/tokens.dart';
import 'course_activity_unit_shelf.dart';
import 'quest_engines/diktat_quest.dart';

class CourseListeningScreen extends StatelessWidget {
  const CourseListeningScreen({
    super.key,
    required this.scope,
    this.speak = speakCourseStudyLine,
  });

  final CourseActivityScope scope;
  final CourseStudySpeak speak;

  @override
  Widget build(BuildContext context) => CourseActivityUnitShelf(
    title: AppL10n.of(context).moduleListenTitle,
    scope: scope,
    browseRoute: '/listening',
    openUnit: (unit) => _ListeningUnit(unit: unit, speak: speak),
  );
}

class _ListeningUnit extends StatefulWidget {
  const _ListeningUnit({required this.unit, required this.speak});
  final CourseStudyUnit unit;
  final CourseStudySpeak speak;

  @override
  State<_ListeningUnit> createState() => _ListeningUnitState();
}

class _ListeningUnitState extends State<_ListeningUnit> {
  final _speechLifecycle = ContentSpeechController();
  late final _listening = courseListeningTasks(widget.unit);
  int? _question;
  bool _showText = false;

  int get _count => _listening.length + widget.unit.sentenceGame.length;

  void _next() => setState(() => _question = (_question ?? -1) + 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) {
      _speechLifecycle.subscribe(route);
    }
  }

  @override
  void deactivate() {
    _speechLifecycle.deactivate();
    super.deactivate();
  }

  @override
  void dispose() {
    _speechLifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unit = widget.unit;
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final index = _question;
    return SoriStudyFrame(
      title: t.moduleListenTitle,
      cMaterial: true,
      cPaperBody: true,
      homeEscape: SoriHomeEscape(confirmWhen: index != null && index < _count),
      child: ListView(
        key: ValueKey(index),
        children: [
          Text(
            unit.title.pick(lang),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: Spacing.md),
          if (index == null) ...[
            CourseStudyAudioButtons(
              lines: unit.lessonAudio,
              speak: widget.speak,
            ),
            SoriButton.ghost(
              label: t.courseStudyTranscript,
              onTap: () => setState(() => _showText = !_showText),
            ),
            if (_showText)
              SelectableText(
                unit.lessonAudio.map((line) => line.textKo).join('\n'),
              ),
            if (_count > 0)
              SoriButton.filled(
                label: t.courseStudyStartExercise,
                onTap: _next,
              ),
            if (_listening.length > 1)
              ExpansionTile(
                title: Text(t.courseStudyGames),
                children: [
                  for (final (position, task) in _listening.indexed)
                    ListTile(
                      key: ValueKey(task.id),
                      title: Text(task.prompt.pick(lang)),
                      onTap: () => setState(() => _question = position),
                    ),
                ],
              ),
          ] else if (index >= _count) ...[
            Text(t.courseStudyCompletedPractice),
            SoriButton.filled(
              label: t.btnClose,
              onTap: () => Navigator.pop(context),
            ),
          ] else ...[
            Text(t.courseStudyCount(index + 1, _count)),
            const SizedBox(height: Spacing.sm),
            if (index < _listening.length)
              CourseStudyExercise(
                item: _listening[index],
                speak: widget.speak,
                reviewLesson: unit.lesson.pick(lang),
                // This activity reviews material independently of the course path.
                onRecord: (_) async => true,
                onNext: _next,
                allowNextAfterReview: true,
              )
            else
              DiktatQuest(
                data: unit.sentenceGame[index - _listening.length]
                    .toQuestData(),
                onComplete: (_) {},
                onContinue: _next,
                isLast: index + 1 == _count,
                allowDontKnow: true,
              ),
          ],
        ],
      ),
    );
  }
}
