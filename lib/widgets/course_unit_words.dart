import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../models/vocab.dart';
import '../motion/transitions.dart';
import '../screens/chosung_quiz_screen.dart';
import '../screens/speed_match_screen.dart';
import '../services/course_activity_scope.dart';
import 'course_study_exercise.dart';
import 'course_word_puzzles.dart';
import 'sori/button.dart';
import 'sori/tokens.dart';
import 'sori/wordbook_add.dart';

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
    final bundle = DefaultAssetBundle.of(context);
    final t = AppL10n.of(context);
    return FutureBuilder<Map<String, List<Vocab>>>(
      future: CourseActivityScope.loadWords(bundle),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(t.emptyVocab);
        }
        final words = snapshot.data?[unitId];
        if (words == null || words.isEmpty) {
          return const SizedBox.shrink();
        }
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
                leading: CourseStudyAudioButtons(
                  clipLabel: word.korean,
                  lines: [CourseStudyAudio(word.korean, voice: word.voice)],
                  speak: speak,
                ),
                trailing: AddToWordbookButton(
                  compact: true,
                  coachEnabled: false,
                  korean: word.korean,
                  translationDe: word.german,
                  translationEn: word.english,
                  source: 'course_word',
                  sourceUnitId: unitId,
                  audioVoice: word.voice,
                ),
              ),
            if (showGames) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: Text(t.courseUnitWordGameScope),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: Spacing.sm,
                children: [
                  if (words.length >= 2)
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
          ],
        );
      },
    );
  }
}

/// The canonical syllabus distinguishes target words from optional extensions.
class CourseAllocatedVocabulary extends StatelessWidget {
  const CourseAllocatedVocabulary({super.key, required this.unit});
  final CourseStudyUnit unit;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Column(
      children: [
        for (final (label, words) in [
          (t.courseCoreWords, unit.coreWords),
          (t.courseAdditionalWords, unit.extensionWords),
        ])
          if (words.isNotEmpty)
            ExpansionTile(
              title: Text(label),
              children: [
                Padding(
                  padding: const EdgeInsets.all(Spacing.md),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SelectableText(words.join(' · ')),
                  ),
                ),
              ],
            ),
      ],
    );
  }
}
