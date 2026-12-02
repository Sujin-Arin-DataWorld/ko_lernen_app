import 'dart:convert';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../models/vocab.dart';
import '../screens/chosung_quiz_screen.dart';
import '../screens/speed_match_screen.dart';
import 'course_study_exercise.dart';
import 'course_word_puzzles.dart';

/// The lesson and both games share these exact contextual meanings.
class CourseUnitWords extends StatelessWidget {
  const CourseUnitWords({
    super.key,
    required this.unitId,
    required this.showGames,
    this.speak = speakCourseStudyLine,
  });

  final String unitId;
  final bool showGames;
  final CourseStudySpeak speak;

  @override
  Widget build(BuildContext context) {
    if (unitId.startsWith('L00.')) {
      return const SizedBox.shrink();
    }
    final bundle = DefaultAssetBundle.of(context);
    final t = AppL10n.of(context);
    return FutureBuilder<Map<String, dynamic>>(
      future: bundle.loadStructuredData<Map<String, dynamic>>(
        'assets/data/course_practice_words.json',
        (raw) async => jsonDecode(raw) as Map<String, dynamic>,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(t.emptyVocab);
        }
        final rows = snapshot.data?[unitId] as List?;
        if (rows == null) {
          return const SizedBox.shrink();
        }
        final grade = int.parse(unitId.substring(1, 3));
        final level = const [
          'A1',
          'A2',
          'B1',
          'B2',
          'C1',
          'C2',
        ][(grade - 1) ~/ 2];
        final words = [
          for (final row in rows.cast<Map<String, dynamic>>())
            Vocab(
              id: '$unitId.${row['ko']}',
              korean: row['ko'] as String,
              german: row['de'] as String,
              english: row['en'] as String,
              level: level,
              romanization: '',
              posDe: '',
              exampleKorean: '',
              exampleGerman: '',
              topic: unitId,
            ),
        ];
        final lang = Localizations.localeOf(context).languageCode;
        return ExpansionTile(
          key: PageStorageKey('course-words-$unitId'),
          initiallyExpanded: true,
          title: Text(t.catalogWords),
          children: [
            for (final word in words)
              ListTile(
                dense: true,
                title: Text(word.korean),
                subtitle: Text(word.translationFor(lang)),
                trailing: CourseStudyAudioButtons(
                  clipLabel: word.korean,
                  lines: [CourseStudyAudio(word.korean)],
                  speak: speak,
                ),
              ),
            if (showGames)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  OutlinedButton(
                    key: const ValueKey('course-word-pairs'),
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => SpeedMatchScreen(
                          items: words,
                          courseWordPractice: true,
                        ),
                      ),
                    ),
                    child: Text(t.speedMatchTitle),
                  ),
                  OutlinedButton(
                    key: const ValueKey('course-first-sounds'),
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => ChosungQuizScreen(
                          deck: words,
                          courseWordPractice: true,
                        ),
                      ),
                    ),
                    child: Text(t.gameChosungTitle),
                  ),
                  ...courseWordPuzzleButtons(context, unitId, words),
                ],
              ),
          ],
        );
      },
    );
  }
}
