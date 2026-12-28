import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'course_globe_trackball.dart';

const courseGlobeAssets = 'assets/five_tabs/globe';

class CourseGlobeSphere extends StatefulWidget {
  const CourseGlobeSphere({
    super.key,
    required this.orientation,
    required this.focus,
  });
  final GlobeQuaternion orientation;
  final GlobeVector focus;

  @override
  State<CourseGlobeSphere> createState() => _CourseGlobeSphereState();
}

class _CourseGlobeSphereState extends State<CourseGlobeSphere> {
  AssetBundle? _bundle;
  ui.FragmentShader? _shader;
  final _textures = <ui.Image>[];
  List<_MapPixels>? _maps;
  ui.Image? _softwareFrame;
  bool _rendering = false;
  bool _dirty = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (_bundle != bundle) {
      _bundle = bundle;
      _release();
      unawaited(_load(bundle));
    }
  }

  Future<void> _load(AssetBundle bundle) async {
    final images = <ui.Image>[];
    ui.FragmentShader? shader;
    try {
      for (final name in ['ratio', 'light', 'sky']) {
        if (!mounted || _bundle != bundle) return;
        final bytes = await bundle.load('$courseGlobeAssets/$name.png');
        final codec = await ui.instantiateImageCodec(
          Uint8List.sublistView(bytes),
        );
        try {
          images.add((await codec.getNextFrame()).image);
        } finally {
          codec.dispose();
        }
      }
      List<_MapPixels>? maps;
      try {
        final program = await ui.FragmentProgram.fromAsset(
          'shaders/course_globe.frag',
        );
        shader = program.fragmentShader();
        for (var i = 0; i < images.length; i++) {
          shader.setImageSampler(
            i,
            images[i],
            filterQuality: FilterQuality.low,
          );
        }
      } catch (_) {
        shader?.dispose();
        shader = null;
        maps = [];
        for (final image in images) {
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          if (bytes == null) throw StateError('Unreadable globe material');
          maps.add(
            _MapPixels(image.width, image.height, Uint8List.sublistView(bytes)),
          );
        }
      }
      if (!mounted || _bundle != bundle) return;
      setState(() {
        if (shader != null) {
          _textures.addAll(images);
          images.clear();
        }
        _shader = shader;
        shader = null;
        _maps = maps;
      });
      _scheduleSoftware();
    } catch (error, stack) {
      if (mounted && _bundle == bundle) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            context: ErrorDescription(
              'while decoding the course globe materials',
            ),
          ),
        );
      }
    } finally {
      shader?.dispose();
      for (final image in images) {
        image.dispose();
      }
    }
  }

  @override
  void didUpdateWidget(CourseGlobeSphere oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.orientation != oldWidget.orientation ||
        widget.focus != oldWidget.focus) {
      _scheduleSoftware();
    }
  }

  void _scheduleSoftware() {
    if (_maps == null || !mounted) return;
    _dirty = true;
    if (_rendering) return;
    _rendering = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _maps == null) {
        _rendering = false;
        return;
      }
      final maps = _maps!;
      _dirty = false;
      try {
        final next = await _softwareSphere(
          maps,
          widget.orientation,
          widget.focus,
        );
        if (!mounted || _maps != maps) {
          next.dispose();
          return;
        }
        final old = _softwareFrame;
        setState(() => _softwareFrame = next);
        old?.dispose();
      } finally {
        _rendering = false;
        if (_dirty) _scheduleSoftware();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _release() {
    _shader?.dispose();
    _shader = null;
    for (final image in _textures) {
      image.dispose();
    }
    _textures.clear();
    _maps = null;
    _softwareFrame?.dispose();
    _softwareFrame = null;
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    if (shader != null) {
      return CustomPaint(
        painter: _GlobePainter(shader, widget.orientation, widget.focus),
      );
    }
    if (_softwareFrame case final image?) {
      return RawImage(image: image, fit: BoxFit.fill);
    }
    // Independent transparent sphere from the approved shader at rest, also
    // used for first paint while packaged textures are decoding.
    return Image.asset(
      '$courseGlobeAssets/rest.png',
      fit: BoxFit.fill,
      excludeFromSemantics: true,
    );
  }
}

class _GlobePainter extends CustomPainter {
  const _GlobePainter(this.shader, this.orientation, this.focus);
  final ui.FragmentShader shader;
  final GlobeQuaternion orientation;
  final GlobeVector focus;

  @override
  void paint(Canvas canvas, Size size) {
    final q = orientation.inverse;
    final values = [
      size.width,
      size.height,
      q.v.x,
      q.v.y,
      q.v.z,
      q.w,
      focus.x,
      focus.y,
      focus.z,
    ];
    for (var i = 0; i < values.length; i++) {
      shader.setFloat(i, values[i]);
    }
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_GlobePainter old) =>
      shader != old.shader ||
      orientation != old.orientation ||
      focus != old.focus;
}

class _MapPixels {
  const _MapPixels(this.width, this.height, this.rgba);
  final int width, height;
  final Uint8List rgba;
  int pixel(double u, double v) =>
      4 *
      ((v * height).floor().clamp(0, height - 1) * width +
          (u * width).floor().clamp(0, width - 1));
}

// Mirrors the approved offline software renderer on backends without fragment
// programs. Only pointer/keyboard changes request another frame.
Future<ui.Image> _softwareSphere(
  List<_MapPixels> maps,
  GlobeQuaternion orientation,
  GlobeVector focus,
) async {
  const size = 240;
  final output = Uint8List(size * size * 4);
  final (ratio, light, ink) = (maps[0], maps[1], maps[2]);
  final inverse = orientation.inverse;
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final sx = (x + .5) / size, sy = (y + .5) / size;
      final nx = (sx * 887 - 453.4) / 275, ny = (358.6 - sy * 887) / 278.3;
      final rr = nx * nx + ny * ny;
      if (rr >= 1) continue;
      final n = GlobeVector(nx, ny, math.sqrt(1 - rr));
      final d = inverse.rotate(n);
      final u = (math.atan2(d.x, d.z) / (2 * math.pi) + 1.5) % 1;
      final v = .5 - math.asin(d.y.clamp(-1, 1)) / math.pi;
      final ri = ratio.pixel(u, v),
          ii = ink.pixel(u, v),
          li = light.pixel(sx, sy);
      final near = _smooth((d.dot(focus) - .945) / .037);
      final star = math.max(ink.rgba[ii + 1], ink.rgba[ii + 2]) / 255;
      final a =
          math.max(ink.rgba[ii] / 255 * (.42 + .53 * near), star) *
          (.08 + .20 * n.z + .72 * near);
      final alpha = 1 - _smooth((rr - .988) / .012);
      final i = 4 * (y * size + x);
      for (var c = 0; c < 3; c++) {
        final lacquer =
            _linear[light.rgba[li + c]] * _ratios[ratio.rgba[ri + c]];
        final gold = const [.76, .43, .13][c] + const [.24, .46, .46][c] * star;
        final mixed = (lacquer * (1 - a) + gold * a).clamp(0.0, 1.0);
        output[i + c] = (_encoded[(mixed * 4096).round()] * alpha).round();
      }
      output[i + 3] = (255 * alpha).round();
    }
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(output);
  final descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: size,
    height: size,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  try {
    final codec = await descriptor.instantiateCodec();
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  } finally {
    descriptor.dispose();
    buffer.dispose();
  }
}

double _smooth(double value) {
  final t = value.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

final _linear = List.generate(256, (i) {
  final s = i / 255;
  return s <= .04045 ? s / 12.92 : math.pow((s + .055) / 1.055, 2.4).toDouble();
});
final _ratios = List.generate(
  256,
  (i) => math.pow(2, i / 255 * 8 - 3).toDouble(),
);
final _encoded = List.generate(4097, (i) {
  final s = i / 4096;
  return 255 *
      (s <= .0031308 ? 12.92 * s : 1.055 * math.pow(s, 1 / 2.4) - .055);
});
