import 'package:flutter/material.dart';

import '../data/sori_activity_catalog.dart';
import '../l10n/generated/app_localizations.dart';
import '../screens/course_listening_screen.dart';
import '../screens/course_pronunciation_screen.dart';
import '../screens/course_smalltalk_screen.dart';
import '../screens/scenarios_list_screen.dart';
import '../services/account/cloud_write_session.dart';
import '../services/course_activity_scope.dart';
import '../services/course_study_progress.dart';
import '../services/local_data_lifetime.dart';
import 'app_error.dart';
import 'app_loading.dart';
import 'course_game_activity.dart';
import 'course_reference_activity.dart';
import 'sori/localized_copy.dart';
import 'sori/study_frame.dart';

/// Resolves default tab activity content against this account's workbook.
class CourseActivityEntry extends StatefulWidget {
  const CourseActivityEntry({super.key, required this.route});
  final String route;

  @override
  State<CourseActivityEntry> createState() => _CourseActivityEntryState();
}

class _CourseActivityEntryState extends State<CourseActivityEntry> {
  AssetBundle? _bundle;
  late Future<CourseActivityScope> _load;

  @override
  void initState() {
    super.initState();
    LocalDataLifetime.changes.addListener(_reload);
    cloudWriteSessionController.changes.addListener(_reload);
    CourseStudyProgressStore.activityChanges.addListener(_refreshPractice);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (!identical(bundle, _bundle)) {
      _bundle = bundle;
      _load = CourseActivityScope.load(bundle);
    }
  }

  void _refreshPractice() {
    // When the entry itself is teaching the first lesson, its player owns navigation.
    if (widget.route == '/hangul' &&
        ModalRoute.of(context)?.isCurrent == true) {
      return;
    }
    _reload();
  }

  void _reload() => setState(() => _load = CourseActivityScope.load(_bundle));

  @override
  void dispose() {
    LocalDataLifetime.changes.removeListener(_reload);
    cloudWriteSessionController.changes.removeListener(_reload);
    CourseStudyProgressStore.activityChanges.removeListener(_refreshPractice);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<CourseActivityScope>(
    key: ObjectKey(_load),
    future: _load,
    builder: (context, snapshot) {
      final scope = snapshot.data;
      if (scope == null) {
        return SoriStudyFrame(
          title: localCopy(context, activityForRoute(widget.route)!.title),
          cMaterial: true,
          cPaperBody: true,
          child: snapshot.hasError
              ? AppError(
                  message: AppL10n.of(context).loadErrorTryAgain,
                  onRetry: _reload,
                )
              : const AppLoading(),
        );
      }
      return switch (widget.route) {
        '/listening' => CourseListeningScreen(scope: scope),
        '/pronunciation' => CoursePronunciationScreen(scope: scope),
        '/smalltalk' => CourseSmalltalkScreen(scope: scope),
        '/scenarios' => ScenariosListScreen.fromRouteArguments(scope),
        '/hangul' ||
        '/vocab' ||
        '/grammar' ||
        '/calligraphy' ||
        '/review/hub' ||
        '/word_web' => CourseReferenceActivity(
          route: widget.route,
          scope: scope,
        ),
        _ => CourseGameActivity(route: widget.route, scope: scope),
      };
    },
  );
}
