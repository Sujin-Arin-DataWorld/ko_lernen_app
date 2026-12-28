import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/services/pronunciation_recorder.dart';
import 'package:ko_lernen_app/widgets/course_study_exercise.dart';

class _Recorder implements PronunciationRecorder {
  final stream = StreamController<Uint8List>.broadcast(sync: true);
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<Stream<Uint8List>> startPcm16Stream() async => stream.stream;
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() => stream.close();
}

void main() {
  final data = jsonDecode(
    File(CourseStudyCatalog.assetPath).readAsStringSync(),
  );
  final exercises = {
    for (final level in data['levels'])
      for (final row in level['gate']['items'])
        row['id']: CourseStudyItem.fromJson(row),
    for (final level in data['levels'])
      for (final unit in level['units'])
        for (final row in unit['objectivePractice'] ?? [])
          if (row['responseMode'] == 'recorded')
            row['id']: CourseStudyItem.fromJson(row),
  };
  for (final lang in ['de', 'en']) {
    testWidgets('$lang identifies each L06.G02 speaker during playback', (
      tester,
    ) async {
      final t = await AppL10n.delegate.load(Locale(lang));
      final item = exercises['L06.G02']!;
      late Completer<bool> utterance;
      final heard = <CourseStudyAudio>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CourseStudyExercise(
                item: item,
                onNext: () {},
                onRecord: (_) async => true,
                speak: (line, _) {
                  heard.add(line);
                  utterance = Completer<bool>();
                  return utterance.future;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(t.courseStudySpeaker), findsOneWidget);
      expect(find.text('안내 직원'), findsOneWidget);
      await tester.tap(find.text(t.btnHoeren));
      await tester.pump();
      for (final speaker in ['안내 직원', '소피', '현우']) {
        expect(heard.last.speaker, speaker);
        final cue = tester.getSemantics(find.bySemanticsLabel(speaker));
        expect(cue.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
        expect(find.text(heard.last.textKo), findsNothing);
        utterance.complete(true);
        await tester.pump();
        await tester.pump(Duration(milliseconds: heard.last.pauseMs));
        await tester.pump();
      }
      expect(heard.map((line) => line.voice), ['male', 'female', 'male']);
      expect(find.text(t.phaseTaskRecord), findsOneWidget);
    });
    for (final id in [
      'L03.G01',
      'L06.G02',
      'L07.G03',
      'L09.G01',
      'L11.G03',
      'L12.G02',
      'L04.U02.depth.invite-two-turns',
      'L04.U06.depth.lost-bag-two-turns',
      'L12.U04.depth.ranking-hearing',
      'L12.U07.depth.poll-editor',
      'L10.U06.transfer-extension.concert-camera-policy',
      'L11.U09.transfer-extension.hold-audio',
      'L11.U09.transfer-extension.play-approved-excerpt',
      'L12.U04.transfer-extension.location-shoot-briefing',
    ]) {
      testWidgets(
        '$lang $id requires heard input and a recorded reply per turn',
        (tester) async {
          final t = await AppL10n.delegate.load(Locale(lang));
          final item = exercises[id]!;
          late _Recorder recorder;
          final heard = <String>[];
          final outcomes = <String>[];
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(lang),
              supportedLocales: AppL10n.supportedLocales,
              localizationsDelegates: AppL10n.localizationsDelegates,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CourseStudyExercise(
                    item: item,
                    onNext: () {},
                    createRecorder: () => recorder = _Recorder(),
                    onRecord: (outcome) async {
                      outcomes.add(outcome.name);
                      return true;
                    },
                    speak: (line, _) async {
                      heard.add(line.textKo);
                      return true;
                    },
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          Future<void> tap(String label) async {
            final button = find.text(label);
            await tester.ensureVisible(button);
            await tester.tap(button);
            await tester.pumpAndSettle(const Duration(milliseconds: 600));
          }

          final turns = item.partnerAudio.length + (item.learnerOpens ? 1 : 0);
          if (id == 'L04.U06.depth.lost-bag-two-turns' ||
              id == 'L12.U04.depth.ranking-hearing') {
            expect(turns, 2);
            expect(
              item.partnerAudio.last.textKo,
              isNot(item.partnerAudio.first.textKo),
            );
          }
          for (var turn = 0; turn < (turns == 0 ? 1 : turns); turn++) {
            expect(find.byType(TextField), findsNothing);
            final advance = turn + 1 < turns ? t.btnNext : t.courseStudyCompare;
            await tester.ensureVisible(find.text(advance));
            expect(
              tester
                  .getSemantics(find.bySemanticsLabel(advance))
                  .getSemanticsData()
                  .flagsCollection
                  .isEnabled,
              ui.Tristate.isFalse,
            );
            final next = item.learnerOpens ? turn - 1 : turn;
            if (next >= 0) {
              final stimuli = item.partnerAudio.isEmpty
                  ? item.audio
                  : [item.partnerAudio[next]];
              for (final line in stimuli) {
                expect(find.text(line.textKo), findsNothing);
              }
              final before = heard.length;
              await tap(t.btnHoeren);
              expect(heard.skip(before), stimuli.map((line) => line.textKo));
            }
            await tap(t.phaseTaskRecord);
            recorder.stream.add(Uint8List.fromList([0, 3, 0, 4]));
            await tester.pump();
            await tap(t.phaseTaskStop);
            await tester.pump(const Duration(milliseconds: 100));
            await tester.pump();
            await tester.ensureVisible(find.text(advance));
            expect(
              tester
                  .getSemantics(find.bySemanticsLabel(advance))
                  .getSemanticsData()
                  .flagsCollection
                  .isEnabled,
              ui.Tristate.isTrue,
              reason: 'Captured reply for $id turn $turn',
            );
            await tap(advance);
          }
          if (id == 'L03.G01') {
            expect(heard, ['주문하시겠어요?', '뭐 드릴까요?']);
            expect(turns, 2);
          }
          expect(find.text(item.modelKo), findsOneWidget);
          expect(
            find.text('• ${item.criteriaFor(lang).first}'),
            findsOneWidget,
          );
          expect(outcomes, isEmpty);
          await tap(t.courseStudySelfChecked);
          expect(outcomes, ['selfChecked']);
        },
      );
    }
  }
  for (final (amount, correct) in [
    ('2500원', true),
    ('2.500원', true),
    ('2,500 원', true),
    ('2 500원', true),
    ('2 500 원', true),
    ('2.50원', false),
    ('25.000원', false),
  ]) {
    testWidgets('price dictation grades $amount as $correct', (tester) async {
      final t = await AppL10n.delegate.load(const Locale('de'));
      String? grade;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: CourseStudyExercise(
                item: exercises['L01.G02']!,
                onNext: () {},
                speak: (_, _) async => true,
                onRecord: (outcome) async {
                  grade = outcome.name;
                  return true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.btnHoeren));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), amount);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(t.btnSubmit));
      await tester.tap(find.text(t.btnSubmit));
      await tester.pumpAndSettle();
      expect(grade, correct ? 'correct' : 'incorrect');
    });
  }
}
