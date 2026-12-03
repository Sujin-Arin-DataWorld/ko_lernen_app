import 'dart:convert';

import 'package:flutter/material.dart';

import '../features/scenarios/course_conversation_links.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../services/catalog_history_lease.dart';
import '../services/course_activity_scope.dart';
import '../services/course_study_progress.dart';
import '../services/pronunciation_recorder.dart';
import '../widgets/app_error.dart';
import '../widgets/app_loading.dart';
import '../widgets/course_activity_unavailable.dart';
import '../widgets/course_activity_detail.dart';
import '../widgets/course_study_exercise.dart';
import '../widgets/sori/study_frame.dart';
import '../widgets/sori/tokens.dart';

/// Rehearses the workbook situation without recording mastery, stars or XP.
class CourseScenarioScreen extends StatefulWidget {
  const CourseScenarioScreen({
    super.key,
    required this.unitId,
    this.scope,
    this.speak = speakCourseStudyLine,
    this.createRecorder = RecordPronunciationRecorder.new,
  });

  final String? unitId;
  final CourseActivityScope? scope;
  final CourseStudySpeak speak;
  final PronunciationRecorder Function() createRecorder;

  @override
  State<CourseScenarioScreen> createState() => _CourseScenarioScreenState();
}

typedef _Scene = ({
  CourseStudyUnit unit,
  List<CourseStudyItem> items,
  String? writtenCue,
  List<CourseStudyAudio>? spokenCues,
});

class _CourseScenarioScreenState extends State<CourseScenarioScreen> {
  late Future<_Scene?> _scene;
  final _lease = CatalogHistoryLease.capture();
  int _index = 0;
  bool _finished = false;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requested) {
      _requested = true;
      _scene = _load();
    }
  }

  Future<_Scene?> _load() async {
    final assets = DefaultAssetBundle.of(context);
    final scope = widget.scope ?? await CourseActivityScope.load(assets);
    final unit = scope.units.where((u) => u.id == widget.unitId).firstOrNull;
    if (unit == null || !_lease.isCurrent) {
      return null;
    }
    final transfer = courseScenarioTask(unit);
    if (transfer == null) {
      return null;
    }
    final recall = unit.items
        .where((item) => item.role == 'recall')
        .firstOrNull;
    final response = unit.id == 'L01.U01'
        ? CourseStudyItem.fromJson(
            jsonDecode(
              await assets.loadString('assets/data/course_intro_roleplay.json'),
            ) as Map<String, dynamic>,
          )
        : transfer;
    final cues = await assets.loadStructuredData(
      'assets/data/course_scenario_cues.json',
      (raw) async => jsonDecode(raw) as Map<String, dynamic>,
    );
    final cue = cues[unit.id] as Map<String, dynamic>?;
    return (
      unit: unit,
      items: [if (recall != null) recall, response],
      writtenCue: cue?['written'] as String?,
      spokenCues: (cue?['audio'] as List?)
          ?.cast<Map<String, dynamic>>()
          .map(CourseStudyAudio.fromJson)
          .toList(growable: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return CourseActivityDetail(
      lease: _lease,
      browseRoute: '/scenarios',
      child: FutureBuilder<_Scene?>(
        future: _scene,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done &&
              !snapshot.hasError &&
              (snapshot.data == null || !_lease.isCurrent)) {
            return const CourseActivityUnavailable(route: '/scenarios');
          }
          final scene = snapshot.data;
          return SoriStudyFrame(
            title: scene?.unit.title.pick(lang) ?? t.scenariosListTitle,
            eyebrow: scene?.unit.id,
            homeEscape: SoriHomeEscape(confirmWhen: _index > 0 && !_finished),
            cMaterial: true,
            cPaperBody: true,
            child: snapshot.hasError
                ? AppError(
                    message: t.contentLearningError,
                    onRetry: () => setState(() => _scene = _load()),
                  )
                : scene == null
                ? const AppLoading()
                : ListView(
                    key: ValueKey(scene.items[_index].id),
                    children: [
                      Text('${_index + 1} / ${scene.items.length}'),
                      if (_index == scene.items.length - 1 &&
                          scene.writtenCue != null)
                        SelectableText(
                          scene.writtenCue!,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      const SizedBox(height: Spacing.md),
                      CourseStudyExercise(
                        item: scene.items[_index],
                        partnerCues: _index == scene.items.length - 1
                            ? scene.spokenCues
                            : null,
                        reviewLesson: scene.unit.lesson.pick(lang),
                        recordSpokenResponse: true,
                        speak: widget.speak,
                        createRecorder: widget.createRecorder,
                        onRecord: (outcome) async {
                          if (!_lease.isCurrent) {
                            return false;
                          }
                          if (_index == scene.items.length - 1 &&
                              outcome == CourseStudyOutcome.selfChecked) {
                            setState(() => _finished = true);
                          }
                          return true;
                        },
                        onNext: () {
                          if (_index + 1 == scene.items.length) {
                            Navigator.maybePop(context);
                          } else {
                            setState(() => _index++);
                          }
                        },
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
