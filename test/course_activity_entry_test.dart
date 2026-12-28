import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/onboarding_v2/first_run_runtime.dart';
import 'package:ko_lernen_app/main.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/models/word_relation.dart';
import 'package:ko_lernen_app/services/word_relation_service.dart';
import 'package:ko_lernen_app/screens/grammar_screen.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:ko_lernen_app/services/review_deck_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/widgets/course_activity_entry.dart';
import 'package:ko_lernen_app/widgets/course_reference_activity.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/sori_speech_stubs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => stubSoriSpeech());
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Storage.resetForTesting();
    await Storage.init();
  });

  testWidgets(
    'the real router keeps every default activity scoped and explicit free and item links reachable',
    (tester) async {
      await tester.pumpWidget(
        KoLernenApp(
          splashDisplayDuration: Duration.zero,
          firstRunCoordinator: FirstRunRuntime.createCoordinator(),
        ),
      );
      await tester.pump();
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      final context = tester.element(find.byType(Navigator));
      Widget destination(String route, [Object? arguments]) {
        final page =
            app.onGenerateRoute!(
                  RouteSettings(name: route, arguments: arguments),
                )!
                as MaterialPageRoute;
        return page.builder(context);
      }

      for (final route in courseActivityRoutes) {
        expect(destination(route), isA<CourseActivityEntry>(), reason: route);
        expect(
          destination(route, CourseActivityMode.guided),
          isA<CourseActivityEntry>(),
        );
        expect(
          destination(route, CourseActivityMode.free),
          isNot(isA<CourseActivityEntry>()),
        );
      }
      final card = destination('/grammar', {
        'grammarId': 'grammar_a2_ability',
      }) as GrammarScreen;
      expect(card.initialGrammarId, 'grammar_a2_ability');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  test(
    'a placement or free-browse level alone never supplies new daily words',
    () async {
      expect(await ReviewDeckService.workbookTodayWords(), isEmpty);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'kl_course_study_progress_v1_local',
        jsonEncode({
          'version': 1,
          'storyCompleted': true,
          'units': {
            'L00.U01': {
              'introduced': true,
              'finished': false,
              'answers': {},
              'reviewError': false,
            },
          },
          'gates': {},
        }),
      );
      final selection = await ReviewDeckService.workbookTodayWords();
      expect(selection.map((w) => w.korean), ['아이']);
      expect(selection.single.translationFor('de'), 'Kind');
    },
  );

  test(
    'guided relations preserve the workbook sense and attested phrases',
    () async {
      final catalog = await CourseStudyCatalog.load();
      final vocabulary = await CourseActivityScope.loadWords();
      final canonical = await WordRelationService.load();
      for (final (unitId, ko) in [
        ('L01.U01', '학생'),
        ('L01.U10', '천천히'),
        ('L02.U01', '친구'),
        ('L04.U03', '조용하다'),
        ('L05.U03', '내일'),
        ('L09.U10', '결제하다'),
      ]) {
        final unit = catalog.unit(unitId)!;
        final words = vocabulary[unitId]!;
        final source = canonical.singleWhere((c) => c.sourceKo == ko);
        final match = courseWordExpressions(
          unit,
          words,
          canonical: canonical,
        ).singleWhere((c) => c.sourceKo == ko);
        expect(match.sourceVocabId, '$unitId.$ko');
        expect(match.synonyms, source.synonyms);
        expect(match.antonyms, source.antonyms);
        expect(match.related, source.related);
        final original = courseWordExpressions(
          unit,
          words,
        ).where((c) => c.sourceKo == ko).singleOrNull;
        final attested = original?.expressions ?? const <WordExpression>[];
        expect(
          match.expressions.map((e) => (e.ko, e.de, e.en)),
          attested.map((e) => (e.ko, e.de, e.en)),
        );
        final otherSense = WordRelationCluster(
          id: source.id,
          sourceKo: ko,
          sourceVocabId: source.sourceVocabId,
          level: source.level,
          sourceDe: 'andere Bedeutung',
          sourceEn: 'different meaning',
          synonyms: const [
            WordNeighbor(
              ko: '다른 뜻',
              de: 'andere Bedeutung',
              en: 'different sense',
            ),
          ],
        );
        final rejected = courseWordExpressions(
          unit,
          words,
          canonical: [otherSense],
        ).where((c) => c.sourceKo == ko).singleOrNull;
        if (original == null) {
          expect(rejected, isNull);
        } else {
          expect(rejected, isNotNull);
          expect(rejected!.synonyms, isEmpty);
          expect(
            rejected.expressions.map((e) => (e.ko, e.de, e.en)),
            attested.map((e) => (e.ko, e.de, e.en)),
          );
        }
      }
    },
  );

  test('expression practice opens the same bilingual sentences that the learner read', () async {
    final catalog = await CourseStudyCatalog.load();
    final vocabulary = await CourseActivityScope.loadWords();
    final unit = catalog.unit('L01.U01')!;
    final clusters = courseWordExpressions(unit, vocabulary[unit.id]!);
    expect(clusters, isNotEmpty);
    for (final cluster in clusters) {
      expect(
        vocabulary[unit.id]!.any((word) => word.id == cluster.sourceVocabId),
        isTrue,
      );
      for (final expression in cluster.expressions) {
        final example = unit.wordExamples[cluster.sourceKo]!;
        final isTaughtPhrase =
            example['phrase'] == expression.ko &&
            example['phraseDe'] == expression.de &&
            example['phraseEn'] == expression.en;
        final isSentenceGame = unit.sentenceGame.any(
          (s) =>
              s.targetKo == expression.ko &&
              s.promptDe == expression.de &&
              s.promptEn == expression.en,
        );
        expect(isTaughtPhrase || isSentenceGame, isTrue);
      }
    }
  });
}
