import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/scenario.dart';
import 'package:ko_lernen_app/screens/listening_play_screen.dart';
import 'package:ko_lernen_app/services/liked_content_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/theme.dart';
import 'package:ko_lernen_app/widgets/sori/tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/real_fonts.dart';

const _firstKo = '오늘 저녁에 친구들이랑 홍대에서 만나서 노래해요';
const _secondKo = '네 좋아요';

Scenario _scenario({LocalizedText? title}) => Scenario(
  id: 'play_layout',
  level: LearnerLevel.a1,
  emoji: '📻',
  register: Register.polite,
  shelf: 'a1_friends',
  backdrop: 'home',
  title:
      title ?? const LocalizedText(ko: '약속', de: 'Verabredung', en: 'Meetup'),
  intro: const LocalizedText(
    ko: '주말 약속을 정해요.',
    de: 'Ihr verabredet euch fürs Wochenende.',
    en: 'You make weekend plans.',
  ),
  vocab: const [],
  grammarIds: const [],
  dialog: const [
    DialogLine(
      speaker: 'jieun',
      ko: _firstKo,
      de: 'Lange Zeile',
      en: 'Long line',
    ),
    DialogLine(
      speaker: 'user',
      ko: _secondKo,
      de: 'Ja, gern.',
      en: 'Yes, great.',
    ),
  ],
  quests: const [],
);

Widget _app(Widget home, {double textScale = 1, String language = 'de'}) =>
    MaterialApp(
      theme: AppTheme.light,
      locale: Locale(language),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    );

Future<void> _pumpUntil(WidgetTester tester, bool Function() condition) async {
  for (var attempt = 0; attempt < 30; attempt++) {
    if (condition()) {
      return;
    }
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(
    condition(),
    isTrue,
    reason: 'Expected async UI state did not settle.',
  );
}

void main() {
  setUpAll(loadSoriRealFonts);

  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({
      'kl_tut_listening_play': true,
      'kl_user_level': 'a1',
    });
    await Storage.init();
  });

  for (final language in ['de', 'en']) {
    for (final size in [const Size(320, 640), const Size(760, 360)]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('full scene title below controls $language $size $scale', (
          tester,
        ) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.view.padding = size.width > size.height
              ? const FakeViewPadding(left: 44, right: 44, bottom: 21)
              : FakeViewPadding.zero;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPadding);
          final semantics = tester.ensureSemantics();
          const title = LocalizedText(
            ko: '친구와 주말 여행 계획을 세워요',
            de: 'Mit einer Freundin einen Wochenendausflug planen und einen Treffpunkt vereinbaren',
            en: 'Planning a weekend trip with a friend and agreeing on a place to meet',
          );
          var spoken = 0;
          await tester.pumpWidget(
            _app(
              ListeningPlayScreen(
                scenario: _scenario(title: title),
                speechPlayer: (_, {required voice}) async {
                  spoken++;
                  return true;
                },
                stopPlayer: () async {},
              ),
              language: language,
              textScale: scale,
            ),
          );
          await tester.pump();
          final heading = find.text(title.pick(language));
          final paragraph = tester.renderObject<RenderParagraph>(heading);
          expect(paragraph.didExceedMaxLines, isFalse);
          final titleSemantics = tester
              .getSemantics(heading)
              .getSemanticsData();
          expect(titleSemantics.flagsCollection.isHeader, isTrue);
          expect(titleSemantics.flagsCollection.namesRoute, isTrue);
          expect(
            tester.getRect(heading).top,
            greaterThanOrEqualTo(kToolbarHeight),
          );
          expect(spoken, 0);
          final t = AppL10n.of(
            tester.element(find.byType(ListeningPlayScreen)),
          );
          await tester.ensureVisible(find.text(t.listeningDialogueStart));
          await tester.tap(find.text(t.listeningDialogueStart));
          await tester.pump();
          expect(spoken, greaterThan(0));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
          semantics.dispose();
        });
      }
    }
  }

  testWidgets('entry is silent, then bubbles accumulate in speaker order', (
    tester,
  ) async {
    final pending = <Completer<bool>>[];
    final spoken = <String>[];
    var stops = 0;
    await tester.pumpWidget(
      _app(
        ListeningPlayScreen(
          scenario: _scenario(),
          speechPlayer: (text, {required voice}) {
            spoken.add(text);
            final completer = Completer<bool>();
            pending.add(completer);
            return completer.future;
          },
          stopPlayer: () async => stops++,
        ),
      ),
    );
    await tester.pump();
    final t = AppL10n.of(tester.element(find.byType(ListeningPlayScreen)));

    expect(spoken, isEmpty);
    expect(find.text(_firstKo), findsNothing);
    expect(find.text(t.listeningDialogueStart), findsOneWidget);

    await tester.tap(find.text(t.listeningDialogueStart));
    await tester.pump();
    expect(spoken, [_firstKo]);
    expect(find.text(_firstKo), findsOneWidget);
    expect(find.text(_secondKo), findsNothing);

    pending.first.complete(true);
    await tester.pump();
    expect(spoken, [_firstKo, _secondKo]);
    expect(find.text(_firstKo), findsOneWidget);
    expect(find.text(_secondKo), findsOneWidget);
    expect(
      tester.getCenter(find.text('Jieun')).dx,
      lessThan(tester.getCenter(find.text(t.listeningSpeakerYou)).dx),
    );

    await tester.tap(find.text(t.listeningShowTranslation).last);
    await tester.pump();
    expect(stops, greaterThanOrEqualTo(1));
    expect(find.text(t.listeningResume), findsOneWidget);
    expect(find.text('Ja, gern.'), findsOneWidget);
  });

  testWidgets('TTS failure holds the current Korean line and offers retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ListeningPlayScreen(
          scenario: _scenario(),
          speechPlayer: (text, {required voice}) async => false,
          stopPlayer: () async {},
        ),
      ),
    );
    await tester.pump();
    final t = AppL10n.of(tester.element(find.byType(ListeningPlayScreen)));
    await tester.ensureVisible(find.text(t.listeningDialogueStart));
    await tester.tap(find.text(t.listeningDialogueStart));
    await tester.pump();

    expect(find.text(_firstKo), findsOneWidget);
    expect(find.text(_secondKo), findsNothing);
    expect(find.text(t.listeningTtsFailedTitle), findsOneWidget);
    expect(find.text(t.listeningRetry), findsOneWidget);
  });

  testWidgets(
    'canonical characters show the player name and choose profile voices',
    (tester) async {
      final voices = <String>[];
      final pending = <Completer<bool>>[];
      final scenario = Scenario(
        id: 'canonical_speaker_test',
        level: LearnerLevel.a2,
        emoji: '💬',
        register: Register.casual,
        title: const LocalizedText(ko: '친구 대화', de: 'Gespräch', en: 'Chat'),
        intro: const LocalizedText(
          ko: '수진과 다니엘이 이야기해요.',
          de: 'Sujin und Daniel sprechen.',
          en: 'Sujin and Daniel talk.',
        ),
        vocab: const [],
        grammarIds: const [],
        playerCharacterId: 'sujin',
        participantIds: const ['sujin', 'daniel'],
        dialog: const [
          DialogLine(
            speaker: 'user',
            ko: '이 영상 봤어?',
            de: 'Hast du dieses Video gesehen?',
            en: 'Did you see this video?',
          ),
          DialogLine(
            speaker: 'daniel',
            ko: '응, 방금 봤어.',
            de: 'Ja, gerade eben.',
            en: 'Yes, just now.',
          ),
        ],
        quests: const [],
      );

      await tester.pumpWidget(
        _app(
          ListeningPlayScreen(
            scenario: scenario,
            speechPlayer: (text, {required voice}) {
              voices.add(voice);
              final completer = Completer<bool>();
              pending.add(completer);
              return completer.future;
            },
            stopPlayer: () async {},
          ),
        ),
      );
      await tester.pump();
      final t = AppL10n.of(tester.element(find.byType(ListeningPlayScreen)));
      expect(find.textContaining('Sujin, Daniel'), findsOneWidget);
      expect(find.text(t.scenarioAssignedRole), findsOneWidget);
      expect(find.text('Sujin'), findsOneWidget);
      expect(find.text('Sujin, Daniel'), findsOneWidget);

      await tester.tap(find.text(t.listeningDialogueStart));
      await tester.pump();
      expect(voices, ['female']);
      expect(find.text('Sujin'), findsOneWidget);

      pending.first.complete(true);
      await tester.pump();

      expect(voices, ['female', 'daniel']);
      expect(find.text('Sujin'), findsOneWidget);
      expect(find.text('Daniel'), findsOneWidget);
      pending.last.complete(false);
      await tester.pump();
    },
  );

  testWidgets('current bubble alone has blue and gold outlines', (
    tester,
  ) async {
    final pending = <Completer<bool>>[];
    await tester.pumpWidget(
      _app(
        ListeningPlayScreen(
          scenario: _scenario(),
          speechPlayer: (text, {required voice}) {
            final completer = Completer<bool>();
            pending.add(completer);
            return completer.future;
          },
          stopPlayer: () async {},
        ),
      ),
    );
    await tester.pump();
    final t = AppL10n.of(tester.element(find.byType(ListeningPlayScreen)));

    await tester.tap(find.text(t.listeningDialogueStart));
    await tester.pump();

    Set<Color> borderColors(String text) => tester
        .widgetList<Container>(
          find.ancestor(of: find.text(text), matching: find.byType(Container)),
        )
        .map((container) => container.decoration)
        .whereType<BoxDecoration>()
        .map((decoration) => decoration.border)
        .whereType<Border>()
        .map((border) => border.top.color)
        .toSet();

    expect(
      borderColors(_firstKo),
      containsAll({
        SoriColors.listeningCurrentOutline,
        SoriColors.listeningCurrentInnerOutline,
      }),
    );

    pending.first.complete(true);
    await tester.pump();
    expect(
      borderColors(_firstKo),
      isNot(contains(SoriColors.listeningCurrentOutline)),
    );
    expect(
      borderColors(_secondKo),
      containsAll({
        SoriColors.listeningCurrentOutline,
        SoriColors.listeningCurrentInnerOutline,
      }),
    );

    pending.last.complete(false);
    await tester.pump();
  });

  testWidgets('completion grants once and review exposes every line', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ListeningPlayScreen(
          scenario: _scenario(),
          speechPlayer: (text, {required voice}) async => true,
          stopPlayer: () async {},
        ),
        textScale: 2,
      ),
    );
    await tester.pump();
    final t = AppL10n.of(tester.element(find.byType(ListeningPlayScreen)));
    await tester.ensureVisible(find.text(t.listeningDialogueStart));
    await tester.tap(find.text(t.listeningDialogueStart));
    await tester.pump();
    await tester.pump();
    await _pumpUntil(
      tester,
      () => Storage.completedScenarios.contains('play_layout'),
    );

    expect(find.text(t.listeningCompleteTitle), findsOneWidget);
    expect(Storage.completedScenarios, contains('play_layout'));
    expect(Storage.xp, 40);
    await tester.ensureVisible(find.text(t.listeningReviewCta));
    await tester.tap(find.text(t.listeningReviewCta));
    await tester.pump();
    expect(find.text(_firstKo), findsOneWidget);
    expect(find.text(_secondKo), findsOneWidget);
    expect(find.text('Lange Zeile'), findsOneWidget);
    expect(find.text('Ja, gern.'), findsOneWidget);
    // 지시서 1.24 룰링: 말풍선에도 하트 버튼은 없다 — 더블탭으로만 찜한다
    // (더블탭 동작 자체는 아래 전용 테스트가 확인한다).
    expect(find.byTooltip(t.contentActionLike), findsNothing);
    await tester.ensureVisible(find.text(t.listeningReplay).first);
    await tester.tap(find.text(t.listeningReplay).first);
    await tester.pump();
    expect(Storage.xp, 40);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'double-tap on a review bubble likes it and shows the corner badge',
    (tester) async {
      // 지시서 1.24 룰링: 말풍선에도 하트 버튼이 없다 — review 단계에서 더블탭
      // 하면 찜해지고, 찜한 줄은 우상단 비대화형 배지로 안내한다. 큰 뷰포트 +
      // 기본 textScale 로 전체 대화가 스크롤 없이 한 화면에 들어오게 해서,
      // 위 테스트에서 관찰된 review 진입 직후의 스크롤 흔들림을 피한다.
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final semantics = tester.ensureSemantics();

      await tester.pumpWidget(
        _app(
          ListeningPlayScreen(
            scenario: _scenario(),
            speechPlayer: (text, {required voice}) async => true,
            stopPlayer: () async {},
          ),
        ),
      );
      await tester.pump();
      final t = AppL10n.of(tester.element(find.byType(ListeningPlayScreen)));
      await tester.tap(find.text(t.listeningDialogueStart));
      await tester.pump();
      await tester.pump();
      await _pumpUntil(
        tester,
        () => Storage.completedScenarios.contains('play_layout'),
      );
      await tester.tap(find.text(t.listeningReviewCta));
      await tester.pump();
      expect(find.text(_firstKo), findsOneWidget);

      expect(
        LikedContentService.isLiked(
          kind: LikedContentService.listening,
          id: 'play_layout:0',
        ),
        isFalse,
      );
      expect(find.bySemanticsLabel(t.contentActionLikeLiked), findsNothing);

      await tester.tap(find.text(_firstKo));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text(_firstKo));
      // 소진: 두 번째 탭이 스스로 새로 여는 DoubleTapGestureRecognizer 의
      // 40ms 추적 타이머(kDoubleTapMinTime)를 흘려보낸다 — 안 하면 "Timer
      // still pending" 으로 테스트 종료 시점에 실패한다.
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        LikedContentService.isLiked(
          kind: LikedContentService.listening,
          id: 'play_layout:0',
        ),
        isTrue,
      );
      expect(find.bySemanticsLabel(t.contentActionLikeLiked), findsOneWidget);
      // 두 번째 줄은 안 건드렸으니 그대로 안 찜한 상태.
      expect(
        LikedContentService.isLiked(
          kind: LikedContentService.listening,
          id: 'play_layout:1',
        ),
        isFalse,
      );
      semantics.dispose();
    },
  );

  testWidgets('screen re-entry completes without granting XP again', (
    tester,
  ) async {
    Future<void> finish() async {
      await tester.ensureVisible(find.text('Dialog anhören'));
      await tester.tap(find.text('Dialog anhören'));
      await tester.pump();
      await tester.pump();
      await _pumpUntil(
        tester,
        () => find.text('Geschafft!').evaluate().isNotEmpty,
      );
    }

    await tester.pumpWidget(
      _app(
        ListeningPlayScreen(
          scenario: _scenario(),
          speechPlayer: (text, {required voice}) async => true,
          stopPlayer: () async {},
        ),
      ),
    );
    await tester.pump();
    await finish();
    await _pumpUntil(tester, () => Storage.xp == 40);
    expect(Storage.xp, 40);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      _app(
        ListeningPlayScreen(
          scenario: _scenario(),
          speechPlayer: (text, {required voice}) async => true,
          stopPlayer: () async {},
        ),
      ),
    );
    await tester.pump();
    final t = AppL10n.of(tester.element(find.byType(ListeningPlayScreen)));
    await finish();
    await _pumpUntil(
      tester,
      () => find
          .text(t.listeningCompleteReplayBody(_scenario().dialog.length))
          .evaluate()
          .isNotEmpty,
    );

    expect(Storage.xp, 40);
    expect(
      find.text(t.listeningCompleteReplayBody(_scenario().dialog.length)),
      findsOneWidget,
    );
  });
}
