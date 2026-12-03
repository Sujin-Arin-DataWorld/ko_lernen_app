import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../motion/transitions.dart';
import 'course_study_exercise.dart';
import 'sori/study_frame.dart';

/// Repeat a specific communicative goal without modifying checkpoint results.
class CourseObjectivePractice extends StatelessWidget {
  const CourseObjectivePractice({
    super.key,
    required this.unit,
    this.speak = speakCourseStudyLine,
  });
  final CourseStudyUnit unit;
  final CourseStudySpeak speak;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return ExpansionTile(
      title: Text(AppL10n.of(context).courseObjectivePractice),
      children: [
        for (final item in unit.objectivePractice)
          ListTile(
            key: ValueKey(item.id),
            title: Text(item.prompt.pick(lang)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              SoriTransitions.page<void>(
                (pageContext) => SoriStudyFrame(
                  title: unit.title.pick(lang),
                  cMaterial: true,
                  cPaperBody: true,
                  child: ListView(
                    children: [
                      CourseStudyExercise(
                        item: item,
                        speak: speak,
                        reviewLesson: unit.lesson.pick(lang),
                        onRecord: (_) async => true,
                        onNext: () => Navigator.pop(pageContext),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
