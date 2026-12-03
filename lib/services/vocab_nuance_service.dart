import 'dart:math';

import '../data/hanja_lexicon.dart';
import '../models/book_page.dart';
import '../models/word_relation.dart';
import 'word_relation_service.dart';

enum VocabNuanceQuestionKind { register, hanjaRoot, sharedMeaning, relation }

class VocabNuanceOption {
  const VocabNuanceOption({
    required this.korean,
    required this.meaning,
    this.hanja = '',
  });

  final String korean;
  final String meaning;
  final String hanja;
}

class VocabNuanceQuestion {
  const VocabNuanceQuestion({
    required this.id,
    required this.kind,
    required this.promptDe,
    required this.promptEn,
    required this.options,
    required this.correctKorean,
    required this.explanationDe,
    required this.explanationEn,
  });

  final String id;
  final VocabNuanceQuestionKind kind;
  final String promptDe;
  final String promptEn;
  final List<VocabNuanceOption> options;
  final String correctKorean;
  final String explanationDe;
  final String explanationEn;

  String promptFor(String language) => language == 'en' ? promptEn : promptDe;

  String explanationFor(String language) =>
      language == 'en' ? explanationEn : explanationDe;
}

class VocabNuanceCluster {
  const VocabNuanceCluster({
    required this.id,
    required this.words,
    required this.reason,
    this.relation,
  });

  final String id;
  final List<ExtractedWord> words;
  final String reason;
  final WordNeighbor? relation;
}

/// Finds synonym / register clusters in the learner's own list and turns
/// them into playful comparison questions. Hanja is the teaching hook.
class VocabNuanceService {
  const VocabNuanceService._();

  static List<VocabNuanceCluster> clustersFor(
    Iterable<ExtractedWord> words, {
    String language = 'de',
    List<WordRelationCluster> canonical = const [],
  }) {
    final known = {for (final cluster in canonical) cluster.sourceKo: cluster};
    final byGroup = <String, Map<String, ExtractedWord>>{};
    for (final word in words) {
      final entry = _entryFor(word);
      if (entry == null || entry.synonymGroup.isEmpty) continue;
      byGroup.putIfAbsent(entry.synonymGroup, () => {})[entry.korean] = word;
    }
    final clusters = <VocabNuanceCluster>[];
    for (final group in byGroup.entries) {
      final members = group.value.values.toList();
      for (var i = 0; i < members.length; i++) {
        for (final second in members.skip(i + 1)) {
          final first = members[i];
          final relation =
              _relationFor(first, second, known[first.korean]) ??
              _relationFor(second, first, known[second.korean]);
          if (relation == null &&
              (known.containsKey(first.korean) ||
                  known.containsKey(second.korean) ||
                  !_reviewedHanjaPairs.contains((
                        first.korean,
                        second.korean,
                      )) &&
                      !_reviewedHanjaPairs.contains((
                        second.korean,
                        first.korean,
                      )))) {
            continue;
          }
          clusters.add(
            VocabNuanceCluster(
              id: 'group:${group.key}:${first.korean}:${second.korean}',
              words: [first, second],
              reason: relation == null ? 'hanja_group' : 'word_relation',
              relation: relation,
            ),
          );
        }
      }
    }
    return clusters;
  }

  static List<WordRelationCluster> studyClustersFor(
    Iterable<ExtractedWord> words,
    List<WordRelationCluster> canonical,
  ) {
    final notebook = {for (final word in words) word.korean: word};
    bool matches(String ko, String de, String en) {
      final word = notebook[ko];
      return word != null && _matchesGloss(word, de, en);
    }
    return [
      for (final cluster in canonical)
        if (matches(cluster.sourceKo, cluster.sourceDe, cluster.sourceEn) &&
            [...cluster.synonyms, ...cluster.antonyms].any(
              (neighbor) => matches(neighbor.ko, neighbor.de, neighbor.en),
            ))
          cluster,
    ];
  }

  static List<VocabNuanceQuestion> questionsFor(
    Iterable<ExtractedWord> words, {
    String language = 'de',
    List<WordRelationCluster> canonical = const [],
  }) {
    final list = words
        .where((word) => word.korean.trim().isNotEmpty)
        .toList(growable: false);
    final questions = _notebookRelations(list, canonical);
    final seen = <String>{};

    for (final cluster in clustersFor(
      list,
      language: language,
      canonical: canonical,
    )) {
      final register = _registerQuestion(cluster, language: language);
      if (register != null && seen.add(register.id)) {
        questions.add(register);
      }
      final meaning = _sharedMeaningQuestion(cluster, language: language);
      if (meaning != null && seen.add(meaning.id)) {
        questions.add(meaning);
      }
    }

    for (final word in list) {
      final root = _hanjaRootQuestion(word, list, language: language);
      if (root != null && seen.add(root.id)) {
        questions.add(root);
      }
    }
    return questions;
  }

  static List<VocabNuanceQuestion> _notebookRelations(
    List<ExtractedWord> words,
    List<WordRelationCluster> canonical,
  ) {
    final notebook = {for (final word in words) word.korean: word};
    if (notebook.length < 3 || canonical.isEmpty) return [];
    final allowed = <String>{};
    bool matches(String ko, String de, String en) {
      final word = notebook[ko];
      return word != null && _matchesGloss(word, de, en);
    }

    final sources = <WordRelationCluster>[];
    final answers = <(String, WordRelationKind, String), WordNeighbor>{};
    for (final cluster in canonical) {
      final sourceMatches = matches(
        cluster.sourceKo,
        cluster.sourceDe,
        cluster.sourceEn,
      );
      if (sourceMatches) allowed.add(cluster.sourceKo);
      for (final (kind, neighbors) in [
        (WordRelationKind.synonym, cluster.synonyms),
        (WordRelationKind.antonym, cluster.antonyms),
        (WordRelationKind.related, cluster.related),
      ]) {
        for (final n in neighbors) {
          if (!matches(n.ko, n.de, n.en)) continue;
          allowed.add(n.ko);
          if (sourceMatches &&
              !cluster.sourceKo.contains(n.ko) &&
              kind != WordRelationKind.related &&
              n.quizSenseDe.isNotEmpty &&
              n.quizSenseEn.isNotEmpty &&
              n.nuanceDe.isNotEmpty &&
              n.nuanceEn.isNotEmpty) {
            answers[(cluster.id, kind, n.ko)] = n;
          }
        }
      }
      if (sourceMatches) sources.add(cluster);
    }
    if (answers.isEmpty || allowed.length < 3) return [];
    final questions = <VocabNuanceQuestion>[];
    final items = WordRelationService.buildQuiz(
      clusters: sources,
      distractorClusters: canonical,
      notebookOptions: allowed,
      random: Random(0),
      cap: sources.fold<int>(
        0,
        (n, c) => n + c.synonyms.length + c.antonyms.length,
      ),
    );
    for (final item in items) {
      final answer = answers[(item.clusterId, item.kind, item.answerKo)];
      if (answer == null) continue;
      final synonym = item.kind == WordRelationKind.synonym;
      final ko = item.sourceKo;
      questions.add(
        VocabNuanceQuestion(
          id: 'relation:${item.clusterId}:${item.kind.name}:${answer.ko}',
          kind: VocabNuanceQuestionKind.relation,
          promptDe:
              '${item.promptDe} ${synonym ? 'Welches Wort bedeutet hier etwas Ähnliches wie' : 'Welches Wort ist hier das Gegenteil von'} „$ko“?',
          promptEn:
              '${item.promptEn} ${synonym ? 'Which word is close in meaning to' : 'Which word is the opposite of'} “$ko” here?',
          options: [
            for (final option in item.options)
              VocabNuanceOption(korean: option, meaning: ''),
          ],
          correctKorean: answer.ko,
          explanationDe: answer.nuanceDe,
          explanationEn: answer.nuanceEn,
        ),
      );
    }
    return questions;
  }

  static VocabNuanceQuestion? _registerQuestion(
    VocabNuanceCluster cluster, {
    required String language,
  }) {
    HanjaWordEntry? formal;
    HanjaWordEntry? everyday;
    ExtractedWord? formalWord;
    ExtractedWord? everydayWord;
    for (final word in cluster.words) {
      final entry = _entryFor(word);
      if (entry == null) {
        continue;
      }
      if (entry.isFormal && formal == null) {
        formal = entry;
        formalWord = word;
      } else if (!entry.isFormal && everyday == null) {
        everyday = entry;
        everydayWord = word;
      }
    }
    if (formal == null ||
        everyday == null ||
        formalWord == null ||
        everydayWord == null) {
      return null;
    }
    return VocabNuanceQuestion(
      id: 'register:${everyday.korean}:${formal.korean}',
      kind: VocabNuanceQuestionKind.register,
      promptDe: 'Welches Wort ist förmlicher?',
      promptEn: 'Which word is more formal?',
      options: <VocabNuanceOption>[
        _optionFor(everydayWord, everyday, language),
        _optionFor(formalWord, formal, language),
      ],
      correctKorean: formal.korean,
      explanationDe:
          '${formal.korean} (${formal.hanja.isEmpty ? 'kein Hanja' : formal.hanja}) '
          'ist förmlicher als ${everyday.korean}'
          '${everyday.hanja.isEmpty ? '' : ' (${everyday.hanja})'}. ${cluster.relation?.nuanceDe.isNotEmpty == true ? cluster.relation!.nuanceDe : formal.nuanceDe}',
      explanationEn:
          '${formal.korean} (${formal.hanja.isEmpty ? 'no Hanja' : formal.hanja}) '
          'is more formal than ${everyday.korean}'
          '${everyday.hanja.isEmpty ? '' : ' (${everyday.hanja})'}. ${cluster.relation?.nuanceEn.isNotEmpty == true ? cluster.relation!.nuanceEn : formal.nuanceEn}',
    );
  }

  static VocabNuanceQuestion? _sharedMeaningQuestion(
    VocabNuanceCluster cluster, {
    required String language,
  }) {
    if (cluster.words.length < 2) {
      return null;
    }
    final first = cluster.words[0];
    final second = cluster.words[1];
    final firstEntry = _entryFor(first);
    final secondEntry = _entryFor(second);
    final firstHanja = firstEntry?.hanja ?? '';
    final secondHanja = secondEntry?.hanja ?? '';
    if (firstHanja == secondHanja) {
      return null;
    }

    return VocabNuanceQuestion(
      id: 'meaning:${first.korean}:${second.korean}',
      kind: VocabNuanceQuestionKind.sharedMeaning,
      promptDe: 'Welche Hanja-Schreibung gehört zu „${first.korean}“?',
      promptEn: 'Which Hanja spelling belongs to “${first.korean}”?',
      options: <VocabNuanceOption>[
        VocabNuanceOption(
          korean: first.korean,
          meaning: firstHanja.isEmpty ? first.korean : firstHanja,
          hanja: firstHanja,
        ),
        VocabNuanceOption(
          korean: second.korean,
          meaning: secondHanja.isEmpty ? second.korean : secondHanja,
          hanja: secondHanja,
        ),
      ],
      correctKorean: first.korean,
      explanationDe: cluster.relation?.nuanceDe.isNotEmpty == true
          ? cluster.relation!.nuanceDe
          : _pairExplanation(first, second, firstEntry, secondEntry, 'de'),
      explanationEn: cluster.relation?.nuanceEn.isNotEmpty == true
          ? cluster.relation!.nuanceEn
          : _pairExplanation(first, second, firstEntry, secondEntry, 'en'),
    );
  }

  static VocabNuanceQuestion? _hanjaRootQuestion(
    ExtractedWord word,
    List<ExtractedWord> pool, {
    required String language,
  }) {
    final entry = _entryFor(word);
    if (entry == null || entry.roots.isEmpty) {
      return null;
    }
    final root = entry.roots.first;
    ExtractedWord? distractor;
    for (final candidate in pool) {
      if (candidate.korean == word.korean) {
        continue;
      }
      final other = _entryFor(candidate);
      if (other == null ||
          other.hanja.contains(root.character) ||
          other.roots.any((item) => item.character == root.character)) {
        continue;
      }
      distractor = candidate;
      break;
    }
    if (distractor == null) {
      return null;
    }
    return VocabNuanceQuestion(
      id: 'root:${root.character}:${word.korean}',
      kind: VocabNuanceQuestionKind.hanjaRoot,
      promptDe:
          'Welches Wort trägt die Silbe ${root.character} (${root.meaningDe})?',
      promptEn:
          'Which word carries the root ${root.character} (${root.meaningEn})?',
      options: <VocabNuanceOption>[
        _rootOption(word, language, root.character),
        _rootOption(distractor, language, root.character),
      ],
      correctKorean: word.korean,
      explanationDe:
          '${word.korean} ${entry.hanja} enthält ${root.character} = ${root.meaningDe}.',
      explanationEn:
          '${word.korean} ${entry.hanja} contains ${root.character} = ${root.meaningEn}.',
    );
  }

  static VocabNuanceOption _rootOption(
    ExtractedWord word,
    String language,
    String character,
  ) {
    final gloss = word.translationFor(language);
    return VocabNuanceOption(
      korean: word.korean,
      meaning: gloss.contains(character) ? '' : gloss,
    );
  }

  static VocabNuanceOption _optionFor(
    ExtractedWord word,
    HanjaWordEntry? entry,
    String language,
  ) => VocabNuanceOption(
    korean: word.korean,
    meaning: _displayMeaning(word, language),
    hanja: entry?.hanja ?? '',
  );

  static String _pairExplanation(
    ExtractedWord first,
    ExtractedWord second,
    HanjaWordEntry? firstEntry,
    HanjaWordEntry? secondEntry,
    String language,
  ) {
    final firstHanja = firstEntry?.hanja ?? '';
    final secondHanja = secondEntry?.hanja ?? '';
    final firstNote = firstEntry?.nuanceFor(language) ?? '';
    final secondNote = secondEntry?.nuanceFor(language) ?? '';
    if (language == 'en') {
      return '${first.korean} ${firstHanja.isEmpty ? '' : '($firstHanja)'} '
              'and ${second.korean} ${secondHanja.isEmpty ? '' : '($secondHanja)'} '
              'are close, but not the same. $firstNote $secondNote'
          .trim();
    }
    return '${first.korean} ${firstHanja.isEmpty ? '' : '($firstHanja)'} '
            'und ${second.korean} ${secondHanja.isEmpty ? '' : '($secondHanja)'} '
            'liegen nah beieinander, sind aber nicht gleich. $firstNote $secondNote'
        .trim();
  }

  // These lexicon pairs compare the same sense and grammatical form when no
  // Word Web source exists. A shared topic or notebook translation alone is
  // insufficient (e.g. 약속 and 계약).
  static const _reviewedHanjaPairs = {
    ('시작', '개시'),
    ('나라', '국가'),
    ('대답', '답변'),
    ('처음', '최초'),
    ('몸', '신체'),
    ('가게', '상점'),
    ('값', '가격'),
    ('나이', '연령'),
    ('뜻', '의미'),
    ('오늘', '금일'),
    ('내일', '명일'),
  };

  static WordNeighbor? _relationFor(
    ExtractedWord source,
    ExtractedWord neighbor,
    WordRelationCluster? cluster,
  ) {
    if (cluster == null ||
        !_matchesGloss(source, cluster.sourceDe, cluster.sourceEn))
      return null;
    return cluster.synonyms
        .where(
          (item) =>
              item.ko == neighbor.korean &&
              _matchesGloss(neighbor, item.de, item.en),
        )
        .firstOrNull;
  }

  static bool _matchesGloss(ExtractedWord word, String de, String en) {
    bool matches(String notebookGloss, String reference) {
      final gloss = notebookGloss.trim().toLowerCase();
      final expected = reference.trim().toLowerCase();
      if (gloss == expected) return true;
      return expected.split(RegExp(r'[,;]|\s+/\s+')).any((part) =>
          part.trim() == gloss ||
          part.replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '').trim() == gloss);
    }
    final german = word.translationFor('de').trim();
    final english = word.translationFor('en').trim();
    return (german.isNotEmpty || english.isNotEmpty) &&
        (german.isEmpty || matches(german, de)) &&
        (english.isEmpty || matches(english, en));
  }

  // A notebook may contain another sense, such as tea rather than 車, or
  // an inflected derivative whose lexicon entry describes a different noun.
  static HanjaWordEntry? _entryFor(ExtractedWord word) {
    final entry = HanjaLexicon.lookup(word.korean);
    if (entry == null || entry.korean != word.korean) return null;
    final senses = const {
      '차': ('Auto, Wagen, Fahrzeug', 'car, vehicle'),
      '사고': ('Denken, Denkprozess', 'thinking, thought'),
      '시각': ('Zeitpunkt, Uhrzeit', 'point in time, time of day'),
      '가정': ('Familie, Haushalt', 'family, household'),
      '말': ('Wort, Sprache, Rede', 'word, language, speech'),
      '일': ('Arbeit', 'work'),
      '시장': ('Markt', 'market'),
      '국가': ('Staat, Land', 'state, country, nation'),
      '값': ('Preis, Kaufpreis', 'price, cost'),
      '개시': (
        'Beginn, Anfang, Eröffnung',
        'start, commencement, beginning, opening',
      ),
    }[entry.korean];
    return senses == null || _matchesGloss(word, senses.$1, senses.$2)
        ? entry
        : null;
  }

  static String _displayMeaning(ExtractedWord word, String language) =>
      word.translationFor(language);
}
