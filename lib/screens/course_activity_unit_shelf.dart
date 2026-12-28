import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../motion/transitions.dart';
import '../services/course_activity_scope.dart';
import '../services/catalog_history_lease.dart';
import '../widgets/course_activity_detail.dart';
import '../widgets/course_activity_unavailable.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/card.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/tokens.dart';

/// Unit picker shared by activities that practise the learner's course material.
class CourseActivityUnitShelf extends StatelessWidget {
  const CourseActivityUnitShelf({
    super.key,
    required this.scope,
    required this.title,
    required this.openUnit,
    this.includeUnit,
    required this.browseRoute,
  });

  final CourseActivityScope scope;
  final String title;
  final Widget Function(CourseStudyUnit unit) openUnit;
  final bool Function(CourseStudyUnit unit)? includeUnit;
  final String browseRoute;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final units = scope.units.where((unit) => includeUnit?.call(unit) ?? true);
    if (units.isEmpty) {
      return CourseActivityUnavailable(route: browseRoute);
    }
    final unitPositions = {
      for (final level in scope.catalog.levels)
        for (final (index, unit) in level.units.indexed)
          unit.id: t.learningFocusCoursePosition(
            level.title.pick(lang),
            index + 1,
          ),
    };
    return SoriStudyFrame(
      title: title,
      cMaterial: true,
      cPaperBody: true,
      child: ListView(
        children: [
          Text(
            t.courseStudyGames,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: Spacing.md),
          SoriButton.ghost(
            label: t.courseActivityFree,
            onTap: () => Navigator.pushNamed(
              context,
              browseRoute,
              arguments: CourseActivityMode.free,
            ),
          ),
          for (final unit in units)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.sm),
              child: SoriCard(
                key: ValueKey(unit.id),
                cMaterial: true,
                onTap: () {
                  final lease = CatalogHistoryLease.capture();
                  Navigator.push(
                    context,
                    SoriTransitions.page<void>(
                      (_) => CourseActivityDetail(
                        lease: lease,
                        browseRoute: browseRoute,
                        child: openUnit(unit),
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unitPositions[unit.id]!,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          Text(
                            unit.title.pick(lang),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
