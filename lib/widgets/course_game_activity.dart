import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/learner_level.dart';
import '../models/silben_puzzle.dart';
import '../models/vocab.dart';
import '../screens/chosung_quiz_screen.dart';
import '../screens/cloze_game_screen.dart';
import '../screens/daily_challenge_screen.dart';
import '../screens/kkeunmari_screen.dart';
import '../screens/satz_arcade_screen.dart';
import '../screens/silben_kreuz_screen.dart';
import '../screens/speed_match_screen.dart';
import '../services/course_activity_scope.dart';
import '../services/course_crosswords.dart';
import '../services/kkeunmari_engine.dart';
import 'app_error.dart';
import 'app_loading.dart';
import 'course_activity_unavailable.dart';
import 'course_word_puzzles.dart' show courseWordChainSource;
import 'sori/study_frame.dart';

/// The native games keep their own rules, feedback, and arcade rewards.
/// This entry point supplies the material the learner has already encountered.
class CourseGameActivity extends StatelessWidget {
  const CourseGameActivity({
    super.key,
    required this.route,
    required this.scope,
  });

  final String route;
  final CourseActivityScope scope;

  @override
  Widget build(BuildContext context) {
    final unavailable = CourseActivityUnavailable(route: route);
    if (scope.units.isEmpty) {
      return unavailable;
    }
    final byId = {for (final unit in scope.units) unit.id: unit};
    final priority = <String>{
      if (scope.progress.currentUnitId case final String current) current,
      ...scope.progress.gameUnitIds,
      ...byId.keys,
    };
    final units = [
      for (final id in priority)
        if (byId[id] case final unit?) unit,
    ];
    switch (route) {
      case '/cloze':
      case '/daily':
        final items = units.expand((unit) => unit.clozeGame).take(10).toList();
        if (items.isEmpty) {
          return unavailable;
        }
        return route == '/daily'
            ? DailyChallengeScreen(items: items, courseArcade: true)
            : ClozeGameScreen(items: items, courseArcade: true);
      case '/satz_arcade':
        final items = units
            .expand((unit) => unit.sentenceGame)
            .take(8)
            .toList();
        return items.isEmpty
            ? unavailable
            : SatzArcadeScreen(items: items, courseArcade: true);
    }

    final seen = <String>{};
    final words = [
      for (final unit in units)
        for (final word in scope.wordsByUnit[unit.id] ?? const <Vocab>[])
          if (seen.add(word.korean)) word,
    ];
    switch (route) {
      case '/speed_match':
        // Two equal visible meanings would give a learner indistinguishable tiles.
        final meanings = <String>{};
        final lang = Localizations.localeOf(context).languageCode;
        final deck = words
            .where((word) {
              final meaning = word.translationFor(lang).trim();
              return meaning.isNotEmpty && meanings.add(meaning);
            })
            .take(20)
            .toList();
        return deck.length < 2 ? unavailable : SpeedMatchScreen(items: deck);
      case '/chosung':
        final deck = words
            .where((word) => ChosungQuizScreen.supports(word))
            .take(10)
            .toList();
        return deck.isEmpty
            ? unavailable
            : ChosungQuizScreen(deck: deck, courseArcade: true);
      case '/kkeunmari':
        final stageId = scope.units.first.id.split('.').first;
        final stageWords = {
          for (final unit in scope.units)
            if (unit.id.startsWith('$stageId.'))
              for (final word in scope.wordsByUnit[unit.id] ?? const <Vocab>[])
                word.korean,
        };
        return words.length < 2
            ? unavailable
            : _CourseWordChain(
                words: words,
                stageWords: stageWords,
                route: route,
              );
      case '/wordle':
        final puzzles = courseArcadeCrosswords(words);
        if (puzzles.isEmpty) {
          return unavailable;
        }
        // An identical board keeps the same history level across later visits.
        final ranks = {
          for (final word in words)
            word.korean: LearnerLevel.fromCode(word.level)?.rank ?? -1,
        };
        final levels = <String, List<SilbenPuzzle>>{};
        for (final puzzle in puzzles) {
          final rank = puzzle.words
              .map((word) => ranks[word.answer]!)
              .reduce((a, b) => a > b ? a : b);
          final level = rank < 0 ? 'PRE-A1' : LearnerLevel.values[rank].display;
          (levels[level] ??= []).add(puzzle);
        }
        return SilbenKreuzScreen(
          courseArcade: true,
          puzzleLoader: () async => levels,
        );
    }
    return unavailable;
  }
}

class _CourseWordChain extends StatefulWidget {
  const _CourseWordChain({
    required this.words,
    required this.stageWords,
    required this.route,
  });
  final List<Vocab> words;
  final Set<String> stageWords;
  final String route;

  @override
  State<_CourseWordChain> createState() => _CourseWordChainState();
}

class _CourseWordChainState extends State<_CourseWordChain> {
  late Future<List<KkeunmariWord>> _dictionary = KkeunmariEngine.load();

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return FutureBuilder<List<KkeunmariWord>>(
      future: _dictionary,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SoriStudyFrame(
            title: t.kkeunmariTitle,
            child: const AppLoading(),
          );
        }
        if (snapshot.hasError || KkeunmariEngine.lastError != null) {
          return SoriStudyFrame(
            title: t.kkeunmariTitle,
            child: AppError(
              message: t.loadErrorTryAgain,
              onRetry: () {
                KkeunmariEngine.reset();
                setState(() => _dictionary = KkeunmariEngine.load());
              },
            ),
          );
        }
        final source = courseWordChainSource(
          widget.words.first.topic,
          widget.words,
        );
        final pool = source.wordChainPool(snapshot.requireData);
        return KkeunmariEngine.hasChain(pool)
            ? KkeunmariScreen(
                source: source,
                poolLoader: () async => pool,
                courseArcade: true,
                preferredOpeningWords: widget.stageWords,
              )
            : CourseActivityUnavailable(route: widget.route);
      },
    );
  }
}
