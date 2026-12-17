import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/l10n/generated/app_localizations.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';
import 'package:ko_lernen_app/screens/course_globe_screen.dart';
import 'package:ko_lernen_app/services/course_study_progress.dart';
import 'package:ko_lernen_app/services/storage_service.dart';
import 'package:ko_lernen_app/widgets/course_globe_sphere.dart';
import 'package:ko_lernen_app/widgets/course_globe_trackball.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Bundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).existsSync()
      ? File(key).readAsStringSync()
      : rootBundle.loadString(key);
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final groups =
      (jsonDecode(
                File('$courseGlobeAssets/atlas.json').readAsStringSync(),
              )['groups']
              as List)
          .map((row) {
            final p = (row['center'] as List).cast<num>();
            return (
              band: row['unit'] as int,
              direction: GlobeVector(
                p[0].toDouble(),
                p[1].toDouble(),
                p[2].toDouble(),
              ),
            );
          })
          .toList();

  test(
    'the original globe reaches every real lesson and freezes on release',
    () {
      for (final count in [7, 8, 9, 10, 11]) {
        final ball = CourseGlobeTrackball(groups, count);
        for (var i = 0; i < count; i++) {
          ball.select(i);
          expect(ball.index, i);
        }
        ball.select(0);
        const size = Size(400, 400);
        ball.begin(1, const Offset(204.46, 161.71), size);
        expect(ball.move(1, const Offset(315, 160), size), isTrue);
        expect(ball.index, greaterThan(0));
        ball.end(1);
        final q = ball.orientation;
        expect(ball.move(1, const Offset(330, 170), size), isFalse);
        expect(ball.orientation, same(q));
      }
    },
  );

  setUp(() async {
    Storage.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    await Storage.init();
  });

  testWidgets(
    'the Flutter shader matches the independently rendered approved sky at rest',
    (tester) async {
      await tester.runAsync(() async {
        final program = await ui.FragmentProgram.fromAsset(
          'shaders/course_globe.frag',
        );
        final shader = program.fragmentShader();
        final images = <ui.Image>[];
        for (final name in ['ratio', 'light', 'sky', 'rest']) {
          final codec = await ui.instantiateImageCodec(
            File('$courseGlobeAssets/$name.png').readAsBytesSync(),
          );
          images.add((await codec.getNextFrame()).image);
          codec.dispose();
        }
        final approved = images.last;
        final size = approved.width;
        final uniforms = [
          size.toDouble(),
          size.toDouble(),
          0.0,
          0.0,
          0.0,
          1.0,
          0.0,
          0.0,
          1.0,
        ];
        for (var i = 0; i < uniforms.length; i++) {
          shader.setFloat(i, uniforms[i]);
        }
        for (var i = 0; i < 3; i++) {
          shader.setImageSampler(
            i,
            images[i],
            filterQuality: FilterQuality.low,
          );
        }
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
          Paint()..shader = shader,
        );
        final picture = recorder.endRecording();
        final result = await picture.toImage(size, size);
        final actual = (await result.toByteData())!,
            expected = (await approved.toByteData())!;
        var error = 0, pixels = 0, silhouetteMismatch = 0;
        for (var i = 0; i < actual.lengthInBytes; i += 4) {
          if ((expected.getUint8(i + 3) > 128) !=
              (actual.getUint8(i + 3) > 128)) {
            silhouetteMismatch++;
          }
          if (expected.getUint8(i + 3) > 250) {
            for (var c = 0; c < 3; c++) {
              error += (actual.getUint8(i + c) - expected.getUint8(i + c))
                  .abs();
            }
            pixels++;
          }
        }
        expect(silhouetteMismatch / (size * size), lessThan(.002));
        expect(
          error / (3 * pixels),
          lessThan(5.0),
          reason: 'Mean RGB error of opaque sphere material per channel.',
        );
        final qa = Platform.environment['HANGULSORI_GLOBE_QA'];
        if (qa != null) {
          await File('$qa/native-globe-pixel-metrics.json').writeAsString(
            jsonEncode({
              'side': size,
              'opaquePixels': pixels,
              'meanAbsRgb': error / (3 * pixels),
              'silhouetteDisagreements': silhouetteMismatch,
            }),
          );
        }
        result.dispose();
        picture.dispose();
        shader.dispose();
        for (final image in images) {
          image.dispose();
        }
      });
    },
  );

  testWidgets(
    'approved subject index and arrows resolve a real unit and return the selected shell tab',
    (tester) async {
      tester.view.physicalSize = const Size(390, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final calls = <RouteSettings>[];
      int? returned;
      const canvas = ValueKey('globe-test-capture');
      final bundle = _Bundle();
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: bundle,
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: AppL10n.localizationsDelegates,
            supportedLocales: AppL10n.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    returned = await Navigator.pushNamed<int>(
                      context,
                      '/course/globe',
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
            onGenerateRoute: (settings) {
              calls.add(settings);
              return MaterialPageRoute<int>(
                settings: settings,
                builder: (_) => settings.name == '/course/globe'
                    ? DefaultAssetBundle(
                        bundle: bundle,
                        child: const RepaintBoundary(
                          key: canvas,
                          child: CourseGlobeScreen(initialLevel: 'A1'),
                        ),
                      )
                    : const Scaffold(body: Text('destination')),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final instrument = find.byKey(const ValueKey('globe-instrument'));
      expect(instrument, findsOneWidget);
      expect(
        tester
            .widgetList<Image>(find.byType(Image))
            .where(
              (i) =>
                  i.image is AssetImage &&
                  (i.image as AssetImage).assetName.endsWith('studio.png'),
            ),
        isNotEmpty,
      );
      Finder key(String id) => find.byKey(ValueKey('globe-$id'));
      final sphere = find.byType(CourseGlobeSphere);
      Future<void> capture(String state) async {
        final path = Platform.environment['HANGULSORI_GLOBE_QA'];
        if (path == null) return;
        // Decoding and shader initialization use the engine's real clock;
        // pumpAndSettle alone can return with those futures still outstanding.
        for (var n = 0; n < 20; n++) {
          final context = tester.element(find.byKey(canvas));
          final images = tester
              .widgetList<Image>(find.byType(Image))
              .map((w) => w.image)
              .toList();
          await tester.runAsync(() async {
            await Future.wait(
              images.map((image) => precacheImage(image, context)),
            );
            await Future<void>.delayed(const Duration(milliseconds: 45));
          });
          await tester.pump(const Duration(milliseconds: 20));
          if (sphere.evaluate().isEmpty ||
              find
                  .descendant(of: sphere, matching: find.byType(CustomPaint))
                  .evaluate()
                  .isNotEmpty) {
            break;
          }
        }
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(canvas),
          );
          final screenshot = await boundary.toImage();
          final png = await screenshot.toByteData(
            format: ui.ImageByteFormat.png,
          );
          await File('$path/$state.png')
              .writeAsBytes(Uint8List.sublistView(png!));
          screenshot.dispose();
        });
      }

      await capture('native-globe-01');
      await tester.tap(key('next'));
      await tester.pump();
      await capture('native-globe-02');
      final pose2 = tester.widget<CourseGlobeSphere>(sphere).orientation;
      expect(pose2.v.x, closeTo(.06493734493477278, 1e-6));
      expect(pose2.v.y, closeTo(-.1610491503335385, 1e-6));
      await tester.tap(key('next'));
      await tester.pump();
      final pose3 = tester.widget<CourseGlobeSphere>(sphere).orientation;
      expect(pose3.v.z, closeTo(-.021280095844606176, 1e-6));
      expect(pose3.w, closeTo(.9394516303216145, 1e-6));
      await capture('native-globe-03');
      await tester.tap(key('topics'));
      await tester.pump();
      await capture('native-globe-index');
      await tester.tap(key('index-L01.U01'));
      await tester.pump();
      final start = tester.getCenter(instrument);
      await tester.dragFrom(start, const Offset(125, -20));
      await tester.pump();
      final q = tester.widget<CourseGlobeSphere>(sphere).orientation;
      await tester.pump(const Duration(seconds: 2));
      expect(tester.widget<CourseGlobeSphere>(sphere).orientation, same(q));
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      await tester.tap(key('next'));
      await tester.pump();
      await tester.tap(key('topics'));
      await tester.pump();
      await tester.tap(key('index-L01.U03'));
      await tester.pump();
      expect(find.bySemanticsLabel('Was machst du gerade?'), findsWidgets);
      await tester.tap(key('open-unit'));
      await tester.pumpAndSettle();
      expect(calls.last.name, '/course/free-practice');
      expect(calls.last.arguments, 'L01.U03');
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(key('levels'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Einführung'));
      await tester.pumpAndSettle();
      await tester.tap(key('open-unit'));
      await tester.pumpAndSettle();
      expect(calls.last.name, '/course/study');
      expect(calls.last.arguments, 'L00.U01');
      final catalog = await CourseStudyCatalog.load(bundle);
      final progress = await CourseStudyProgressStore().load(catalog);
      expect(progress.introduced('L01.U03'), isFalse);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(key('levels'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alle Stufen erkunden'));
      await tester.pumpAndSettle();
      expect(calls.last.name, '/course/phases');
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(key('nav-3'));
      await tester.pumpAndSettle();
      expect(returned, 3);
    },
  );

  testWidgets('a compact doubled-text index reaches the eleventh C2.2 lesson', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bundle = _Bundle();
    final catalog = await CourseStudyCatalog.load(bundle);
    final title = catalog.unit('L12.U11')!.title.en;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppL10n.supportedLocales,
        localizationsDelegates: AppL10n.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: DefaultAssetBundle(
          bundle: bundle,
          child: const CourseGlobeScreen(initialLevel: 'C2.2'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('globe-topics')));
    await tester.pumpAndSettle();
    final target = find.byKey(const ValueKey('globe-index-L12.U11'));
    await tester.scrollUntilVisible(target, 160);
    await Scrollable.ensureVisible(tester.element(target), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('globe-accessible-unit')), findsOneWidget);
    await tester.scrollUntilVisible(find.text(title), 100);
    expect(
      find.text(title),
      findsOneWidget,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data)
          .join(' / '),
    );
    expect(tester.takeException(), isNull);
  });
}
