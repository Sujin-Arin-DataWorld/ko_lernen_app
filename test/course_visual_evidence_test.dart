import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/course_study_exercise.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = CourseStudyCatalog.fromJson(
    jsonDecode(File(CourseStudyCatalog.assetPath).readAsStringSync()),
    jsonDecode(
      File(CourseStudyCatalog.storyPath).readAsStringSync(),
    )['introduction'],
  );
  final motion = catalog
      .unit('L09.U07')!
      .objectivePractice
      .singleWhere(
        (item) => item.id == 'L09.U07.transfer-practice.silent-genres',
      );

  test('the silent scenes are bundled as a moving visual source', () async {
    final bytes = await rootBundle.load(motion.sourceAnimation!);
    final codec = await ui.instantiateImageCodec(Uint8List.sublistView(bytes));
    expect(codec.frameCount, greaterThan(3));
    codec.dispose();
    expect(motion.sourceKo, contains('III'));
    expect(motion.audio, isEmpty);
    expect(motion.choices[motion.answerIndex!], motion.modelKo);
  });

  Future<void> openMotionExercise(
    WidgetTester tester, {
    bool reduced = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduced,
            textScaler: TextScaler.linear(2.0),
          ),
          child: child!,
        ),
        locale: const Locale('en'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        home: Scaffold(
          body: ListView(
            children: [
              CourseStudyExercise(
                item: motion,
                speak: (_, _) async => true,
                onRecord: (_) async => true,
                onNext: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('silent scenes play on request and can pause, resume and close', (
    tester,
  ) async {
    await openMotionExercise(tester);
    final image = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image == AssetImage(motion.sourceAnimation!),
    );
    expect(image, findsNothing);
    expect(find.text(motion.sourceKo), findsNothing);
    expect(find.text('Read the scene descriptions'), findsOneWidget);

    final watch = find.text('Watch silent scenes');
    await tester.ensureVisible(watch);
    await tester.pump();
    await tester.tap(watch);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(image, findsOneWidget);
    expect(TickerMode.of(tester.element(image)), isTrue);

    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(TickerMode.of(tester.element(image)), isFalse);

    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(TickerMode.of(tester.element(image)), isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(TickerMode.of(tester.element(image)), isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(TickerMode.of(tester.element(image)), isFalse);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(image, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reduced motion gives the equivalent scene description directly',
    (tester) async {
      await openMotionExercise(tester, reduced: true);
      expect(find.text('Watch silent scenes'), findsNothing);
      expect(find.text(motion.sourceKo), findsOneWidget);
      expect(find.text(motion.modelKo), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}
