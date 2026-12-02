import '../models/course_mastery.dart';
import '../models/course_study_catalog.dart';
import 'hangul_start_progress.dart';

/// Editorial links to related practice. A link never completes a new lesson,
/// replaces the learner's old record, or verifies a new assessment.
const legacyCourseStudyUnits = <String, String>{
  'a1_01_greetings_hangul': 'L01.U10',
  'a1_02_self_intro_identity': 'L01.U01',
  'a1_03_topic_subject_particles': 'L01.U02',
  'a1_04_order_request_object': 'L01.U07',
  'a1_05_numbers_time': 'L01.U09',
  'a1_06_transport_directions': 'L03.U03',
  'a1_07_contact_address': 'L02.U04',
  'a1_08_clarify_repair': 'L01.U10',
  'a1_09_home_daily_life': 'L01.U05',
  'a1_10_health_safety': 'L04.U06',
  'a1_11_titles_relationships': 'L01.U08',
  'a1_12_daily_negation': 'L03.U04',
  'a1_13_register_switching': 'L05.U03',
  'a1_14_payment_delivery': 'L01.U06',
  'a1_15_first_class_work': 'L01.U01',
  'a1_16_survival_capstone': 'L02.U02',
  'a2_01_haeyo_transition': 'L01.U08',
  'a2_02_plans_proposals': 'L02.U04',
  'a2_03_chat_relationships': 'L03.U02',
  'a2_04_feelings_health': 'L03.U06',
  'a2_05_delivery_services': 'L05.U06',
  'a2_06_study_work': 'L08.U04',
  'a2_07_travel_repair': 'L04.U06',
  'a2_08_home_money': 'L04.U04',
  'b1_01_experience_reasons': 'L05.U05',
  'b1_02_indirect_speech': 'L08.U04',
  'b1_03_work_softening': 'L08.U04',
  'b1_04_relationships': 'L07.U03',
  'b1_05_complaint_resolution': 'L05.U06',
  'b1_06_life_capstone': 'L04.U04',
  'b2_01_formal_opening': 'L09.U02',
  'b2_02_professional_opinion': 'L09.U04',
  'b2_03_precise_requests': 'L09.U04',
  'b2_04_complaint_resolution': 'L09.U04',
  'b2_05_interview': 'L08.U02',
  'b2_06_advanced_capstone': 'L09.U04',
  'c1_01_evidence_public_reasoning': 'L12.U07',
  'c1_02_inclusive_sustainable_systems': 'L11.U06',
  'c1_03_media_evidence_literacy': 'L12.U07',
  'c1_04_play_time_policy': 'L12.U04',
  'c1_05_fan_labor_sustainability': 'L09.U07',
  'c1_06_intimacy_safety_design': 'L12.U02',
  'c2_01_interpretation_institutions': 'L12.U04',
  'c2_02_technology_public_ethics': 'L11.U09',
  'c2_03_automation_redress': 'L11.U09',
  'c2_04_sanction_accountability': 'L12.U04',
  'c2_05_relationship_narratives': 'L11.U07',
  'c2_06_fandom_discourse_power': 'L12.U07',
};

// Each old lesson can introduce material now spread over several units.
const _foundationLinks = <String, List<String>>{
  'F01': ['L00.U01'],
  'F02': ['L00.U01'],
  'F03': ['L00.U01'],
  'F04': ['L00.U04'],
  'F05': ['L00.U02', 'L00.U03'],
  'F06': ['L00.U02', 'L00.U03'],
  'F07': ['L00.U02'],
  'F08': ['L00.U03', 'L00.U06'],
  'F09': ['L00.U03', 'L00.U06'],
  'F10': ['L00.U04', 'L00.U05'],
  'F11': ['L00.U04', 'L00.U05'],
  'F12': ['L00.U07'],
  'F13': ['L00.U07'],
  'F14': ['L00.U08'],
};

class CourseStudyLegacy {
  const CourseStudyLegacy(this.foundation, this.course);

  final HangulStartProgress foundation;
  final CourseMasterySnapshot? course;

  // The ten-item Hangul test and completing all fourteen F lessons both
  // previously opened A1.1. Neither tested the new L00 graduation rubric.
  bool get canStartAtL01 =>
      foundation.passed ||
      _foundationLinks.keys.every(foundation.completed.contains);

  Map<String, Set<String>> relatedPractice(CourseStudyCatalog catalog) {
    final result = <String, Set<String>>{};
    void add(String unitId, String sourceId) {
      (result[unitId] ??= <String>{}).add(sourceId);
    }

    final cursor = foundation.cursor;
    final visited = {
      ...foundation.completed,
      if (cursor != null && (cursor.stage > 0 || cursor.item > 0))
        cursor.lessonId,
    };
    for (final id in visited) {
      for (final unit in _foundationLinks[id] ?? const <String>[]) {
        add(unit, id);
      }
    }
    final snapshot = course;
    if (snapshot != null) {
      final attemptedTasks = snapshot.phaseTaskEvidence
          .map((e) => e.taskId)
          .toSet();
      for (final level in catalog.levels) {
        for (final unit in level.units) {
          for (final task in unit.legacyTaskIds.where(
            attemptedTasks.contains,
          )) {
            add(unit.id, task);
          }
        }
      }
      final attemptedUnits = {
        ...snapshot.completedUnitIds,
        ...snapshot.evidence.map((e) => e.courseUnitId).nonNulls,
        ...snapshot.scenarioCheckpoints.map((e) => e.courseUnitId).nonNulls,
        ...snapshot.productiveEvidence.map((e) => e.courseUnitId),
        ...snapshot.productiveProjectStepEvidence.map((e) => e.courseUnitId),
        ...snapshot.archivedProductiveEvidence.map((e) => e.courseUnitId),
        ...snapshot.archivedProductiveProjectStepEvidence.map(
          (e) => e.courseUnitId,
        ),
      };
      for (final old in attemptedUnits) {
        if (legacyCourseStudyUnits[old] case final unit?) {
          add(unit, old);
        }
      }
    }
    return result;
  }
}
