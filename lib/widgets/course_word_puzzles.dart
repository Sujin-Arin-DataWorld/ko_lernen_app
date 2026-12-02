import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/book_page.dart';
import '../models/silben_puzzle.dart';
import '../models/vocab.dart';
import '../motion/transitions.dart';
import '../screens/kkeunmari_screen.dart';
import '../screens/silben_kreuz_screen.dart';
import '../services/kkeunmari_engine.dart';
import '../services/vocab_deck_source.dart';
import 'sori/button.dart';

/// A three-word crossword has one spine crossed by two parallel words.
/// The published Silben generator uses 2–3-syllable words, requires at
/// least three words and forbids touching outside an actual crossing.
SilbenPuzzle? courseCrossword(String unitId, List<Vocab> deck) {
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
          id: '$unitId.silben',
          rows: row + 1 + math.max(firstBelow, lastBelow),
          cols: across.korean.length,
          words: words,
          pool: cells.values.toList()..shuffle(math.Random(unitId.hashCode)),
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

VocabDeckSource courseWordChainSource(String unitId, List<Vocab> words) =>
    VocabDeckSource(
      packId: unitId,
      words: [
        for (final word in words)
          ExtractedWord.manual(
            korean: word.korean,
            translationDe: word.german,
            translationEn: word.english,
          ),
      ],
    );

List<Widget> courseWordPuzzleButtons(
  BuildContext context,
  String unitId,
  List<Vocab> words,
) {
  final t = AppL10n.of(context);
  final puzzle = courseCrossword(unitId, words);
  final hasMatchingEnds = words.any(
    (first) =>
        first.korean.length >= 2 &&
        words.any(
          (next) =>
              next.korean.length >= 2 &&
              next.korean != first.korean &&
              next.korean.startsWith(first.korean[first.korean.length - 1]),
        ),
  );
  return [
    if (puzzle != null)
      SoriButton.outlined(
        key: const ValueKey('course-silben'),
        onTap: () => Navigator.of(context).push<void>(
          SoriTransitions.page<void>(
            (_) => SilbenKreuzScreen(
              courseWordPractice: true,
              puzzleLoader: () async => {
                words.first.level: [puzzle],
              },
            ),
          ),
        ),
        label: t.screenWordleTitle,
      ),
    if (hasMatchingEnds)
      FutureBuilder<List<KkeunmariWord>>(
        future: KkeunmariEngine.load(),
        builder: (context, snapshot) {
          final source = courseWordChainSource(unitId, words);
          final pool = source.wordChainPool(snapshot.data ?? const []);
          if (!KkeunmariEngine.hasChain(pool)) {
            return const SizedBox.shrink();
          }
          return SoriButton.outlined(
            key: const ValueKey('course-kkeunmari'),
            onTap: () => Navigator.of(context).push<void>(
              SoriTransitions.page<void>(
                (_) => KkeunmariScreen(
                  source: source,
                  courseWordPractice: true,
                  poolLoader: () async => pool,
                ),
              ),
            ),
            label: t.kkeunmariTitle,
          );
        },
      ),
  ];
}
