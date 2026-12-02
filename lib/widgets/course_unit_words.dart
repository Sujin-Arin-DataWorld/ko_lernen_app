import 'dart:convert';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../models/learner_level.dart';
import '../models/vocab.dart';
import '../motion/transitions.dart';
import '../screens/chosung_quiz_screen.dart';
import '../screens/speed_match_screen.dart';
import 'course_study_exercise.dart';
import 'course_word_puzzles.dart';
import 'sori/button.dart';
import 'sori/tokens.dart';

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
        final level = LearnerLevel.values[(grade - 1) ~/ 2].display;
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
                spacing: Spacing.sm,
                children: [
                  SoriButton.outlined(
                    key: const ValueKey('course-word-pairs'),
                    onTap: () => Navigator.of(context).push<void>(
                      SoriTransitions.page<void>(
                        (_) => SpeedMatchScreen(
                          items: words,
                          courseWordPractice: true,
                        ),
                      ),
                    ),
                    label: t.speedMatchTitle,
                  ),
                  SoriButton.outlined(
                    key: const ValueKey('course-first-sounds'),
                    onTap: () => Navigator.of(context).push<void>(
                      SoriTransitions.page<void>(
                        (_) => ChosungQuizScreen(
                          deck: words,
                          courseWordPractice: true,
                        ),
                      ),
                    ),
                    label: t.gameChosungTitle,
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
