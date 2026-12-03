import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/book_page.dart';
import '../models/vocab.dart';
import '../motion/transitions.dart';
import '../screens/kkeunmari_screen.dart';
import '../screens/silben_kreuz_screen.dart';
import '../services/course_crosswords.dart';
import '../services/kkeunmari_engine.dart';
import '../services/vocab_deck_source.dart';
import 'sori/button.dart';

export '../services/course_crosswords.dart' show courseCrossword;

VocabDeckSource courseWordChainSource(String unitId, List<Vocab> words) =>
    VocabDeckSource(
      packId: unitId,
      voices: {for (final word in words.reversed) word.korean: word.voice},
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
