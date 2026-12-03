import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

const _folder = 'assets/illustrations/milestones';

class LevelSealArt {
  LevelSealArt._(this.images, this.frames, this.flight, this.curves);

  final Map<String, ui.Image> images;
  final Map<int, List<int>> frames;
  final Map<String, dynamic> flight;
  final List<dynamic> curves;

  static Future<LevelSealArt> load(
    AssetBundle bundle,
    int level,
    String language,
  ) async {
    final layout = jsonDecode(
      await bundle.loadString('$_folder/level-$level.json'),
    ) as Map<String, dynamic>;
    final wings = jsonDecode(
      await bundle.loadString('$_folder/flight.json'),
    ) as Map<String, dynamic>;
    final frames = (layout['frames'] as Map<String, dynamic>).map(
      (key, rect) => MapEntry(int.parse(key), List<int>.from(rect as List)),
    );
    final files = <String, String>{
      'paper': 'paper',
      'lotus': 'lotus',
      'gold': 'gold',
      'ray': 'ray',
      'title': 'title-$level-${language == 'en' ? 'en' : 'de'}',
      for (var i = 0; i < (layout['sheets'] as int); i++)
        '$i': 'seal-$level-$i',
    };
    final images = <String, ui.Image>{};
    try {
      await Future.wait(
        files.entries.map((file) async {
          final bytes = await bundle.load('$_folder/${file.value}.webp');
          final codec = await ui.instantiateImageCodec(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
          try {
            images[file.key] = (await codec.getNextFrame()).image;
          } finally {
            codec.dispose();
          }
        }),
      );
      return LevelSealArt._(
        images,
        frames,
        wings['frames'] as Map<String, dynamic>,
        wings['curves'] as List,
      );
    } catch (_) {
      for (final image in images.values) {
        image.dispose();
      }
      rethrow;
    }
  }

  void dispose() {
    for (final image in images.values) {
      image.dispose();
    }
  }
}

class LevelSealPainter extends CustomPainter {
  LevelSealPainter(this.art, this.frame);

  final LevelSealArt art;
  final int frame;
  static double scaleFor(Size size) =>
      math.min(size.width / 520, size.height * .78 / 730);

  @override
  void paint(Canvas canvas, Size size) {
    final s = scaleFor(size);
    final left = (size.width - 520 * s) / 2;
    final top = (size.height - 1030 * s) / 2;
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final bg = art.images['paper']!;
    final target = Rect.fromLTWH(left, top, 520 * s, 1030 * s);
    // Extend only the surrounding cloth; positions on the page remain rigid.
    final slicesX = [
      (0.0, 12.0, 0.0, left),
      (0.0, 520.0, left, target.width),
      (508.0, 12.0, target.right, left),
    ];
    final slicesY = [
      (0.0, 36.0, 0.0, top),
      (0.0, 1030.0, top, target.height),
      (994.0, 36.0, target.bottom, top),
    ];
    for (final x in slicesX) {
      for (final y in slicesY) {
        if (x.$4 > 0 && y.$4 > 0) {
          canvas.drawImageRect(
            bg,
            Rect.fromLTWH(x.$1, y.$1, x.$2, y.$2),
            Rect.fromLTWH(x.$3, y.$3, x.$4, y.$4).inflate(.2),
            paint,
          );
        }
      }
    }
    canvas.save();
    canvas.translate(left, top);
    canvas.scale(s);
    final key = art.frames.keys.lastWhere((k) => k <= frame);
    final rect = art.frames[key]!;
    canvas.drawImageRect(
      art.images['${rect[0]}']!,
      Rect.fromLTWH(
        rect[1].toDouble(),
        rect[2].toDouble(),
        rect[5].toDouble(),
        rect[6].toDouble(),
      ),
      Rect.fromLTWH(
        rect[3].toDouble(),
        rect[4].toDouble(),
        rect[5].toDouble(),
        rect[6].toDouble(),
      ),
      paint,
    );
    final titleAlpha = ((frame - 58) / 20).clamp(0.0, 1.0);
    if (titleAlpha > 0) {
      final title = art.images['title']!;
      paint.color = Colors.white.withValues(alpha: titleAlpha);
      canvas.drawImageRect(
        title,
        Rect.fromLTWH(0, 0, title.width.toDouble(), title.height.toDouble()),
        const Rect.fromLTWH(30, 194, 460, 73),
        paint,
      );
    }
    canvas.restore();
    final sample = art.flight['$frame'] as List?;
    if (sample == null) {
      return;
    }

    double spread(double distance, double start, double end) {
      final t = ((distance.abs() - start) / (end - start)).clamp(0.0, 1.0);
      return distance.sign * t * t * (3 - 2 * t);
    }

    Offset place(Offset point) {
      final d = point - const Offset(260, 515);
      return size.center(Offset.zero) +
          d * s +
          Offset(left * spread(d.dx, 95, 260), top * spread(d.dy, 155, 515));
    }

    Offset point(dynamic pair) =>
        Offset((pair[0] as num).toDouble(), (pair[1] as num).toDouble());
    for (final stroke in sample[1] as List) {
      final id = stroke[0] as int, path = art.curves[id] as List;
      final first = (stroke[1] as num) * 64.0, last = (stroke[2] as num) * 64.0;
      Offset along(double index) {
        final i = math.min(63, index.floor());
        return place(
          Offset.lerp(point(path[i]), point(path[i + 1]), index - i)!,
        );
      }

      var previous = along(first);
      final pen = Paint()
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xffe7ae54);
      for (var i = first.floor() + 1; i <= last.ceil(); i++) {
        final t = math.min(i.toDouble(), last), next = along(t);
        pen.strokeWidth = math.max(
          .15,
          s *
              (id.isOdd ? 0.95 : 1.85) *
              (.12 + .88 * math.pow(math.sin(math.pi * t / 64), .66)),
        );
        canvas.drawLine(previous, next, pen);
        previous = next;
      }
    }
    for (final leaf in sample[0] as List) {
      final im = art.images[const ['lotus', 'gold', 'ray'][leaf[0] as int]]!;
      final tl = point(leaf[2]), tr = point(leaf[3]), bl = point(leaf[4]);
      final center = (tr + bl) / 2, origin = place(center) + (tl - center) * s;
      final a = (tr - tl) * s / im.width.toDouble(),
          b = (bl - tl) * s / im.height.toDouble();
      final matrix = Matrix4.identity()
        ..setEntry(0, 0, a.dx)
        ..setEntry(1, 0, a.dy)
        ..setEntry(0, 1, b.dx)
        ..setEntry(1, 1, b.dy)
        ..setEntry(0, 3, origin.dx)
        ..setEntry(1, 3, origin.dy);
      paint.color = Colors.white.withValues(alpha: (leaf[1] as num).toDouble());
      canvas.save();
      canvas.transform(matrix.storage);
      canvas.drawImage(im, Offset.zero, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(LevelSealPainter oldDelegate) =>
      oldDelegate.art != art || oldDelegate.frame != frame;
}
