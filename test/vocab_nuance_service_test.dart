import 'package:flutter_test/flutter_test.dart';

import 'package:ko_lernen_app/models/book_page.dart';
import 'package:ko_lernen_app/models/word_relation.dart';
import 'package:ko_lernen_app/services/vocab_nuance_service.dart';

ExtractedWord _w(String korean, String meaning) =>
    ExtractedWord.manual(korean: korean, translationDe: meaning);

void main() {
  test('clusters synonym pairs from the learner list', () {
    final clusters = VocabNuanceService.clustersFor(<ExtractedWord>[
      _w('시작', 'Anfang'),
      _w('개시', 'Beginn'),
      _w('사과', 'Apfel'),
    ]);

    expect(clusters, isNotEmpty);
    expect(
      clusters.first.words.map((word) => word.korean),
      containsAll(<String>['시작', '개시']),
    );
  });

  test('asks which synonym is more formal and explains with Hanja', () {
    final questions = VocabNuanceService.questionsFor(<ExtractedWord>[
      _w('시작', 'Anfang'),
      _w('개시', 'Beginn'),
    ]);

    final register = questions.firstWhere(
      (question) => question.kind == VocabNuanceQuestionKind.register,
    );
    expect(register.correctKorean, '개시');
    expect(register.explanationDe, contains('開始'));
    expect(register.explanationDe, contains('始作'));
  });

  test(
    'matching notebook glosses and broad Hanja topics do not make synonyms',
    () {
      for (final (a, b) in [
        ('약속', '계약'),
        ('단어', '어휘'),
        ('공간', '방'),
        ('학교', '종이'),
        ('차', '자동차'),
        ('시작하다', '개시'),
      ]) {
        final questions = VocabNuanceService.questionsFor([
          _w(a, 'Tee'),
          _w(b, 'Tee'),
        ]);
        expect(
          questions.where((q) => q.kind != VocabNuanceQuestionKind.hanjaRoot),
          isEmpty,
          reason: '$a / $b',
        );
        expect(
          questions.every(
            (q) => q.options.any((o) => o.korean == q.correctKorean),
          ),
          isTrue,
        );
        if (a == '차') expect(questions, isEmpty);
      }
    },
  );

  test('notebook Hanja answers are absent from prompts in both languages', () {
    final questions = VocabNuanceService.questionsFor([
      _w('시작', 'Anfang (始作)'),
      _w('개시', 'Beginn'),
    ]);
    final pair = questions.singleWhere(
      (q) => q.kind == VocabNuanceQuestionKind.sharedMeaning,
    );
    for (final lang in ['de', 'en']) {
      expect(pair.promptFor(lang), isNot(contains('始作')));
      expect(pair.promptFor(lang), isNot(contains('開始')));
    }
  });

  test('the notebook can ask a real context question without Hanja', () {
    final corpus = [
      WordRelationCluster.fromJson({
        'id': 'little',
        'sourceKo': '좀',
        'sourceDe': 'ein bisschen, bitte',
        'sourceEn': 'a bit, please',
        'synonyms': [
          {
            'ko': '조금',
            'de': 'ein wenig',
            'en': 'a little',
            'quizSenseDe': 'Es geht um eine kleine Menge.',
            'quizDistractorsKo': ['학교', '펜', '물고기'],
            'quizSenseEn': 'You mean a small amount.',
            'nuanceDe': 'Die Mengenangabe bleibt ausdrücklich.',
            'nuanceEn': 'The amount stays explicit.',
          },
        ],
      }),
      const WordRelationCluster(
        id: 'school',
        sourceVocabId: 'school',
        level: 'A1',
        sourceKo: '학교',
        sourceDe: 'Schule',
        sourceEn: 'school',
      ),
    ];
    final pair = [_w('좀', 'ein bisschen'), _w('조금', 'ein wenig')];
    expect(VocabNuanceService.studyClustersFor(pair, corpus), [corpus.first]);
    expect(VocabNuanceService.studyClustersFor([pair.first], corpus), isEmpty);
    expect(
      VocabNuanceService.studyClustersFor([
        pair.first,
        _w('학교', 'Schule'),
      ], corpus),
      isEmpty,
    );
    final notebooks = VocabNuanceService.questionsFor([
      ...pair,
      _w('학교', 'Schule'),
    ], canonical: corpus);
    final q = notebooks.singleWhere(
      (q) => q.kind == VocabNuanceQuestionKind.relation,
    );
    expect(q.correctKorean, '조금');
    expect(q.options.map((o) => o.korean), unorderedEquals(['조금', '학교']));
    expect(q.promptEn, contains('small amount'));
    expect(q.promptDe, contains('kleine Menge'));
    expect(q.promptEn, isNot(contains('조금')));
    expect(VocabNuanceService.questionsFor(pair, canonical: corpus), isEmpty);
    expect(
      VocabNuanceService.questionsFor(
        [_w('좀', 'anderer Sinn'), ...pair.skip(1), _w('학교', 'Schule')],
        canonical: corpus,
      ).where((q) => q.kind == VocabNuanceQuestionKind.relation),
      isEmpty,
    );
  });

  test('asks which word carries a Hanja root', () {
    final questions = VocabNuanceService.questionsFor(<ExtractedWord>[
      _w('학교', 'Schule'),
      _w('친구', 'Freund'),
    ]);

    expect(
      questions.any(
        (question) => question.kind == VocabNuanceQuestionKind.hanjaRoot,
      ),
      isTrue,
    );
  });
}
