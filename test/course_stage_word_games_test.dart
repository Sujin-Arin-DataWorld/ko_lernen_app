import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/models/vocab.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:ko_lernen_app/services/course_crosswords.dart';
import 'package:ko_lernen_app/services/kkeunmari_engine.dart';
import 'package:ko_lernen_app/widgets/course_word_puzzles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'all general course stages support cumulative crossword and word chain',
    () async {
      final catalog = await CourseStudyCatalog.load();
      final wordsByUnit = await CourseActivityScope.loadWords();
      final dictionary = await KkeunmariEngine.load();
      expect(KkeunmariEngine.lastError, isNull);
      final completedWords = <Vocab>[];
      var testedStages = 0;
      for (final stage in catalog.levels) {
        final stageWords = [
          for (final unit in stage.units.reversed) ...wordsByUnit[unit.id]!,
        ];
        completedWords.insertAll(0, stageWords);
        if (stage.id == 'L00') continue;
        testedStages++;
        final latest = stageWords.map((word) => word.korean).toSet();
        final taught = completedWords.map((word) => word.korean).toSet();
        final puzzles = courseArcadeCrosswords(completedWords);
        expect(puzzles, isNotEmpty, reason: stage.id);
        final puzzleAnswers = puzzles
            .map((board) => board.words.map((clue) => clue.answer).toSet())
            .toList();
        expect(
          puzzleAnswers.every(taught.containsAll),
          isTrue,
          reason: stage.id,
        );
        final linkedBoards = puzzleAnswers
            .where((answers) => answers.any(latest.contains))
            .length;
        expect(linkedBoards, greaterThan(0), reason: stage.id);

        final pool = courseWordChainSource(
          stage.id,
          completedWords,
        ).wordChainPool(dictionary);
        expect(pool.map((word) => word.word).every(taught.contains), isTrue);
        expect(KkeunmariEngine.hasChain(pool), isTrue, reason: stage.id);
        var linkedPairs = 0;
        var stageOpeners = 0;
        for (final opener in pool.where((word) => !word.learnerInitiated)) {
          final replyCount = pool.where((reply) {
            return reply.word != opener.word &&
                reply.first == opener.last &&
                (latest.contains(opener.word) || latest.contains(reply.word));
          }).length;
          linkedPairs += replyCount;
          if (replyCount > 0 && latest.contains(opener.word)) stageOpeners++;
        }
        expect(linkedPairs, greaterThan(0), reason: stage.id);
        final opening = KkeunmariEngine.pickStart(
          source: pool,
          preferredWords: latest,
        );
        final replies = pool.where(
          (reply) => reply.word != opening.word && reply.first == opening.last,
        );
        expect(replies, isNotEmpty, reason: stage.id);
        expect(
          latest.contains(opening.word) ||
              (stageOpeners == 0 &&
                  replies.any((word) => latest.contains(word.word))),
          isTrue,
          reason: stage.id,
        );
        // This intentionally doubles as a reproducible stage coverage report.
        // ignore: avoid_print
        print(
          '${stage.id}\t${latest.length}\t${taught.length}\t'
          '$linkedBoards/${puzzles.length}\t${pool.length}\t'
          '$stageOpeners\t$linkedPairs',
        );
      }
      expect(testedStages, 12);
    },
  );
}
