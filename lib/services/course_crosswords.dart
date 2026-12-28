import 'dart:math' as math;

import '../models/content_id.dart';
import '../models/silben_puzzle.dart';
import '../models/vocab.dart';
import 'course_activity_scope.dart';

/// A three-word crossword has one spine crossed by two parallel words.
/// The published Silben generator uses 2–3-syllable words, requires at
/// least three words and forbids touching outside an actual crossing.
SilbenPuzzle? courseCrossword(String unitId, List<Vocab> deck) =>
    _placeWords('$unitId.silben', deck);

SilbenPuzzle? _placeWords(String id, List<Vocab> deck) {
  final syllables = RegExp(r'^[가-힣]{2,3}$');
  if (deck.length != 3 ||
      deck.map((word) => word.korean).toSet().length != 3 ||
      deck.any((word) => !syllables.hasMatch(word.korean))) {
    return null;
  }
  for (final across in deck) {
    final down = deck.where((word) => word != across).toList();
    for (final left in _crossings(across.korean, down.first.korean)) {
      for (final right in _crossings(across.korean, down.last.korean)) {
        final distance = (left.col - right.col).abs();
        final firstBelow = down.first.korean.length - left.above - 1;
        final lastBelow = down.last.korean.length - right.above - 1;
        if (distance == 0 ||
            (distance == 1 &&
                ((left.above > 0 && right.above > 0) ||
                    (firstBelow > 0 && lastBelow > 0)))) {
          continue;
        }
        final row = math.max(left.above, right.above);
        SilbenWord place(Vocab word, String dir, int startRow, int col) =>
            SilbenWord(
              dir: dir,
              row: startRow,
              col: col,
              answer: word.korean,
              voice: word.voice,
              german: word.german,
              english: word.english,
              exampleKo: '',
              exampleDe: '',
            );
        final words = [
          place(across, 'h', row, 0),
          place(down.first, 'v', row - left.above, left.col),
          place(down.last, 'v', row - right.above, right.col),
        ];
        final cells = <(int, int), String>{
          for (final word in words)
            for (final (index, cell) in word.cells.indexed)
              cell: word.answer[index],
        };
        return SilbenPuzzle(
          id: id,
          rows: row + 1 + math.max(firstBelow, lastBelow),
          cols: across.korean.length,
          words: words,
          pool: cells.values.toList()..shuffle(math.Random(id.hashCode)),
        );
      }
    }
  }
  return null;
}

Iterable<({int col, int above})> _crossings(String across, String down) sync* {
  for (var col = 0; col < across.length; col++) {
    for (var i = 0; i < down.length; i++) {
      if (down[i] == across[col]) {
        yield (col: col, above: i);
      }
    }
  }
}

const _prefix = SilbenPuzzle.courseIdPrefix;

bool isCourseCrossword(String id) => id.startsWith(_prefix);

String _wordKey(Vocab word) => stableContentId('w', [word.id]);

/// Each board contains only taught words, with preference for recent material.
/// The three source IDs make the same board replayable from Hanok history even
/// when the learner has since progressed to a different unit.
List<SilbenPuzzle> courseArcadeCrosswords(Iterable<Vocab> candidates) {
  final seen = <String>{};
  final words = candidates
      .where((word) => RegExp(r'^[가-힣]{2,3}$').hasMatch(word.korean))
      .where((word) => seen.add(word.korean))
      .toList();
  final bySyllable = <String, List<Vocab>>{};
  for (final word in words) {
    for (final syllable in word.korean.split('').toSet()) {
      (bySyllable[syllable] ??= []).add(word);
    }
  }
  final puzzles = <SilbenPuzzle>[];
  final tried = <String>{};
  final keys = {for (final word in words) word: _wordKey(word)};
  for (final spine in words) {
    final crossing = {
      for (final syllable in spine.korean.split('')) ...bySyllable[syllable]!,
    }..remove(spine);
    final sides = crossing.toList();
    for (var i = 0; i < sides.length; i++) {
      for (var j = i + 1; j < sides.length; j++) {
        final deck = [spine, sides[i], sides[j]];
        final parts = deck.map((word) => keys[word]!).toList()..sort();
        final id = '$_prefix${parts.join('.')}';
        if (!tried.add(id)) {
          continue;
        }
        deck.sort((a, b) => keys[a]!.compareTo(keys[b]!));
        final puzzle = _placeWords(id, deck);
        if (puzzle != null) {
          puzzles.add(puzzle);
          if (puzzles.length == 8) {
            return puzzles;
          }
        }
      }
    }
  }
  return puzzles;
}

Map<String, SilbenPuzzle> restoreCourseCrosswords(
  Iterable<String> ids,
  Map<String, List<Vocab>> wordsByUnit,
) {
  final byKey = {
    for (final words in wordsByUnit.values)
      for (final word in words) _wordKey(word): word,
  };
  final puzzles = <String, SilbenPuzzle>{};
  for (final id in ids.where(isCourseCrossword)) {
    final parts = id.substring(_prefix.length).split('.');
    final deck = parts.map((key) => byKey[key]).whereType<Vocab>().toList();
    if (parts.length == 3 && deck.length == 3) {
      final puzzle = _placeWords(id, deck);
      if (puzzle != null) {
        puzzles[id] = puzzle;
      }
    }
  }
  return puzzles;
}

Future<Map<String, SilbenPuzzle>> loadCourseCrosswordHistory(
  Iterable<String> ids,
) async {
  final courseIds = ids.where(isCourseCrossword).toSet();
  if (courseIds.isEmpty) {
    return const {};
  }
  return restoreCourseCrosswords(
    courseIds,
    await CourseActivityScope.loadWords(),
  );
}
