import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../data/vocab_headword_aliases.dart';
import '../models/course_mastery.dart';
import '../models/curriculum.dart';
import '../models/vocab.dart';
import '../models/word_relation.dart';
import 'curriculum_catalog.dart';
import 'data_loader.dart';
import 'storage_service.dart';

/// Loads the word-web seed and builds learner-scoped study / quiz decks.
///
/// This is free practice. It does not write course evidence or Hanok grants.
class WordRelationService {
  WordRelationService._();

  static const String assetPath = 'assets/data/word_relations.json';
  static const int quizCap = 10;

  static List<WordRelationCluster>? _clusters;

  @visibleForTesting
  static Future<CurriculumCatalog> Function()? catalogLoaderForTesting;

  @visibleForTesting
  static Future<List<Vocab>> Function()? vocabLoaderForTesting;

  static Future<List<WordRelationCluster>> load({
    Future<String> Function(String path)? assetLoader,
  }) async {
    if (_clusters != null && assetLoader == null) {
      return _clusters!;
    }
    final raw =
        await (assetLoader?.call(assetPath) ??
            rootBundle.loadString(assetPath, cache: false));
    final parsed = parseClusters(raw);
    if (assetLoader == null) {
      _clusters = parsed;
    }
    return parsed;
  }

  static Future<List<WordRelationCluster>> loadFromBundle(AssetBundle bundle) =>
      bundle.loadStructuredData(assetPath, (raw) async => parseClusters(raw));

  static List<WordRelationCluster> parseClusters(String raw) {
    final decoded = json.decode(raw);
    if (decoded is! Map<String, dynamic>) {
      return const [];
    }
    final list = decoded['clusters'];
    if (list is! List) {
      return const [];
    }
    final seenIds = <String>{};
    final seenSources = <String>{};
    final out = <WordRelationCluster>[];
    for (final item in list) {
      if (item is! Map) {
        continue;
      }
      final cluster = WordRelationCluster.fromJson(
        Map<String, dynamic>.from(item),
      );
      if (cluster.id.isEmpty ||
          cluster.sourceKo.isEmpty ||
          !cluster.hasStudyContent) {
        continue;
      }
      if (!seenIds.add(cluster.id) || !seenSources.add(cluster.sourceKo)) {
        continue;
      }
      out.add(cluster);
    }
    return List<WordRelationCluster>.unmodifiable(out);
  }

  static List<WordRelationCluster> filterForLearner({
    required List<WordRelationCluster> clusters,
    required Set<String> seenKorean,
    required WordWebScope scope,
  }) {
    final seen = {for (final word in seenKorean) word.trim()}.difference({''});
    return [
      for (final cluster in clusters)
        if (_matchesScope(cluster, seen, scope)) cluster,
    ];
  }

  static bool _matchesScope(
    WordRelationCluster cluster,
    Set<String> seen,
    WordWebScope scope,
  ) {
    if (scope == WordWebScope.learned) {
      return seen.contains(cluster.sourceKo);
    }
    return true;
  }

  static List<WordRelationQuizItem> buildQuiz({
    required List<WordRelationCluster> clusters,
    List<WordRelationCluster>? distractorClusters,
    Random? random,
    int cap = quizCap,
    Set<String>? notebookOptions,
  }) {
    final rng = random ?? Random();
    final candidates = <_QuizSeed>[];
    final corpus = [...clusters, ...?distractorClusters];
    final knownRelations = _knownRelations(corpus);
    final alternatives = _alternativeAnswers(corpus);
    for (final cluster in clusters) {
      for (final (kind, neighbors) in [
        (WordRelationKind.synonym, cluster.synonyms),
        (WordRelationKind.antonym, cluster.antonyms),
      ]) {
        for (final answer in neighbors) {
          if (answer.quizSenseDe.isEmpty != answer.quizSenseEn.isEmpty ||
              answer.quizSenseDe.contains(answer.ko) ||
              answer.quizSenseEn.contains(answer.ko)) {
            continue;
          }
          candidates.add(
            _QuizSeed(
              kind: kind,
              // Only legacy rows without either authored field draw random distractors.
              reviewedDistractors: answer.quizDistractorsKo ??
                  (answer.quizSenseDe.isNotEmpty ? const [] : null),
              cluster: cluster,
              answerKo: answer.ko,
              promptDe: answer.quizSenseDe.isEmpty
                  ? cluster.sourceKo
                  : answer.quizSenseDe,
              promptEn: answer.quizSenseEn.isEmpty
                  ? cluster.sourceKo
                  : answer.quizSenseEn,
              blocked: {
                cluster.sourceKo,
                ...?knownRelations[cluster.sourceKo],
                ...?alternatives[answer.ko],
              },
            ),
          );
        }
      }
      if (cluster.related.isNotEmpty) {
        final answer = cluster.related.first;
        candidates.add(
          _QuizSeed(
            kind: WordRelationKind.related,
            cluster: cluster,
            answerKo: answer.ko,
            promptDe: answer.de,
            promptEn: answer.en,
            blocked: {
              cluster.sourceKo,
              ...?knownRelations[cluster.sourceKo],
              ...cluster.relatedQuizExclusions,
              ...?alternatives[answer.ko],
            },
          ),
        );
      }
      if (cluster.expressions.isNotEmpty) {
        final answer = cluster.expressions.first;
        candidates.add(
          _QuizSeed(
            kind: WordRelationKind.expression,
            cluster: cluster,
            answerKo: answer.ko,
            promptDe: answer.de,
            promptEn: answer.en,
            blocked: {
              cluster.sourceKo,
              ...cluster.expressions.map((n) => n.ko),
              ...?alternatives[answer.ko],
            },
          ),
        );
      }
    }

    final poolByKind = <WordRelationKind, List<String>>{};
    for (final cluster in distractorClusters ?? clusters) {
      _addPool(poolByKind, WordRelationKind.synonym, [
        for (final item in cluster.synonyms) item.ko,
      ]);
      _addPool(poolByKind, WordRelationKind.antonym, [
        for (final item in cluster.antonyms) item.ko,
      ]);
      _addPool(poolByKind, WordRelationKind.related, [
        for (final item in cluster.related) item.ko,
      ]);
      _addPool(poolByKind, WordRelationKind.expression, [
        for (final item in cluster.expressions) item.ko,
      ]);
    }

    final items = <WordRelationQuizItem>[];
    candidates.shuffle(rng);
    for (final seed in candidates) {
      if (items.length >= cap) {
        break;
      }
      final options = seed.reviewedDistractors != null
          ? _reviewedOptions(seed, notebookOptions, rng)
          : notebookOptions == null
          ? _optionsFor(seed, poolByKind, rng)
          : const <String>[];
      if (options.isEmpty) {
        continue;
      }
      items.add(
        WordRelationQuizItem(
          kind: seed.kind,
          clusterId: seed.cluster.id,
          sourceKo: seed.cluster.sourceKo,
          promptDe: seed.promptDe,
          promptEn: seed.promptEn,
          answerKo: seed.answerKo,
          options: options,
        ),
      );
    }
    return items;
  }

  /// "Related" includes known synonyms, antonyms, and expressions too.
  /// Treat explicit links in either direction as valid associations. Missing
  /// links do not prove unrelatedness: authored question review is still needed.
  static Map<String, Set<String>> _knownRelations(
    Iterable<WordRelationCluster> clusters,
  ) {
    final relations = <String, Set<String>>{};
    for (final cluster in clusters) {
      final source = cluster.sourceKo.trim();
      if (source.isEmpty) {
        continue;
      }
      final neighbors = [
        ...cluster.synonyms.map((item) => item.ko),
        ...cluster.antonyms.map((item) => item.ko),
        ...cluster.related.map((item) => item.ko),
        ...cluster.expressions.map((item) => item.ko),
      ];
      for (final raw in neighbors) {
        final neighbor = raw.trim();
        if (neighbor.isEmpty) {
          continue;
        }
        relations.putIfAbsent(source, () => <String>{}).add(neighbor);
        relations.putIfAbsent(neighbor, () => <String>{}).add(source);
      }
    }
    return relations;
  }

  // A second translation of the answer or an explicitly linked near-synonym
  // is a poor wrong option, even when it came from another cluster.
  static Map<String, Set<String>> _alternativeAnswers(
    Iterable<WordRelationCluster> clusters,
  ) {
    final byGloss = <(String, String), Set<String>>{};
    final alternatives = <String, Set<String>>{};
    void index(String ko, String de, String en) {
      for (final (language, gloss) in [('de', de), ('en', en)]) {
        for (final part in gloss.toLowerCase().split(RegExp(r'[,;/]'))) {
          final key = part.trim();
          if (key.isNotEmpty) {
            byGloss.putIfAbsent((language, key), () => {}).add(ko);
          }
        }
      }
    }

    for (final cluster in clusters) {
      index(cluster.sourceKo, cluster.sourceDe, cluster.sourceEn);
      for (final word in [
        ...cluster.synonyms,
        ...cluster.antonyms,
        ...cluster.related,
      ]) {
        index(word.ko, word.de, word.en);
      }
      for (final phrase in cluster.expressions) {
        index(phrase.ko, phrase.de, phrase.en);
      }
      for (final synonym in cluster.synonyms) {
        alternatives.putIfAbsent(cluster.sourceKo, () => {}).add(synonym.ko);
        alternatives.putIfAbsent(synonym.ko, () => {}).add(cluster.sourceKo);
      }
    }
    for (final words in byGloss.values.where((words) => words.length > 1)) {
      for (final word in words) {
        alternatives.putIfAbsent(word, () => {}).addAll(words);
      }
    }
    return alternatives;
  }

  static void _addPool(
    Map<WordRelationKind, List<String>> pool,
    WordRelationKind kind,
    Iterable<String> words,
  ) {
    final list = pool.putIfAbsent(kind, () => <String>[]);
    for (final word in words) {
      final trimmed = word.trim();
      if (trimmed.isEmpty || list.contains(trimmed)) {
        continue;
      }
      list.add(trimmed);
    }
  }

  static List<String> _reviewedOptions(_QuizSeed seed, Set<String>? notebookOptions, Random rng) {
    final reviewed = seed.reviewedDistractors!.where((ko) =>
        ko.isNotEmpty && ko != seed.answerKo && !seed.blocked.contains(ko)).toSet();
    if (reviewed.length < 3) return const [];
    if (notebookOptions != null && !notebookOptions.contains(seed.answerKo)) return const [];
    final choices = (notebookOptions == null ? reviewed : reviewed.intersection(notebookOptions)).toList()..shuffle(rng);
    if (choices.isEmpty) return const [];
    return [seed.answerKo, ...choices.take(notebookOptions == null ? 3 : 1)]..shuffle(rng);
  }

  static List<String> _optionsFor(
    _QuizSeed seed,
    Map<WordRelationKind, List<String>> pool,
    Random rng,
  ) {
    final sameKind = [
      for (final word in pool[seed.kind] ?? const <String>[])
        if (!seed.blocked.contains(word) && word != seed.answerKo) word,
    ]..shuffle(rng);
    final distractors = [...sameKind];
    if (distractors.length < 3) {
      final extras = <String>{
        for (final words in pool.values)
          for (final word in words)
            if (!seed.blocked.contains(word) &&
                word != seed.answerKo &&
                !distractors.contains(word))
              word,
      }.toList()..shuffle(rng);
      distractors.addAll(extras);
    }
    if (distractors.length < 3) {
      return const [];
    }
    final options = <String>[seed.answerKo, ...distractors.take(3)];
    options.shuffle(rng);
    return options;
  }

  /// Korean strings the learner has already met in packs or SRS reviews.
  ///
  /// Grammar pattern IDs stay out: they are not Korean headwords.
  static Set<String> learnedKorean() {
    return {
      for (final word in [...Storage.vokSeenIds, ...Storage.srsReviewedIds])
        if (word.trim().isNotEmpty)
          VocabHeadwordAliases.currentSurface(word.trim()),
    };
  }

  /// Pack/SRS Korean plus course vocab the learner already answered or finished.
  ///
  /// Snapshot or catalog failures keep the sync [learnedKorean] set. This
  /// method never writes course evidence or Hanok grants.
  static Future<Set<String>> learnedKoreanWithCourse({
    CourseMasterySnapshot? snapshot,
    Future<CurriculumCatalog> Function()? catalogLoader,
    Future<List<Vocab>> Function()? vocabLoader,
  }) async {
    final learned = learnedKorean();
    try {
      final mastery = snapshot ?? _snapshotFromStorage();
      CurriculumCatalog? catalog;
      try {
        catalog =
            await (catalogLoader ??
                catalogLoaderForTesting ??
                CurriculumCatalog.load)();
      } catch (_) {
        catalog = null;
      }
      final loadedCatalog = catalog;
      final ids = courseVocabContentIds(
        snapshot: mastery,
        linksForCompletedUnit: loadedCatalog?.linksForCourseUnit,
        passThresholdForUnit: loadedCatalog == null
            ? null
            : (unitId) {
                if (unitId == null || unitId.isEmpty) {
                  return null;
                }
                return loadedCatalog.courseUnitFor(unitId)?.passThreshold;
              },
      );
      if (ids.isEmpty) {
        return learned;
      }
      final rows =
          await (vocabLoader ??
              vocabLoaderForTesting ??
              DataLoader.loadVocab)();
      final byId = {for (final item in rows) item.id: item};
      return {
        ...learned,
        for (final id in ids)
          if (byId[id] != null && byId[id]!.korean.trim().isNotEmpty)
            byId[id]!.korean.trim(),
      };
    } catch (_) {
      return learned;
    }
  }

  @visibleForTesting
  static Set<String> courseVocabContentIds({
    required CourseMasterySnapshot snapshot,
    Iterable<ContentLink> Function(String unitId)? linksForCompletedUnit,
    double? Function(String? courseUnitId)? passThresholdForUnit,
  }) {
    final ids = <String>{};
    final latestById = <String, MasteryEvidence>{};
    for (final item in snapshot.evidence) {
      if (item.contentKind != CurriculumContentKind.vocab) {
        continue;
      }
      final id = item.contentId.trim();
      if (id.isEmpty) {
        continue;
      }
      final existing = latestById[id];
      if (existing == null || item.occurredAt.isAfter(existing.occurredAt)) {
        latestById[id] = item;
      }
    }
    for (final item in latestById.values) {
      if (_latestVocabEvidenceCounts(item, passThresholdForUnit)) {
        ids.add(item.contentId.trim());
      }
    }
    final lookup = linksForCompletedUnit;
    if (lookup != null) {
      for (final unitId in snapshot.completedUnitIds) {
        for (final link in lookup(unitId)) {
          if (link.contentKind == CurriculumContentKind.vocab) {
            final id = link.contentId.trim();
            if (id.isNotEmpty) {
              ids.add(id);
            }
          }
        }
      }
    }
    return ids;
  }

  static bool _latestVocabEvidenceCounts(
    MasteryEvidence item,
    double? Function(String? courseUnitId)? passThresholdForUnit,
  ) {
    if (!item.isCorrect) {
      return false;
    }
    if (passThresholdForUnit == null) {
      return true;
    }
    final unitId = item.courseUnitId?.trim();
    if (unitId == null || unitId.isEmpty) {
      return true;
    }
    final threshold = passThresholdForUnit(unitId);
    if (threshold == null) {
      return true;
    }
    final score = item.score;
    if (score == null) {
      return false;
    }
    return score >= threshold;
  }

  static CourseMasterySnapshot _snapshotFromStorage() {
    final raw = Storage.courseMasterySnapshotRawJson.trim();
    if (raw.isEmpty) {
      return const CourseMasterySnapshot.empty();
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('course mastery snapshot must be an object');
    }
    return CourseMasterySnapshot.decodeAndMigrate(
      Map<String, dynamic>.from(decoded),
    );
  }

  static void resetForTesting() {
    _clusters = null;
    catalogLoaderForTesting = null;
    vocabLoaderForTesting = null;
  }
}

class _QuizSeed {
  const _QuizSeed({
    required this.kind,
    required this.cluster,
    required this.answerKo,
    required this.promptDe,
    required this.promptEn,
    required this.blocked,
    this.reviewedDistractors,
  });

  final WordRelationKind kind;
  final WordRelationCluster cluster;
  final String answerKo;
  final String promptDe;
  final String promptEn;
  final Set<String> blocked;
  final List<String>? reviewedDistractors;
}
