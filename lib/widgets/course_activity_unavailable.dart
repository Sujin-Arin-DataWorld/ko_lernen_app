import 'package:flutter/material.dart';

import '../data/sori_activity_catalog.dart';
import '../l10n/generated/app_localizations.dart';
import '../services/course_activity_scope.dart';
import 'sori/button.dart';
import 'sori/localized_copy.dart';
import 'sori/study_frame.dart';
import 'sori/tokens.dart';

class CourseActivityUnavailable extends StatelessWidget {
  const CourseActivityUnavailable({super.key, required this.route});
  final String route;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final activity = activityForRoute(route);
    return SoriStudyFrame(
      title: activity == null
          ? t.courseStudyGames
          : localCopy(context, activity.title),
      cMaterial: true,
      cPaperBody: true,
      child: ListView(
        children: [
          Text(t.courseActivityEmpty),
          const SizedBox(height: Spacing.md),
          SoriButton.filled(
            label: t.courseStudyStartNext,
            onTap: () => Navigator.pushNamed(context, '/course/study'),
          ),
          SoriButton.ghost(
            label: t.courseStudyGames,
            onTap: () => Navigator.pushNamed(context, '/course/practice'),
          ),
          SoriButton.ghost(
            label: t.courseActivityFree,
            onTap: () => Navigator.pushNamed(
              context,
              route,
              arguments: CourseActivityMode.free,
            ),
          ),
        ],
      ),
    );
  }
}
