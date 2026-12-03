import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ko_lernen_app/models/course_mastery.dart';
import 'package:ko_lernen_app/models/curriculum.dart';
import 'package:ko_lernen_app/models/vocab.dart';
import 'package:ko_lernen_app/models/word_relation.dart';
import 'package:ko_lernen_app/services/data_loader.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/services/word_relation_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(WordRelationService.resetForTesting);

  tearDown(() {
    WordRelationService.resetForTesting();
    DataLoader.reset();
  });

  test('live seed links every source to an existing vocab row', () async {
    final clusters = await WordRelationService.load();
    final vocab = await DataLoader.loadVocab();
    final byId = {for (final item in vocab) item.id: item};
    final byKorean = {for (final item in vocab) item.korean: item};

    expect(clusters, isNotEmpty);
    expect(clusters.length, 116);
    expect(clusters.where((c) => c.level == 'A1'), hasLength(52));
    expect(clusters.where((c) => c.level == 'A2'), hasLength(12));
    expect(clusters.where((c) => c.level == 'B1'), hasLength(20));
    expect(clusters.where((c) => c.level == 'B2'), hasLength(16));
    expect(clusters.where((c) => c.level == 'C1'), hasLength(8));
    expect(clusters.where((c) => c.level == 'C2'), hasLength(8));
    expect(clusters.where((c) => c.synonyms.isEmpty), isEmpty);
    for (final cluster in clusters) {
      expect(cluster.hasStudyContent, isTrue, reason: cluster.id);
      expect(cluster.sourceDe, isNotEmpty, reason: cluster.id);
      expect(cluster.sourceEn, isNotEmpty, reason: cluster.id);
      expect(
        byId.containsKey(cluster.sourceVocabId),
        isTrue,
        reason: cluster.id,
      );
      expect(byId[cluster.sourceVocabId]!.korean, cluster.sourceKo);
      expect(
        cluster.level,
        byId[cluster.sourceVocabId]!.level,
        reason: '${cluster.id} must follow its source vocabulary level',
      );
      expect(byId[cluster.sourceVocabId]!.german, cluster.sourceDe);
      expect(byId[cluster.sourceVocabId]!.english, cluster.sourceEn);
      expect(
        byKorean.containsKey(cluster.sourceKo),
        isTrue,
        reason: cluster.id,
      );
      expect(cluster.expressions, isNotEmpty, reason: cluster.id);
    }
  });

  test('reviewed plausible associations cannot be marked wrong', () async {
    final clusters = await WordRelationService.load();
    final items = WordRelationService.buildQuiz(
      clusters: clusters,
      random: Random(4),
      cap: 1000,
    );
    final byId = {for (final cluster in clusters) cluster.id: cluster};
    final related = items.where((q) => q.kind == WordRelationKind.related);
    expect(related.length, clusters.where((c) => c.related.isNotEmpty).length);
    expect(byId['rel_a1_0007']!.relatedQuizExclusions, contains('가족'));
    for (final q in related) {
      final c = byId[q.clusterId]!;
      expect(q.options.toSet(), hasLength(4));
      expect(
        q.options.toSet().intersection(c.relatedQuizExclusions.toSet()),
        isEmpty,
      );
      expect(q.promptGloss('en'), c.related.first.en);
      expect(q.promptGloss('de'), c.related.first.de);
    }
  });

  test('learnedKorean unions pack seen and SRS Korean keys', () async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
    await Storage.addVokSeen('크다');
    await Storage.srsReview('감사합니다', gotIt: true);

    expect(
      WordRelationService.learnedKorean(),
      containsAll(<String>{'크다', '감사합니다'}),
    );
    expect(WordRelationService.learnedKorean(), isNot(contains('')));
  });

  test('learnedKoreanWithCourse unions correct course vocab ids', () async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();

    expect(WordRelationService.learnedKorean(), isEmpty);

    const korean = '테스트단어';
    const vocabId = 'vocab_course_only';
    final seen = await WordRelationService.learnedKoreanWithCourse(
      snapshot: CourseMasterySnapshot(
        completedUnitIds: const ['unit-a'],
        evidence: [
          MasteryEvidence(
            conceptId: 'concept-a',
            contentKind: CurriculumContentKind.vocab,
            contentId: vocabId,
            isCorrect: true,
            occurredAt: DateTime.utc(2026, 8, 1),
          ),
          MasteryEvidence(
            conceptId: 'concept-b',
            contentKind: CurriculumContentKind.vocab,
            contentId: 'ignored-wrong',
            isCorrect: false,
            occurredAt: DateTime.utc(2026, 8, 1),
          ),
        ],
      ),
      catalogLoader: () async => throw StateError('catalog down'),
      vocabLoader: () async => [
        Vocab(
          id: vocabId,
          korean: korean,
          romanization: 'teseuteu',
          german: 'Testwort',
          level: 'A1',
          posDe: 'Nomen',
          exampleKorean: korean,
          exampleGerman: 'Test',
          topic: 'test',
        ),
      ],
    );

    expect(seen, contains(korean));
    expect(WordRelationService.learnedKorean(), isEmpty);
  });

  test('courseVocabContentIds keeps only the latest passing vocab attempt', () {
    final earlier = MasteryEvidence(
      conceptId: 'concept-a',
      contentKind: CurriculumContentKind.vocab,
      contentId: 'vocab_flip',
      courseUnitId: 'unit-a',
      isCorrect: true,
      occurredAt: DateTime.utc(2026, 8, 1),
      score: 1,
    );
    final laterWrong = MasteryEvidence(
      conceptId: 'concept-a',
      contentKind: CurriculumContentKind.vocab,
      contentId: 'vocab_flip',
      courseUnitId: 'unit-a',
      isCorrect: false,
      occurredAt: DateTime.utc(2026, 8, 2),
      score: 0.2,
    );
    final lowScore = MasteryEvidence(
      conceptId: 'concept-b',
      contentKind: CurriculumContentKind.vocab,
      contentId: 'vocab_low',
      courseUnitId: 'unit-a',
      isCorrect: true,
      occurredAt: DateTime.utc(2026, 8, 3),
      score: 0.4,
    );
    final missingScore = MasteryEvidence(
      conceptId: 'concept-c',
      contentKind: CurriculumContentKind.vocab,
      contentId: 'vocab_noscore',
      courseUnitId: 'unit-a',
      isCorrect: true,
      occurredAt: DateTime.utc(2026, 8, 4),
    );

    expect(
      WordRelationService.courseVocabContentIds(
        snapshot: CourseMasterySnapshot(evidence: [earlier]),
      ),
      contains('vocab_flip'),
    );
    expect(
      WordRelationService.courseVocabContentIds(
        snapshot: CourseMasterySnapshot(evidence: [earlier, laterWrong]),
      ),
      isNot(contains('vocab_flip')),
    );
    expect(
      WordRelationService.courseVocabContentIds(
        snapshot: CourseMasterySnapshot(evidence: [lowScore, missingScore]),
        passThresholdForUnit: (unitId) => unitId == 'unit-a' ? 0.7 : null,
      ),
      isEmpty,
    );
  });

  test('courseVocabContentIds includes completed-unit vocab links', () {
    final ids = WordRelationService.courseVocabContentIds(
      snapshot: const CourseMasterySnapshot(completedUnitIds: ['unit-a']),
      linksForCompletedUnit: (unitId) {
        if (unitId != 'unit-a') {
          return const <ContentLink>[];
        }
        return [
          ContentLink(
            contentKind: CurriculumContentKind.vocab,
            contentId: 'vocab_from_unit',
            courseUnitId: unitId,
            conceptIds: const ['c'],
            role: ContentLinkRole.practice,
          ),
        ];
      },
    );
    expect(ids, contains('vocab_from_unit'));
  });

  test('learned scope keeps only seen source words', () {
    final clusters = WordRelationService.parseClusters(_fixture);
    final learned = WordRelationService.filterForLearner(
      clusters: clusters,
      seenKorean: {'크다'},
      scope: WordWebScope.learned,
    );
    final level = WordRelationService.filterForLearner(
      clusters: clusters,
      seenKorean: const {},
      scope: WordWebScope.all,
    );

    expect(learned.map((c) => c.sourceKo), ['크다']);
    expect(level.map((c) => c.sourceKo), ['크다', '작다', '덥다', '춥다']);
    expect(
      WordRelationService.filterForLearner(
        clusters: clusters,
        seenKorean: const {},
        scope: WordWebScope.learned,
      ),
      isEmpty,
    );
  });

  test(
    'quiz options include the answer and never leak same-cluster neighbors',
    () {
      final clusters = WordRelationService.parseClusters(_fixture);
      final items = WordRelationService.buildQuiz(
        clusters: clusters,
        random: Random(4),
        cap: 8,
      );

      expect(items, isNotEmpty);
      for (final item in items) {
        expect(item.options, hasLength(4));
        expect(item.options.toSet(), hasLength(4));
        expect(item.options, contains(item.answerKo));
        expect(item.options, isNot(contains(item.sourceKo)));
      }
      expect(
        items.any((item) => item.kind == WordRelationKind.antonym),
        isTrue,
      );
      expect(
        items.any((item) => item.kind == WordRelationKind.expression),
        isTrue,
      );
    },
  );

  test(
    'related questions exclude known synonym and antonym neighbors',
    () async {
      final all = await WordRelationService.load();
      final source = all.singleWhere((cluster) => cluster.sourceKo == '알다');
      final known = {
        ...source.synonyms.map((word) => word.ko),
        ...source.antonyms.map((word) => word.ko),
        ...source.related.map((word) => word.ko),
        ...source.expressions.map((word) => word.ko),
      };
      expect(known, contains('이해하다'));
      for (var seed = 0; seed < 100; seed++) {
        final item = WordRelationService.buildQuiz(
          clusters: [source],
          distractorClusters: all,
          random: Random(seed),
        ).singleWhere((item) => item.kind == WordRelationKind.related);
        expect(item.options, hasLength(4));
        expect(item.options, contains(item.answerKo));
        expect(
          item.options
              .where((word) => word != item.answerKo)
              .toSet()
              .intersection(known),
          isEmpty,
          reason: 'Known relations are not wrong answers (seed $seed)',
        );
      }
    },
  );

  test(
    'every authored synonym and antonym sense reaches a four-choice round',
    () async {
      final corpus = await WordRelationService.load();
      for (final cluster in corpus) {
        final quiz = WordRelationService.buildQuiz(
          clusters: [cluster],
          distractorClusters: corpus,
          cap: 100,
          random: Random(4),
        );
        for (final (kind, neighbors) in [
          (WordRelationKind.synonym, cluster.synonyms),
          (WordRelationKind.antonym, cluster.antonyms),
        ]) {
          for (final answer in neighbors) {
            final item = quiz.singleWhere(
              (q) => q.kind == kind && q.answerKo == answer.ko,
            );
            expect(item.promptDe, answer.quizSenseDe);
            expect(item.promptEn, answer.quizSenseEn);
            expect(item.options.toSet(), hasLength(4));
            expect(item.options, contains(answer.ko));
          }
        }
      }
    },
  );

  test('a sense prompt is bilingual and cannot reveal the Korean answer', () {
    final corpus = WordRelationService.parseClusters(_fixture);
    WordRelationCluster source(String de, String en) =>
        WordRelationCluster.fromJson({
          'id': 'sense',
          'sourceKo': '좋다',
          'level': 'A1',
          'antonyms': [
            {
              'ko': '나쁘다',
              'de': 'schlecht',
              'en': 'bad',
              'quizSenseDe': de,
              'quizSenseEn': en,
              'quizDistractorsKo': ['교사', '물고기', '하늘'],
            },
          ],
        });
    List<WordRelationQuizItem> quiz(String de, String en) =>
        WordRelationService.buildQuiz(
          clusters: [source(de, en)],
          distractorClusters: corpus,
          random: Random(4),
        );
    final item = quiz('Qualität einer Sache', 'Quality of an item').single;
    expect(item.promptGloss('en'), 'Quality of an item');
    expect(item.promptGloss('de'), 'Qualität einer Sache');
    expect(quiz('Qualität einer Sache', ''), isEmpty);
    expect(quiz('Qualität einer Sache', 'Choose 나쁘다'), isEmpty);
  });

  test('a missing or unusable reviewed list cannot fall back to random answers', () {
    final corpus = WordRelationService.parseClusters(_fixture);
    for (final wrong in [null, [], ['뒤', '뒤', '오른쪽'], ['앞', '뒤', '왼쪽', '오른쪽']]) {
      final source = WordRelationCluster.fromJson({
        'id': 'direction', 'sourceKo': '앞',
        'antonyms': [{'ko':'뒤','de':'hinten','en':'back','quizSenseDe':'Richtung','quizSenseEn':'Direction',
          if (wrong != null) 'quizDistractorsKo': wrong}],
      });
      expect(WordRelationService.buildQuiz(clusters: [source], distractorClusters: corpus), isEmpty);
    }
  });

  test(
    'equal answer glosses and incoming alternatives stay out of distractors',
    () {
      WordNeighbor word(String ko, String en) =>
          WordNeighbor(ko: ko, de: ko, en: en);
      WordRelationCluster cluster(String ko, List<WordNeighbor> synonyms) =>
          WordRelationCluster(
            id: ko,
            sourceKo: ko,
            sourceVocabId: ko,
            level: 'A1',
            synonyms: synonyms,
          );
      final source = cluster('집', [word('주택', 'house')]);
      final pool = [
        cluster('가옥', [word('집', 'home')]),
        cluster('건물', [word('가옥', 'house'), word('건축물', 'structure')]),
        cluster('일정', [word('계획', 'plan'), word('스케줄', 'schedule')]),
      ];
      for (var seed = 0; seed < 10; seed++) {
        final item = WordRelationService.buildQuiz(
          clusters: [source],
          distractorClusters: pool,
          random: Random(seed),
        ).single;
        expect(item.options, isNot(contains('가옥')));
        expect(item.options, contains('주택'));
      }
    },
  );

  test('related questions respect incoming relations from the full pool', () {
    WordNeighbor neighbor(String ko) => WordNeighbor(ko: ko, de: ko, en: ko);
    WordRelationCluster cluster(String ko, List<String> related) =>
        WordRelationCluster(
          id: ko,
          sourceKo: ko,
          sourceVocabId: ko,
          level: 'A1',
          related: related.map(neighbor).toList(),
        );
    final source = cluster('바다', ['파도']);
    final pool = [
      cluster('해변', ['바다']),
      cluster('여행', ['해변']),
      cluster('주방', ['냄비', '숟가락', '접시', '가스레인지']),
    ];
    for (var seed = 0; seed < 20; seed++) {
      final item = WordRelationService.buildQuiz(
        clusters: [source],
        distractorClusters: pool,
        random: Random(seed),
      ).single;
      expect(item.sourceKo, '바다');
      expect(item.answerKo, '파도');
      expect(item.options.toSet(), hasLength(4));
      expect(item.options, contains('파도'));
      expect(item.options, isNot(contains('바다')));
      expect(item.options, isNot(contains('해변')));
    }
    expect(source.related.single.ko, '파도');
    expect(pool.first.related.single.ko, '바다');
  });

  test(
    'thin learned singleton uses the full seed only for distractors',
    () async {
      final all = await WordRelationService.load();
      final thin = all.firstWhere((cluster) => cluster.sourceKo == '감사합니다');
      final blocked = {
        thin.sourceKo,
        ...thin.synonyms.map((item) => item.ko),
        ...thin.antonyms.map((item) => item.ko),
        ...thin.related.map((item) => item.ko),
        ...thin.expressions.map((item) => item.ko),
      };

      final local = WordRelationService.buildQuiz(clusters: [thin]);
      expect(local.every((q) => q.kind == WordRelationKind.synonym || q.kind == WordRelationKind.antonym), isTrue);
      for (final item in local) {
        final neighbors = item.kind == WordRelationKind.synonym ? thin.synonyms : thin.antonyms;
        final authored = neighbors.singleWhere((n) => n.ko == item.answerKo).quizDistractorsKo!;
        expect(item.options.where((ko) => ko != item.answerKo).every(authored.contains), isTrue);
      }

      final items = WordRelationService.buildQuiz(
        clusters: [thin],
        distractorClusters: all,
        random: Random(2),
      );
      expect(items, isNotEmpty);
      for (final item in items) {
        expect(item.sourceKo, thin.sourceKo);
        expect(item.options, hasLength(4));
        expect(item.options.toSet(), hasLength(4));
        expect(item.options, contains(item.answerKo));
        expect(item.options, isNot(contains(item.sourceKo)));
        expect(
          item.options.where((option) => option != item.answerKo),
          isNot(contains(thin.sourceKo)),
        );
      }
      expect(blocked, contains(thin.sourceKo));
    },
  );
}

const _fixture = '''
{
  "version": 1,
  "clusters": [
    {
      "id": "rel_test_big",
      "sourceKo": "크다",
      "sourceVocabId": "vocab_a1_0116",
      "sourceDe": "groß",
      "sourceEn": "big",
      "level": "A1",
      "synonyms": [
        {"ko": "커다랗다", "de": "sehr groß", "en": "huge"}
      ],
      "antonyms": [
        {"ko": "작다", "de": "klein", "en": "small"}
      ],
      "related": [
        {"ko": "사이즈", "de": "Größe", "en": "size"}
      ],
      "expressions": [
        {
          "ko": "큰일 나다",
          "de": "in Schwierigkeiten geraten",
          "en": "to get into trouble",
          "exampleKo": "열쇠를 두고 와서 큰일 났어요.",
          "exampleDe": "Ich habe den Schlüssel vergessen.",
          "exampleEn": "I left my keys and now I am in trouble."
        }
      ]
    },
    {
      "id": "rel_test_small",
      "sourceKo": "작다",
      "sourceVocabId": "vocab_a1_0117",
      "level": "A1",
      "synonyms": [
        {"ko": "조그맣다", "de": "winzig", "en": "tiny"}
      ],
      "antonyms": [
        {"ko": "크다", "de": "groß", "en": "big"}
      ],
      "related": [
        {"ko": "조금", "de": "ein bisschen", "en": "a little"}
      ],
      "expressions": [
        {
          "ko": "작은 가게",
          "de": "ein kleiner Laden",
          "en": "a small shop",
          "exampleKo": "집 앞에 작은 가게가 있어요.",
          "exampleDe": "Vor dem Haus gibt es einen kleinen Laden.",
          "exampleEn": "There is a small shop in front of the house."
        }
      ]
    },
    {
      "id": "rel_test_hot",
      "sourceKo": "덥다",
      "sourceVocabId": "vocab_a2_0059",
      "level": "A2",
      "synonyms": [
        {"ko": "뜨겁다", "de": "heiß", "en": "hot"}
      ],
      "antonyms": [
        {"ko": "춥다", "de": "kalt", "en": "cold"}
      ],
      "related": [
        {"ko": "여름", "de": "Sommer", "en": "summer"}
      ],
      "expressions": [
        {
          "ko": "오늘 너무 더워요",
          "de": "Heute ist es sehr heiß",
          "en": "It is very hot today",
          "exampleKo": "창문을 열어도 오늘 너무 더워요.",
          "exampleDe": "Selbst mit offenem Fenster ist es heute sehr heiß.",
          "exampleEn": "Even with the window open, it is very hot today."
        }
      ]
    },
    {
      "id": "rel_test_cold",
      "sourceKo": "춥다",
      "sourceVocabId": "vocab_a2_0060",
      "level": "A2",
      "synonyms": [
        {"ko": "차갑다", "de": "kühl", "en": "chilly"}
      ],
      "antonyms": [
        {"ko": "덥다", "de": "heiß", "en": "hot"}
      ],
      "related": [
        {"ko": "겨울", "de": "Winter", "en": "winter"}
      ],
      "expressions": [
        {
          "ko": "밖에 추워요",
          "de": "Draußen ist es kalt",
          "en": "It is cold outside",
          "exampleKo": "코트 입어요. 밖에 추워요.",
          "exampleDe": "Zieh einen Mantel an. Draußen ist es kalt.",
          "exampleEn": "Put on a coat. It is cold outside."
        }
      ]
    }
  ]
}
''';
