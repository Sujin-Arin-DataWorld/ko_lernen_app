import 'package:flutter/material.dart';

import '../data/hangul_strokes.dart';
import '../data/sori_activity_catalog.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../models/vocab.dart';
import '../models/word_relation.dart';
import '../motion/transitions.dart';
import '../screens/course_activity_unit_shelf.dart';
import '../screens/course_study_screen.dart';
import '../screens/review_session_screen.dart';
import '../screens/word_web_screen.dart';
import '../services/course_activity_scope.dart';
import '../services/word_relation_service.dart';
import 'course_cloze_game_button.dart';
import 'course_reading_cards.dart';
import 'course_study_exercise.dart';
import 'course_unit_words.dart';
import 'sori/button.dart';
import 'sori/localized_copy.dart';
import 'sori/study_frame.dart';
import 'sori/tokens.dart';

class CourseReferenceActivity extends StatelessWidget {
  const CourseReferenceActivity({
    super.key,
    required this.route,
    required this.scope,
  });
  final String route;
  final CourseActivityScope scope;

  bool _available(CourseStudyUnit unit) => switch (route) {
    '/grammar' => unit.usageNote != null && unit.clozeGame.isNotEmpty,
    '/hangul' => unit.reading.isNotEmpty,
    '/calligraphy' => unit.newLetters.any(hangulStrokes.containsKey),
    '/word_web' => unit.wordExamples.isNotEmpty,
    _ => scope.wordsByUnit[unit.id]?.isNotEmpty ?? false,
  };

  @override
  Widget build(BuildContext context) {
    if (route == '/hangul' &&
        !scope.progress.storyCompleted &&
        scope.progress.currentUnitId == 'L00.U01') {
      return const CourseStudyScreen();
    }
    if (route == '/word_web') {
      return FutureBuilder<List<WordRelationCluster>>(
        future: WordRelationService.loadFromBundle(
          DefaultAssetBundle.of(context),
        ),
        builder: (context, snapshot) =>
            snapshot.connectionState == ConnectionState.done
            ? _shelf(context, snapshot.data ?? const [])
            : const Center(child: CircularProgressIndicator()),
      );
    }
    return _shelf(context, const []);
  }

  Widget _shelf(BuildContext context, List<WordRelationCluster> canonical) {
    final title = localCopy(context, activityForRoute(route)!.title);
    final lang = Localizations.localeOf(context).languageCode;
    return CourseActivityUnitShelf(
      scope: scope,
      title: title,
      browseRoute: route,
      includeUnit: _available,
      openUnit: (unit) {
        final name = unit.title.pick(lang);
        if (route == '/review/hub') {
          return ReviewSessionScreen(
            deck: scope.wordsByUnit[unit.id]!,
            title: name,
            feedbackContentId: unit.id,
            feedbackContentLabel: name,
          );
        }
        final words = scope.wordsByUnit[unit.id]!;
        final clusters = route == '/word_web'
            ? courseWordExpressions(unit, words, canonical: canonical)
            : const <WordRelationCluster>[];
        return SoriStudyFrame(
          title: name,
          cMaterial: true,
          cPaperBody: true,
          child: ListView(
            children: switch (route) {
              '/hangul' => [
                Text(unit.newLetters.join(' · ')),
                CourseReadingCards(
                  readings: unit.reading,
                  speak: speakCourseStudyLine,
                ),
              ],
              '/calligraphy' => [
                for (final letter in unit.newLetters.where(
                  hangulStrokes.containsKey,
                ))
                  ListTile(
                    title: Text(letter),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(
                      context,
                      '/calligraphy',
                      arguments: letter,
                    ),
                  ),
              ],
              '/grammar' => [
                SelectableText(unit.usageNote!.pick(lang)),
                const SizedBox(height: Spacing.md),
                for (final example in unit.sentenceGame)
                  ListTile(
                    title: Text(example.targetKo),
                    subtitle: Text(
                      lang == 'de' ? example.promptDe : example.promptEn,
                    ),
                  ),
                CourseClozeGameButton(items: unit.clozeGame),
              ],
              '/word_web' => [
                if (clusters.isNotEmpty)
                  SoriButton.outlined(
                    label: AppL10n.of(context).wordWebTitle,
                    onTap: () => Navigator.push(
                      context,
                      SoriTransitions.page<void>(
                        (_) => WordWebScreen(
                          clusterLoader: () async => clusters,
                          seenLoader: () => {
                            for (final cluster in clusters) cluster.sourceKo,
                          },
                        ),
                      ),
                    ),
                  ),
                for (final word in words)
                  ExpansionTile(
                    title: Text(word.korean),
                    subtitle: Text(word.translationFor(lang)),
                    children: [
                      ListTile(
                        title: SelectableText(
                          unit.wordExamples[word.korean]![lang]!,
                        ),
                      ),
                    ],
                  ),
              ],
              _ => [
                CourseUnitWords(unitId: unit.id, showGames: true),
                CourseAllocatedVocabulary(unit: unit),
              ],
            },
          ),
        );
      },
    );
  }
}

/// Only phrases containing an attested form of the word enter its expression deck.
List<WordRelationCluster> courseWordExpressions(
  CourseStudyUnit unit,
  List<Vocab> words, {
  List<WordRelationCluster> canonical = const [],
}) {
  final clusters = <WordRelationCluster>[];
  for (final word in words) {
    final forms = {
      word.korean,
      if (unit.wordExamples[word.korean]?['form'] case final String form) form,
    };
    final beginsWord = RegExp(
      '(?:^|[^가-힣])(?:${forms.map(RegExp.escape).join('|')})',
    );
    final evidence = unit.wordExamples[word.korean]!;
    final expressions = [
      if (evidence['phrase'] case final String phrase)
        WordExpression(
          ko: phrase,
          de: evidence['phraseDe']!,
          en: evidence['phraseEn']!,
        ),
      for (final example in unit.sentenceGame)
        if (beginsWord.hasMatch(example.targetKo))
          WordExpression(
            ko: example.targetKo,
            de: example.promptDe,
            en: example.promptEn,
          ),
    ];
    final match = canonical
        .where(
          (cluster) =>
              cluster.sourceKo == word.korean &&
              _sameCourseSense(word, cluster),
        )
        .singleOrNull;
    if (expressions.isNotEmpty || match != null) {
      clusters.add(
        WordRelationCluster(
          id: word.id,
          sourceKo: word.korean,
          sourceVocabId: word.id,
          sourceDe: word.german,
          sourceEn: word.english,
          level: word.level,
          synonyms: match?.synonyms ?? const [],
          antonyms: match?.antonyms ?? const [],
          related: match?.related ?? const [],
          relatedQuizExclusions: match?.relatedQuizExclusions ?? const [],
          expressions: expressions,
        ),
      );
    }
  }
  return clusters;
}

// The workbook has its own IDs. Korean spelling alone cannot identify a sense.
bool _sameCourseSense(Vocab word, WordRelationCluster cluster) {
  if (word.german.isNotEmpty &&
      word.english.isNotEmpty &&
      word.german.trim().toLowerCase() ==
          cluster.sourceDe.trim().toLowerCase() &&
      word.english.trim().toLowerCase() ==
          cluster.sourceEn.trim().toLowerCase()) {
    return true;
  }
  // These workbook glosses paraphrase the dictionary. Recheck the link if
  // either source changes its translation.
  return const {
    (
      'L01.U01.학생',
      'vocab_a1_0013',
      'Schüler/-in oder Student/-in',
      'student',
      'Student/in, Schüler/in',
      'student / pupil',
    ),
    (
      'L02.U01.친구',
      'vocab_a1_0015',
      'Freund oder Freundin',
      'friend',
      'Freund/Freundin',
      'friend',
    ),
    (
      'L04.U03.조용하다',
      'vocab_a1_0123',
      'ruhig sein',
      'to be quiet',
      'leise / ruhig',
      'quiet',
    ),
  }.contains((
    word.id,
    cluster.sourceVocabId,
    word.german,
    word.english,
    cluster.sourceDe,
    cluster.sourceEn,
  ));
}
