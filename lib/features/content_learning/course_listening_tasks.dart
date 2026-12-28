import '../../models/course_study_catalog.dart';

/// Authored listening tasks with audible stimuli from the selected unit.
List<CourseStudyItem> courseListeningTasks(CourseStudyUnit unit) => [
  for (final item in [...unit.items, ...unit.objectivePractice])
    if ((item.skill == 'listening' && item.audio.isNotEmpty) ||
        item.partnerAudio.isNotEmpty)
      item,
];
