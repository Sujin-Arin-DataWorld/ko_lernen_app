import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/onboarding_v2/first_run_runtime.dart';
import 'package:ko_lernen_app/main.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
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
