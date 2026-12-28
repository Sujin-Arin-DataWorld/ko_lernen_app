import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../models/pronunciation_phrase.dart';
import '../models/vocab.dart';
import '../services/course_activity_scope.dart';
import 'course_activity_unit_shelf.dart';
import 'pronunciation_studio_screen.dart';

class CoursePronunciationScreen extends StatelessWidget {
  const CoursePronunciationScreen({super.key, required this.scope});
  final CourseActivityScope scope;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return CourseActivityUnitShelf(
      title: AppL10n.of(context).pronunciationTitle,
      scope: scope,
      browseRoute: '/pronunciation',
      openUnit: (unit) => PronunciationStudioScreen(
        courseUnit: (
          title: unit.title.pick(lang),
          lines: coursePronunciationLines(
            unit,
            scope.wordsByUnit[unit.id] ?? const [],
          ),
        ),
      ),
    );
  }
}

List<PronunciationLine> coursePronunciationLines(
  CourseStudyUnit unit,
  List<Vocab> words,
) {
  final lines = <String, PronunciationLine>{};
  final examples = {
    for (final sentence in unit.sentenceGame) sentence.targetKo: sentence,
  };
  final glossary = {for (final word in words) word.korean: word};

  void add(String id, CourseStudyAudio audio) {
    final ko = audio.textKo;
    final word = glossary[ko];
    final sentence = examples[ko];
    lines.putIfAbsent(
      ko,
      () => PronunciationLine(
        id: id,
        ko: ko,
        voice: audio.voice,
        de: sentence?.promptDe ?? word?.german ?? '',
        en: sentence?.promptEn ?? word?.english ?? '',
      ),
    );
  }

  for (final (index, audio) in unit.lessonAudio.indexed) {
    add('${unit.id}.lesson.$index', audio);
  }
  for (final (index, reading) in unit.reading.indexed) {
    for (final (part, audio) in reading.audio.indexed) {
      add('${unit.id}.reading.$index.$part', audio);
    }
  }
  for (final sentence in unit.sentenceGame) {
    add(sentence.id, CourseStudyAudio(sentence.targetKo));
  }
  for (final word in words) {
    add(word.id, CourseStudyAudio(word.korean, voice: word.voice));
  }
  return lines.values.toList(growable: false);
}
