import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/book_page.dart';
import 'package:ko_lernen_app/screens/wordbook_search_screen.dart';
import 'package:ko_lernen_app/services/course_activity_scope.dart';
import 'package:ko_lernen_app/services/custom_pack_service.dart';
import 'package:ko_lernen_app/services/data_loader.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await DataLoader.loadVocab();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Storage.resetForTesting();
    await Storage.init();
    final units = await CourseActivityScope.loadWords();
    for (final unit in ['L09.U08', 'L12.U10']) {
      final word = units[unit]!.singleWhere((word) => word.korean == '관객');
      await CustomPackService.quickAdd(
        defaultPackName: 'Words',
        word: ExtractedWord.manual(
          korean: word.korean,
          translationDe: word.german,
          translationEn: word.english,
          sourceUnitId: unit,
        ),
      );
    }
  });

  for (final (language, visitor, audience) in [
    ('en', 'exhibition visitor', 'audience'),
    ('de', 'Besucherin oder Besucher einer Ausstellung', 'Filmpublikum'),
  ]) {
    testWidgets('finds both workbook meanings of 관객 in $language', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: Locale(language),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: const WordbookSearchScreen(),
        ),
      );
      await tester.pumpAndSettle();
      final query = find.byType(TextField);
      await tester.enterText(query, '관객');
      await tester.pumpAndSettle();
      expect(find.text(visitor), findsOneWidget);
      expect(find.text(audience), findsOneWidget);
      for (final (wanted, other) in [
        (visitor, audience),
        (audience, visitor),
      ]) {
        await tester.enterText(query, wanted);
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(ListView),
            matching: find.text(wanted),
          ),
          findsOneWidget,
        );
        expect(find.text('관객'), findsOneWidget);
        expect(find.text(other), findsNothing);
      }
    });
  }
}
