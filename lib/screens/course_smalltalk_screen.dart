import 'package:flutter/material.dart';

import '../features/content_learning/content_learning_catalog.dart';
import '../features/content_learning/content_learning_models.dart';
import '../features/content_learning/content_learning_service.dart';
import '../features/content_learning/content_lesson_screen.dart';
import '../features/scenarios/course_conversation_links.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../motion/transitions.dart';
import '../services/course_activity_scope.dart';
import '../services/catalog_history_lease.dart';
import '../widgets/app_error.dart';
import '../widgets/app_loading.dart';
import '../widgets/course_study_exercise.dart';
import '../widgets/course_activity_detail.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/tokens.dart';
import 'course_activity_unit_shelf.dart';

// Each of these transfer prompts asks the learner to speak to a conversation
// partner. Pronunciation drills, speeches and written submissions stay in the
// activities that teach them.
const _speakingUnits = {
  'L01.U01',
  'L01.U02',
  'L01.U03',
  'L01.U05',
  'L01.U06',
  'L01.U07',
  'L01.U10',
  'L02.U02',
  'L02.U03',
  'L02.U05',
  'L02.U06',
  'L02.U08',
  'L03.U01',
  'L03.U02',
  'L03.U03',
  'L03.U04',
  'L03.U06',
  'L03.U07',
  'L04.U01',
  'L04.U04',
  'L04.U05',
  'L04.U06',
  'L05.U01',
  'L05.U02',
  'L05.U05',
  'L06.U01',
  'L06.U02',
  'L06.U03',
  'L06.U05',
  'L06.U07',
  'L07.U01',
  'L07.U02',
  'L07.U06',
  'L07.U07',
  'L08.U02',
  'L08.U03',
  'L08.U04',
  'L09.U02',
  'L09.U04',
  'L09.U06',
  'L09.U09',
  'L10.U03',
  'L10.U06',
  'L11.U02',
  'L12.U02',
};

CourseStudyItem? courseSmalltalkExercise(CourseStudyUnit unit) =>
    !_speakingUnits.contains(unit.id)
    ? null
    : unit.items
          .where(
            (item) =>
                item.id == '${unit.id}.transfer' &&
                item.skill == 'speaking' &&
                item.kind == 'selfCheck',
          )
          .firstOrNull;

class CourseSmalltalkScreen extends StatelessWidget {
  const CourseSmalltalkScreen({super.key, required this.scope});

  final CourseActivityScope scope;

  @override
  Widget build(BuildContext context) => CourseActivityUnitShelf(
    scope: scope,
    title: AppL10n.of(context).smalltalkTitle,
    browseRoute: '/smalltalk',
    includeUnit: (unit) =>
        courseSmalltalkLessonIds.containsKey(unit.id) ||
        courseSmalltalkExercise(unit) != null,
    openUnit: (unit) => _SmalltalkUnit(unit: unit),
  );
}

class _SmalltalkUnit extends StatefulWidget {
  const _SmalltalkUnit({required this.unit});
  final CourseStudyUnit unit;

  @override
  State<_SmalltalkUnit> createState() => _SmalltalkUnitState();
}

class _SmalltalkUnitState extends State<_SmalltalkUnit> {
  late Future<List<ContentLesson>> _lessons = _readLessons();
  final _lifetime = CatalogHistoryLease.capture();
  bool _opening = false;
  bool _startFailed = false;

  Future<List<ContentLesson>> _readLessons() async {
    final ids = courseSmalltalkLessonIds[widget.unit.id] ?? const <String>[];
    if (ids.isEmpty) {
      return const [];
    }
    final catalog = await ContentLearningCatalog.load(
      LearningContentKind.smalltalk,
    );
    final byId = {for (final lesson in catalog) lesson.id: lesson};
    return [for (final id in ids) byId[id]!];
  }

  Future<void> _open(ContentLesson lesson, List<ContentLesson> lessons) async {
    if (_opening || !_lifetime.isCurrent) {
      return;
    }
    setState(() {
      _opening = true;
      _startFailed = false;
    });
    try {
      await ContentLearningService.startLesson(lesson, lessons);
      if (!mounted || !_lifetime.isCurrent) {
        return;
      }
      await Navigator.of(context).push(
        SoriTransitions.page<void>(
          (_) => CourseActivityDetail(
            lease: _lifetime,
            browseRoute: '/smalltalk',
            child: ContentLessonScreen(lesson: lesson, scope: lessons),
          ),
          settings: const RouteSettings(name: '/content/lesson'),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _startFailed = true);
      }
    } finally {
      if (mounted) {
        setState(() => _opening = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final unit = widget.unit;
    return SoriStudyFrame(
      title: unit.title.pick(lang),
      cMaterial: true,
      cPaperBody: true,
      child: ListView(
        children: [
          FutureBuilder<List<ContentLesson>>(
            future: _lessons,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return AppError(
                  message: t.contentLearningError,
                  onRetry: () => setState(() => _lessons = _readLessons()),
                );
              }
              final lessons = snapshot.data;
              if (lessons == null) {
                return const AppLoading();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final lesson in lessons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Spacing.md),
                      child: SoriButton.outlined(
                        key: ValueKey(lesson.id),
                        label: lesson.title.pick(lang),
                        onTap: _opening ? null : () => _open(lesson, lessons),
                      ),
                    ),
                  if (_startFailed) Text(t.contentLearningError),
                ],
              );
            },
          ),
          if (courseSmalltalkExercise(unit) case final item?) ...[
            Text(
              t.courseStudyTransfer,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: Spacing.sm),
            CourseStudyExercise(
              key: ValueKey(item.id),
              item: item,
              recordSpokenResponse: true,
              reviewLesson: unit.lesson.pick(lang),
              onRecord: (_) async => _lifetime.isCurrent,
              onNext: () => Navigator.pop(context),
            ),
          ],
        ],
      ),
    );
  }
}
