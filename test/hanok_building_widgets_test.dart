import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/features/hanok_building/hanok_building_moment.dart';
import 'package:ko_lernen_app/features/hanok_building/hanok_part_voice_step.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/sarangchae_construction.dart';
import 'package:ko_lernen_app/widgets/five_tab_artwork.dart';

import 'support/sori_speech_stubs.dart';

// Bundled one-colour picture; the real s00..s16 belong to another change.
const _picture = 'assets/five_tabs/art/shared-background.webp';
const _line = 'Nach dieser Einheit bringst du die Dachsparren an.';

final _construction = SarangchaeConstruction.fromJson(
  jsonDecode(File(SarangchaeConstruction.assetPath).readAsStringSync()),
);

Widget _app(Widget child, {bool reduced = false, double scale = 1}) =>
    MaterialApp(
      locale: const Locale('de'),
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduced,
          textScaler: TextScaler.linear(scale),
        ),
        child: page!,
      ),
      home: Scaffold(body: child),
    );

Finder _key(String id) => find.byKey(ValueKey(id));

void _smallPhone(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  group('building moment', () {
    late int opened;
    late int dismissed;

    Widget moment({bool reduced = false, double scale = 1, int stage = 8}) {
      opened = 0;
      dismissed = 0;
      return _app(
        SingleChildScrollView(
          child: HanokBuildingMoment(
            construction: _construction,
            stage: stage,
            picturePath: (_) => _picture,
            materialPath: (_) => _picture,
            onOpenHanok: () => opened++,
            onDismiss: () => dismissed++,
          ),
        ),
        reduced: reduced,
        scale: scale,
      );
    }

    testWidgets('can be skipped on the first frame', (tester) async {
      await tester.pumpWidget(moment());
      expect(_key('hanok-moment-open').hitTestable(), findsNothing);
      expect(find.text('Überspringen'), findsOneWidget);
      await tester.ensureVisible(_key('hanok-moment-dismiss'));
      await tester.tap(_key('hanok-moment-dismiss'));
      expect(dismissed, 1);
      expect(opened, 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('ends within ten seconds with term, gloss and one action', (
      tester,
    ) async {
      expect(
        HanokBuildingMoment.duration,
        lessThanOrEqualTo(const Duration(seconds: 10)),
      );
      await tester.pumpWidget(moment());
      await tester.pump(HanokBuildingMoment.duration);
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('서까래'), findsOneWidget);
      expect(find.text('Dachsparren'), findsOneWidget);
      expect(_key('hanok-moment-material-8'), findsOneWidget);
      expect(_key('hanok-moment-ground-8'), findsNothing);
      expect(find.text('Schließen'), findsOneWidget);
      await tester.ensureVisible(_key('hanok-moment-open'));
      await tester.tap(_key('hanok-moment-open'));
      expect(opened, 1);
      expect(dismissed, 0);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('names the parts of the storehouse too', (tester) async {
      await tester.pumpWidget(moment(reduced: true, stage: 17));
      expect(find.text('막돌'), findsOneWidget);
      expect(find.text('unbehauener Stein'), findsOneWidget);
      expect(_key('hanok-moment-material-17'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('reduced motion shows the result at once', (tester) async {
      _smallPhone(tester);
      await tester.pumpWidget(moment(reduced: true, scale: 2));
      expect(find.text('Schließen'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('does not open when the flag is off', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (value) {
              context = value;
              return const SizedBox();
            },
          ),
        ),
      );
      final result = await showHanokBuildingMoment(
        context,
        construction: _construction,
        stage: 8,
        enabled: false,
      );
      await tester.pump();
      expect(result, isFalse);
      expect(find.byType(HanokBuildingMoment), findsNothing);
    });
  });

  group('voice step', () {
    late List<HanokPartVoiceChoice> placed;

    Widget step({
      Future<bool> Function(String)? speak,
      bool playOnStart = true,
      double scale = 1,
    }) {
      placed = [];
      return _app(
        SingleChildScrollView(
          child: HanokPartVoiceStep(
            term: '기둥',
            gloss: 'Holzstütze',
            playOnStart: playOnStart,
            speak: speak,
            onPlaced: placed.add,
          ),
        ),
        scale: scale,
      );
    }

    testWidgets('plays the term, and listening places the part', (
      tester,
    ) async {
      final speech = stubSoriSpeech();
      await tester.pumpWidget(step());
      await tester.pump();
      await tester.pump();
      expect(speech.spoken, ['기둥']);
      expect(placed, isEmpty, reason: 'hearing alone must not place it');
      await tester.tap(_key('hanok-voice-listened'));
      await tester.pump();
      expect(placed, [HanokPartVoiceChoice.listened]);
      await tester.tap(_key('hanok-voice-said'), warnIfMissed: false);
      await tester.pump();
      expect(placed, hasLength(1), reason: 'one placement per step');
    });

    testWidgets('self-confirmation works while sound is still loading', (
      tester,
    ) async {
      final pending = Completer<bool>();
      await tester.pumpWidget(step(speak: (_) => pending.future));
      await tester.pump();
      await tester.tap(_key('hanok-voice-said'));
      await tester.pump();
      expect(placed, [HanokPartVoiceChoice.said]);
      pending.complete(true);
      await tester.pump();
    });

    testWidgets('missing sound is explained and blocks nothing', (
      tester,
    ) async {
      _smallPhone(tester);
      await tester.pumpWidget(
        step(speak: (_) async => throw StateError('offline'), scale: 2),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.text(
          'Der Ton ist gerade nicht verfügbar. '
          'Du kannst trotzdem weitermachen.',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      for (final id in ['play', 'said', 'listened']) {
        expect(
          tester.getSize(_key('hanok-voice-$id')).height,
          greaterThanOrEqualTo(48),
        );
      }
      await tester.ensureVisible(_key('hanok-voice-listened'));
      await tester.tap(_key('hanok-voice-listened'));
      expect(placed, [HanokPartVoiceChoice.listened]);
      await tester.pump();
    });

    testWidgets('just listening plays the term if it was never heard', (
      tester,
    ) async {
      final heard = <String>[];
      await tester.pumpWidget(
        step(
          playOnStart: false,
          speak: (term) async {
            heard.add(term);
            return true;
          },
        ),
      );
      await tester.pump();
      expect(heard, isEmpty);
      await tester.tap(_key('hanok-voice-listened'));
      await tester.pump();
      expect(heard, ['기둥']);
      expect(placed, [HanokPartVoiceChoice.listened]);
    });
  });

  group('line on the Today artwork', () {
    Future<void> pumpArtwork(
      WidgetTester tester,
      Size size, {
      String? line = _line,
      double scale = 1,
    }) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        _app(
          FiveTabArtwork(
            tabIndex: 0,
            onTabSelected: (_) {},
            onAction: (_) {},
            values: {if (line != null) 'hanokLine': line},
          ),
          reduced: true,
          scale: scale,
        ),
      );
      for (
        var i = 0;
        i < 80 && _key('five-tab-nav-0').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 15)),
        );
        await tester.pump();
      }
    }

    for (final (size, scale) in const [
      (Size(320, 568), 1.0),
      (Size(390, 844), 1.0),
      (Size(390, 844), 1.4),
      (Size(390, 844), 2.0),
    ]) {
      testWidgets('is shown once at $size with text scale $scale', (
        tester,
      ) async {
        await pumpArtwork(tester, size, scale: scale);
        expect(find.text(_line), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets('is absent without a stage and on landscape phones', (
      tester,
    ) async {
      await pumpArtwork(tester, const Size(390, 844), line: null);
      expect(_key('five-tab-hanok-line'), findsNothing);
      await pumpArtwork(tester, const Size(844, 390));
      expect(_key('five-tab-hanok-line'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
