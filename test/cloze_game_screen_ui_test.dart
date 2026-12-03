import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ko_lernen_app/data/cloze_topic_groups.dart';
import 'package:ko_lernen_app/l10n/cloze_topic_group_localizations.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/screens/cloze_game_screen.dart';
import 'package:ko_lernen_app/services/cloze_loader.dart';
import 'package:ko_lernen_app/services/course_progress_service.dart';
import 'package:ko_lernen_app/services/curriculum_catalog.dart';
import 'package:ko_lernen_app/services/data_loader.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/button.dart';
import 'package:ko_lernen_app/widgets/sori/chip.dart';
import 'package:ko_lernen_app/widgets/sori/cloze_prompt.dart';
import 'package:ko_lernen_app/widgets/sori/home_action.dart';
import 'package:ko_lernen_app/widgets/sori/quiz_choice.dart';
import 'package:ko_lernen_app/widgets/sori/sheet.dart';
import 'package:ko_lernen_app/widgets/sori/speakable.dart';
import 'package:ko_lernen_app/widgets/sori/study_frame.dart';
import 'package:ko_lernen_app/widgets/sori/tokens.dart';
import 'package:ko_lernen_app/widgets/sori/type_scale.dart';

import 'support/sori_speech_stubs.dart';

const _item = ClozeItem(
  level: 'a1',
  sentenceKo: '오늘은 ＿＿＿ 합니다.',
  answer: '공부를',
  fullKo: '오늘은 공부를 합니다.',
  de: 'Heute lerne ich aufmerksam in der Bibliothek.',
  en: 'Today I study carefully in the library.',
  distractors: ['운동을', '요리를', '독서를'],
);

const _nextItem = ClozeItem(
  level: 'a1',
  sentenceKo: '내일은 ＿＿＿ 합니다.',
  answer: '여행을',
  fullKo: '내일은 여행을 합니다.',
  de: 'Morgen reise ich.',
  en: 'Tomorrow I travel.',
  distractors: ['운동을', '요리를', '독서를'],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SoriSpeechStub speechStub;

  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues(const {});
    await Storage.init();
    await ClozeLoader.load();
    await DataLoader.loadVocab();
    // T1 — 첫 문제 표시와 답 공개 모두 SoriSpeech.speak 을 자동 호출한다.
    // 스텁 없이는 이 파일의 기존 탭 테스트들이 실제 TtsService 로 흘러
    // in-flight 키를 잠근다(auto_speech_test_stub_guard_test.dart 의 T3
    // 함정) — 모든 테스트를 보호하려면 파일 단위 setUp 에 걸어야 한다.
    speechStub = stubSoriSpeech();
  });

  for (final locale in const [Locale('de'), Locale('en')]) {
    testWidgets('a workbook meaning scrolls with the question and its choices '
        'in ${locale.languageCode}', (tester) async {
      _configureView(tester, const Size(320, 640));
      await tester.pumpWidget(
        _host(
          locale: locale,
          textScale: 2,
          child: const ClozeGameScreen(
            items: [_item],
            courseSentencePractice: true,
          ),
        ),
      );
      await _pumpUntilVisible(tester, find.byType(ClozePromptCard));
      final meaning = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            w.textSpan?.toPlainText() == _item.meaning(locale.languageCode),
      );
      final choice = find.text(_item.answer);
      expect(
        Scrollable.of(tester.element(meaning)),
        same(Scrollable.of(tester.element(choice))),
      );
      await tester.ensureVisible(meaning);
      expect(meaning.hitTestable(), findsOneWidget);
      await tester.ensureVisible(choice);
      expect(choice.hitTestable(), findsOneWidget);
    });

    for (final viewport in const <({Size size, double textScale})>[
      (size: Size(320, 640), textScale: 2),
      (size: Size(360, 400), textScale: 1),
      (size: Size(390, 844), textScale: 1.3),
      (size: Size(720, 1024), textScale: 1.3),
      (size: Size(1280, 900), textScale: 1.3),
    ]) {
      testWidgets('cloze prompt keeps shared hierarchy and complete actions in '
          '${locale.languageCode} @ '
          '${viewport.size.width.toInt()}x${viewport.size.height.toInt()} '
          '×${viewport.textScale}', (tester) async {
        _configureView(tester, viewport.size);

        await tester.pumpWidget(
          _host(
            locale: locale,
            textScale: viewport.textScale,
            child: const ClozeGameScreen(items: [_item]),
          ),
        );
        await _pumpUntilVisible(tester, find.byType(ClozePromptCard));

        final koreanFinder = find.byWidgetPredicate(
          (widget) =>
              widget is Text && widget.semanticsLabel == _item.sentenceKo,
        );
        final translation = _item.meaning(locale.languageCode);
        final translationFinder = find.byWidgetPredicate(
          (widget) =>
              widget is Text && widget.textSpan?.toPlainText() == translation,
        );
        final korean = tester.widget<Text>(koreanFinder);
        final koreanSpan = korean.textSpan! as TextSpan;
        final koreanStyle = (koreanSpan.children!.first as TextSpan).style!;
        final translationText = tester.widget<Text>(translationFinder);
        final translationSpan = translationText.textSpan! as TextSpan;
        final translationStyle =
            (translationSpan.children!.first as TextSpan).style!;
        final type = SoriTextTheme.of(tester.element(koreanFinder));

        expect(korean.maxLines, isNull);
        expect(korean.overflow, isNull);
        expect(koreanStyle.fontSize, type.koDisplay.fontSize);
        expect(koreanStyle.fontWeight, type.koDisplay.fontWeight);
        expect(translationText.maxLines, isNull);
        expect(translationText.overflow, isNull);
        expect(translationStyle.fontSize, type.gloss.fontSize);
        expect(translationStyle.fontWeight, type.gloss.fontWeight);

        expect(find.byType(SoriHomeAction), findsOneWidget);
        // §B2(2026-09-03): the frame-owned close action uses close_rounded.
        expect(find.byIcon(Icons.close_rounded), findsOneWidget);
        // Fable R1 스포일러 정정(2026-09-05): 이 화면은 아직 답을 고르지
        // 않은 초기 상태다 — item.fullKo(정답이 채워진 문장) 재생 버튼인
        // 인디케이터가 여기서 보이면 탭 한 번으로 스포일러가 된다. §A3의
        // 인디케이터 배선 자체(위치·48dp·시맨틱스)는 아래 "공개 후" 케이스가
        // 검증한다.
        expect(find.byKey(const Key('cloze-prompt-speak')), findsNothing);

        for (final option in [_item.answer, ..._item.distractors]) {
          final choice = find.widgetWithText(QuizChoice, option);
          expect(choice, findsOneWidget);
          expect(tester.getSize(choice).height, greaterThanOrEqualTo(48));
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('cloze level filter has a visible name and 48dp controls in '
        '${locale.languageCode} at 200% text', (tester) async {
      final semantics = tester.ensureSemantics();
      _configureView(tester, const Size(320, 640));

      await tester.pumpWidget(
        _host(locale: locale, textScale: 2, child: const ClozeGameScreen()),
      );

      final t = AppL10n.of(tester.element(find.byType(ClozeGameScreen)));
      final levelName = t.clozeLevelLabel;
      await _pumpUntilVisible(tester, find.byIcon(Icons.tune_rounded));
      expect(find.bySemanticsLabel(levelName), findsOneWidget);
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();

      for (final entry in [
        ('', t.clozeLevelAll),
        ('a1', 'A1'),
        ('a2', 'A2'),
        ('b1', 'B1'),
        ('b2', 'B2'),
        ('c1', 'C1'),
        ('c2', 'C2'),
      ]) {
        final chip = find.byKey(ValueKey('sori-level-sheet-${entry.$1}'));
        final label = tester.widget<SoriChip>(chip).label;
        final text = find.descendant(of: chip, matching: find.text(label));
        expect(chip, findsOneWidget);
        expect(label, startsWith('${entry.$2} · '));
        expect(tester.getSize(chip).height, greaterThanOrEqualTo(48));
        expect(tester.widget<Text>(text).maxLines, isNull);
        expect(tester.widget<Text>(text).overflow, isNull);
      }
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('cloze group sheet localizes all choices and disables zero '
        'counts in ${locale.languageCode} at 200% text', (tester) async {
      final semantics = tester.ensureSemantics();
      _configureView(tester, const Size(320, 640));
      final items = await ClozeLoader.load();
      final zeroCase = _firstLevelWithZeroGroup(items);
      await Storage.setBrowseLevelCode(zeroCase.level);

      await tester.pumpWidget(
        _host(locale: locale, textScale: 2, child: const ClozeGameScreen()),
      );
      await _pumpUntilVisible(
        tester,
        find.byKey(const Key('cloze-group-filter')),
      );

      final t = AppL10n.of(tester.element(find.byType(ClozeGameScreen)));
      final levelItems = ClozeLoader.filter(items, zeroCase.level);
      final counts = ClozeTopicGroups.countsForLevel(
        items,
        level: zeroCase.level,
      );
      final groupFilter = find.byKey(const Key('cloze-group-filter'));
      final groupFilterData = tester
          .getSemantics(groupFilter)
          .getSemanticsData();
      expect(groupFilterData.label, contains(t.clozeGroupAll));
      expect(groupFilterData.label, contains('${levelItems.length}'));
      expect(groupFilterData.hasAction(ui.SemanticsAction.tap), isTrue);
      expect(tester.getSize(groupFilter).height, greaterThanOrEqualTo(48));

      await tester.tap(groupFilter);
      await tester.pumpAndSettle();
      expect(find.byType(SoriSheetShell), findsOneWidget);

      for (final group in ClozeTopicGroups.ordered) {
        final choice = find.byKey(ValueKey('cloze-group-sheet-${group.name}'));
        final label = group.localizedLabel(t);
        final description = group.localizedDescription(t);
        expect(choice, findsOneWidget);
        expect(
          find.descendant(of: choice, matching: find.text(label)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: choice, matching: find.text(description)),
          findsOneWidget,
        );
        expect(tester.getSize(choice).height, greaterThanOrEqualTo(48));
        final data = tester.getSemantics(choice).getSemanticsData();
        expect(data.label, contains('${counts[group]}'));
        expect(
          data.hasAction(ui.SemanticsAction.tap),
          counts[group] != 0,
          reason: '${locale.languageCode}: $group',
        );
      }
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('selecting a group resets an in-progress queue and score', (
    tester,
  ) async {
    _configureView(tester, const Size(390, 844));
    final items = await ClozeLoader.load();
    final transition = _firstNonzeroToZeroTransition(items);
    await Storage.setBrowseLevelCode(transition.sourceLevel);
    CourseProgressService.shared.resetForTesting();
    await tester.runAsync(CurriculumCatalog.load);

    await tester.pumpWidget(
      _host(
        locale: const Locale('en'),
        textScale: 1,
        child: const ClozeGameScreen(),
      ),
    );
    await _pumpUntilVisible(tester, find.byType(ClozePromptCard));
    final t = AppL10n.of(tester.element(find.byType(ClozeGameScreen)));
    final first = tester.widget<ClozePromptCard>(find.byType(ClozePromptCard));

    await tester.tap(find.widgetWithText(QuizChoice, first.item.answer));
    for (var attempt = 0; attempt < 40; attempt++) {
      await tester.pump(const Duration(milliseconds: 100));
      final frames = find.byType(SoriStudyFrame).evaluate();
      if (frames.length == 1 &&
          (tester.widget<SoriStudyFrame>(find.byType(SoriStudyFrame)).eyebrow ??
                  '')
              .startsWith('2 / ')) {
        break;
      }
    }
    expect(
      tester.widget<SoriStudyFrame>(find.byType(SoriStudyFrame)).eyebrow,
      startsWith('2 / '),
    );
    final snapshot = await CourseProgressService.shared.readForDisplay();
    final evidence = snapshot!.evidence
        .where((entry) => entry.contentId == first.item.id)
        .toList();
    expect(evidence, isNotEmpty);
    expect(evidence.every((entry) => entry.isCorrect), isTrue);

    await tester.tap(find.byKey(const Key('cloze-group-filter')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('cloze-group-sheet-${transition.group.name}')),
    );
    await tester.pumpAndSettle();

    final groupCount = ClozeTopicGroups.countsForLevel(
      items,
      level: transition.sourceLevel,
    )[transition.group]!;
    final roundLength = groupCount > 10 ? 10 : groupCount;
    final eyebrow = tester
        .widget<SoriStudyFrame>(find.byType(SoriStudyFrame))
        .eyebrow;
    expect(eyebrow, startsWith('1 / $roundLength'));
    expect(eyebrow, contains(t.quizScore(0, roundLength)));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'level changes keep an empty group selected and offer safe recovery',
    (tester) async {
      _configureView(tester, const Size(390, 844));
      final items = await ClozeLoader.load();
      final transition = _firstNonzeroToZeroTransition(items);
      await Storage.setBrowseLevelCode(transition.sourceLevel);
      const srsSentinel = '{"sentinel":"keep"}';
      await Storage.setSrsRawJson(srsSentinel);

      await tester.pumpWidget(
        _host(
          locale: const Locale('de'),
          textScale: 1,
          child: const ClozeGameScreen(),
        ),
      );
      await _pumpUntilVisible(
        tester,
        find.byKey(const Key('cloze-group-filter')),
      );
      final t = AppL10n.of(tester.element(find.byType(ClozeGameScreen)));

      await tester.tap(find.byKey(const Key('cloze-group-filter')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ValueKey('cloze-group-sheet-${transition.group.name}')),
      );
      await tester.pumpAndSettle();

      final prompt = tester.widget<ClozePromptCard>(
        find.byType(ClozePromptCard),
      );
      expect(
        ClozeTopicGroups.groupForTopic(prompt.item.topic),
        transition.group,
      );
      expect(Storage.srsRawJson, srsSentinel);

      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(ValueKey('sori-level-sheet-${transition.targetLevel}')),
      );
      await tester.pumpAndSettle();

      final groupData = tester
          .getSemantics(find.byKey(const Key('cloze-group-filter')))
          .getSemanticsData();
      expect(groupData.label, contains(transition.group.localizedLabel(t)));
      expect(groupData.label, contains('0'));
      expect(find.text(t.clozeGroupEmptyBody), findsOneWidget);
      expect(_buttonWithLabel(t.clozeGroupAll), findsOneWidget);
      expect(_buttonWithLabel(t.clozeGroupChooseAnother), findsOneWidget);
      expect(Storage.srsRawJson, srsSentinel);

      await tester.tap(_buttonWithLabel(t.clozeGroupAll));
      await tester.pumpAndSettle();
      expect(find.byType(ClozePromptCard), findsOneWidget);
      expect(
        tester
            .getSemantics(find.byKey(const Key('cloze-group-filter')))
            .getSemanticsData()
            .label,
        contains(t.clozeGroupAll),
      );
      expect(Storage.srsRawJson, srsSentinel);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a retry keeps first-attempt scoring and still reaches result', (
    tester,
  ) async {
    _configureView(tester, const Size(390, 844));

    await tester.pumpWidget(
      _host(
        locale: const Locale('de'),
        textScale: 1,
        child: const ClozeGameScreen(items: [_item]),
      ),
    );
    await _pumpUntilVisible(tester, find.byType(ClozePromptCard));
    final t = AppL10n.of(tester.element(find.byType(ClozeGameScreen)));

    final wrongSentence = find.byWidgetPredicate(
      (widget) => widget is Text && widget.semanticsLabel == '오늘은 운동을 합니다.',
    );
    final blankSentence = find.byWidgetPredicate(
      (widget) => widget is Text && widget.semanticsLabel == _item.sentenceKo,
    );
    final correctSentence = find.byWidgetPredicate(
      (widget) => widget is Text && widget.semanticsLabel == _item.fullKo,
    );

    await tester.tap(find.text(_item.distractors.first));
    await tester.pump();
    expect(wrongSentence, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(blankSentence, findsOneWidget);

    await tester.tap(find.text(_item.answer));
    await tester.pump();
    expect(correctSentence, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1100));
    await _pumpUntilVisible(tester, find.text(t.quizResultTitle));

    expect(find.text(t.quizScore(0, 1)), findsOneWidget);
    expect(find.text(t.quizAgain), findsOneWidget);
    expect(find.text(t.btnClose), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reveals the completed sentence via one auto-speak on correct pick',
    (tester) async {
      _configureView(tester, const Size(390, 844));

      await tester.pumpWidget(
        _host(
          locale: const Locale('de'),
          textScale: 1,
          child: const ClozeGameScreen(items: [_item]),
        ),
      );
      await _pumpUntilVisible(tester, find.byType(ClozePromptCard));
      expect(speechStub.spoken, [_item.fullKo], reason: '첫 문제는 표시 즉시 읽어야 한다');

      await tester.tap(find.text(_item.answer));
      await tester.pump();
      expect(speechStub.spoken, [
        _item.fullKo,
        _item.fullKo,
      ], reason: '답 공개 직후에도 완성 문장을 다시 읽어야 한다');
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 1100));
    },
  );

  testWidgets(
    'reveals the completed sentence via one auto-speak on a wrong pick too',
    (tester) async {
      _configureView(tester, const Size(390, 844));

      await tester.pumpWidget(
        _host(
          locale: const Locale('de'),
          textScale: 1,
          child: const ClozeGameScreen(items: [_item]),
        ),
      );
      await _pumpUntilVisible(tester, find.byType(ClozePromptCard));

      await tester.tap(find.text(_item.distractors.first));
      await tester.pump();
      expect(speechStub.spoken, [
        _item.fullKo,
        _item.fullKo,
      ], reason: '오답이어도 완성 문장을 다시 읽어야 한다');
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 700));
    },
  );

  testWidgets('waits for feedback speech before advancing to the next prompt', (
    tester,
  ) async {
    _configureView(tester, const Size(390, 844));

    await tester.pumpWidget(
      _host(
        locale: const Locale('de'),
        textScale: 1,
        child: const ClozeGameScreen(items: [_item, _nextItem]),
      ),
    );
    await _pumpUntilVisible(tester, find.byType(ClozePromptCard));
    final item = tester
        .widget<ClozePromptCard>(find.byType(ClozePromptCard))
        .item;
    final feedbackSpeech = Completer<bool>();
    SoriSpeech.speakImpl = (text, voice) {
      speechStub.spoken.add(text);
      return feedbackSpeech.future;
    };

    await tester.tap(find.text(item.answer));
    await tester.pump(const Duration(seconds: 2));

    expect(
      tester.widget<SoriStudyFrame>(find.byType(SoriStudyFrame)).eyebrow,
      startsWith('1 / 2'),
      reason: '정답 피드백 음성이 끝나기 전에는 다음 문제로 넘어가면 안 된다',
    );

    feedbackSpeech.complete(true);
    await tester.pump();

    expect(
      tester.widget<SoriStudyFrame>(find.byType(SoriStudyFrame)).eyebrow,
      startsWith('2 / 2'),
    );
    expect(tester.takeException(), isNull);
  });

  // 답은 처음부터 자동 재생하지만, 카드의 수동 재생 컨트롤은 답 공개 후에만
  // 보여야 한다. 이 컨트롤이 먼저 보이면 사용자가 정답 단어를 읽으며
  // 발음을 확인하게 되어 듣기 문제의 의도가 흐려진다.
  testWidgets(
    'before reveal: auto-speaks but keeps the manual speech control hidden',
    (tester) async {
      _configureView(tester, const Size(390, 844));

      await tester.pumpWidget(
        _host(
          locale: const Locale('de'),
          textScale: 1,
          child: const ClozeGameScreen(items: [_item]),
        ),
      );
      await _pumpUntilVisible(tester, find.byType(ClozePromptCard));

      expect(
        find.byKey(const Key('cloze-prompt-speak')),
        findsNothing,
        reason: '공개 전엔 인디케이터가 아예 렌더되면 안 된다',
      );
      expect(speechStub.spoken, [_item.fullKo]);

      await tester.tap(find.byType(ClozePromptCard));
      await tester.pump();

      expect(speechStub.spoken, [
        _item.fullKo,
      ], reason: '공개 전 카드 탭은 자동 재생에 추가 발화를 만들면 안 된다');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'after reveal: shows the indicator, auto-speaks once, and tapping the '
    'card speaks once more',
    (tester) async {
      _configureView(tester, const Size(390, 844));

      await tester.pumpWidget(
        _host(
          locale: const Locale('de'),
          textScale: 1,
          child: const ClozeGameScreen(items: [_item]),
        ),
      );
      await _pumpUntilVisible(tester, find.byType(ClozePromptCard));

      // 오답을 골라 공개한다 — 오답은 700ms 뒤 되돌아올 뿐 다음 문제로
      // 넘어가지 않으니(재시도 허용), 공개 상태에서 탭을 검증할 시간이 넉넉하다.
      await tester.tap(find.text(_item.distractors.first));
      await tester.pump();

      expect(
        find.byKey(const Key('cloze-prompt-speak')),
        findsOneWidget,
        reason: '공개 후엔 인디케이터가 보여야 한다',
      );
      expect(speechStub.spoken, [
        _item.fullKo,
        _item.fullKo,
      ], reason: '첫 문제와 답 공개 시 각각 자동 재생한다');

      await tester.tap(find.byType(ClozePromptCard));
      await tester.pump();

      expect(speechStub.spoken, [
        _item.fullKo,
        _item.fullKo,
        _item.fullKo,
      ], reason: '공개 후엔 카드를 탭하면 완성 문장을 다시 들을 수 있어야 한다');
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(milliseconds: 700));
    },
  );
}

({String level, ClozeTopicGroupId group}) _firstLevelWithZeroGroup(
  List<ClozeItem> items,
) {
  for (final level in const ['a1', 'a2', 'b1', 'b2', 'c1', 'c2']) {
    final counts = ClozeTopicGroups.countsForLevel(items, level: level);
    for (final group in ClozeTopicGroups.ordered) {
      if (counts[group] == 0) return (level: level, group: group);
    }
  }
  throw StateError('The canonical cloze corpus has no zero-count level/group');
}

({String sourceLevel, String targetLevel, ClozeTopicGroupId group})
_firstNonzeroToZeroTransition(List<ClozeItem> items) {
  const levels = ['a1', 'a2', 'b1', 'b2', 'c1', 'c2'];
  final counts = {
    for (final level in levels)
      level: ClozeTopicGroups.countsForLevel(items, level: level),
  };
  for (final group in ClozeTopicGroups.ordered) {
    for (final source in levels) {
      if (counts[source]![group] == 0) continue;
      for (final target in levels) {
        if (counts[target]![group] == 0) {
          return (sourceLevel: source, targetLevel: target, group: group);
        }
      }
    }
  }
  throw StateError('No nonzero-to-zero group transition in canonical corpus');
}

Finder _buttonWithLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is SoriButton && widget.label == label,
);

void _configureView(WidgetTester tester, Size size) {
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

Future<void> _pumpUntilVisible(
  WidgetTester tester,
  Finder finder, {
  int attempts = 60,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    if (finder.evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Widget _host({
  required Locale locale,
  required double textScale,
  required Widget child,
}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    locale: locale,
    supportedLocales: AppL10n.supportedLocales,
    localizationsDelegates: AppL10n.localizationsDelegates,
    builder: (context, appChild) {
      final media = MediaQuery.of(context);
      const safeInsets = EdgeInsets.only(top: 44, bottom: 34);
      return MediaQuery(
        data: media.copyWith(
          padding: safeInsets,
          viewPadding: safeInsets,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: SoriTypeScale(child: appChild!),
      );
    },
    home: child,
  );
}
