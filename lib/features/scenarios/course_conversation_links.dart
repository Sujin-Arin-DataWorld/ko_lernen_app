import '../../models/course_study_catalog.dart';
import '../../models/scenario.dart';

/// Workbook transfer practice. These links identify whole authored conversations
/// whose communicative task is practised in the unit. They do not grant credit
/// on either course, and a shared CEFR level alone is never a match.
const courseScenarioIds = <String, List<String>>{
  // Gives a name and a country. The unit roleplay adds the occupation reply.
  'L01.U01': ['introduce_yourself'],
  // Asks for one drink using 잔 and 주세요.
  'L01.U07': ['a1_w10_eat'],
  // The learner asks the other speaker to repeat what they said.
  'L01.U10': ['clarify_repeat', 'a1_w10_repeat'],
  // The learner specifies how spicy their order should be.
  'L03.U04': ['bunshik_tteokbokki'],
  // The caller negotiates a table for a particular time and party size.
  'L03.U07': ['a2_w10_booking', 'a1_w10_phone'],
  // A text reply to a friend proposes a different meeting place.
  'L05.U03': ['a2_message_change_of_plan_2026'],
  // Revisits an agreed scope and schedule after a request changes.
  'L08.U04': ['freelance_scope_change'],
  // Proposes a concrete team policy for responding to after-hours messages.
  'L09.U06': ['after_hours_messages'],
  // Proposes a time-limited comparison before expanding the pilot.
  'L12.U06': ['recycling_policy_pilot'],
};

/// Stable lesson IDs retain each original phrase, follow-up, and question.
const courseSmalltalkLessonIds = <String, List<String>>{
  'L02.U02': ['smalltalk.a1.hobby.drawing', 'smalltalk.a1.weekend.plans'],
  'L02.U03': ['smalltalk.a1.family.checkin'],
  'L02.U05': ['smalltalk.a1.weather.outside'],
  'L03.U06': ['smalltalk.a2.mood.condition'],
  'L04.U01': ['smalltalk.a2.travel.pastfuture'],
  'L05.U02': ['smalltalk.b1.hobby.afterwork'],
  'L06.U05': ['smalltalk.b1.hospital.symptoms'],
  'L08.U02': ['smalltalk.b1.job_hunting.requirements'],
  'L08.U04': ['smalltalk.b1.work_study.coordination'],
  'L09.U04': ['smalltalk.b2.shopping.terms'],
  'L09.U05': ['smalltalk.c1.health.evidence'],
  'L10.U03': ['smalltalk.b2.transport.housingtradeoff'],
  'L10.U07': ['smalltalk.b2.mood.reading'],
  'L10.U08': ['smalltalk.b2.screen.language'],
  'L12.U02': ['smalltalk.c2.work_study.forms_of_address'],
  'L12.U07': ['smalltalk.c1.work_study.evidence'],
};

/// The workbook's transfer task specifies the role, situation, exact response
/// and model. Written genres keep their original response modality.
CourseStudyItem? courseScenarioTask(CourseStudyUnit unit) =>
    unit.id.startsWith('L00.')
    ? null
    : unit.items
          .where(
            (item) =>
                item.role == 'transfer' &&
                item.kind == 'selfCheck' &&
                (item.skill == 'speaking' || item.skill == 'writing'),
          )
          .firstOrNull;

/// The caller checks assessment stock on the full corpus before applying this
/// lookup. A small unit-specific set cannot establish a game's availability.
Map<String, List<Scenario>> courseScenariosByUnit(
  Iterable<CourseStudyUnit> units,
  Iterable<Scenario> assessable,
) {
  final byId = {for (final scene in assessable) scene.id: scene};
  return {
    for (final unit in units)
      if (courseScenarioIds.containsKey(unit.id))
        unit.id: [
          for (final id in courseScenarioIds[unit.id]!)
            if (byId[id] case final scene?) scene,
        ],
  };
}
