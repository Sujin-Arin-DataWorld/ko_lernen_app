import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/course_objective_practice.dart';
import 'package:ko_lernen_app/widgets/course_study_exercise.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = CourseStudyCatalog.fromJson(
    jsonDecode(File(CourseStudyCatalog.assetPath).readAsStringSync()),
    jsonDecode(
      File(CourseStudyCatalog.storyPath).readAsStringSync(),
    )['introduction'],
  );
  final item = catalog
      .unit('L09.U07')!
      .objectivePractice
      .singleWhere((item) => item.id == 'L09.U07.extension.film-edit');

  test(
    'the film exercise has a packaged scene card and a text description',
    () async {
      final asset = item.sourceImage!;
      final bytes = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(
        Uint8List.sublistView(bytes),
      );
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(0));
      expect(frame.image.height, greaterThan(0));
      frame.image.dispose();
      codec.dispose();
      expect(item.sourceKo, isNotEmpty);
    },
  );

  for (final (language, scale) in [
    ('de', 1.0),
    ('en', 1.0),
    ('de', 2.0),
    ('en', 2.0),
  ]) {
    testWidgets(
      '$language at scale $scale shows the film card and its description before the answer',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            locale: Locale(language),
            supportedLocales: AppL10n.supportedLocales,
            localizationsDelegates: AppL10n.localizationsDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: CourseObjectivePractice(
                  unit: catalog.unit('L09.U07')!,
                  speak: (_, _) async => true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ExpansionTile));
        await tester.pumpAndSettle();
        final link = find.byKey(ValueKey(item.id));
        await tester.ensureVisible(link);
        await tester.tap(link);
        await tester.pumpAndSettle();
        final image = find.byWidgetPredicate(
          (widget) =>
              widget is Image && widget.image == AssetImage(item.sourceImage!),
        );
        expect(image, findsOneWidget);
        expect(tester.widget<Image>(image).excludeFromSemantics, isTrue);
        expect(tester.getSize(image).width, lessThanOrEqualTo(320));
        expect(find.text(item.sourceKo), findsOneWidget);
        expect(find.text(item.prompt.pick(language)), findsOneWidget);
        expect(find.text(item.modelKo), findsNothing);
        expect(find.byType(CourseStudyAudioButtons), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
