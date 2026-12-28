import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import 'sori/button.dart';
import 'sori/study_frame.dart';

/// Unit exercises return to the lesson without issuing an arcade reward.
class CourseGameResult extends StatelessWidget {
  const CourseGameResult({super.key, required this.score});
  final String score;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return SoriStudyFrame(
      title: t.courseStudyCompletedPractice,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(score, style: Theme.of(context).textTheme.titleLarge),
            SoriButton.filled(
              onTap: () => Navigator.pop(context),
              label: t.btnClose,
            ),
          ],
        ),
      ),
    );
  }
}
