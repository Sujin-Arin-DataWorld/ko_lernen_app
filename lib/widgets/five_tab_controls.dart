part of 'five_tab_artwork.dart';

class _ArtworkButton extends StatefulWidget {
  const _ArtworkButton({
    super.key,
    required this.label,
    required this.selected,
    required this.focusNode,
    required this.onPreview,
    required this.onBlur,
    required this.onActivate,
    required this.onNavigate,
  });
  final String label;
  final bool? selected;
  final FocusNode? focusNode;
  final ValueChanged<bool> onPreview;
  final VoidCallback onBlur;
  final ValueChanged<bool> onActivate;
  final ValueChanged<int>? onNavigate;

  @override
  State<_ArtworkButton> createState() => _ArtworkButtonState();
}

class _ArtworkButtonState extends State<_ArtworkButton> {
  int? _pointer;
  Offset? _start;
  bool _focus = false;

  void _cancel() {
    _pointer = null;
    _start = null;
    widget.onBlur();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: widget.label,
    selected: widget.selected,
    onTap: () => widget.onActivate(true),
    child: ExcludeSemantics(
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, event) {
          if (widget.onNavigate == null || event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
              event.logicalKey == LogicalKeyboardKey.arrowLeft) {
            widget.onNavigate!(
              event.logicalKey == LogicalKeyboardKey.arrowRight ? 1 : -1,
            );
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: FocusableActionDetector(
          focusNode: widget.focusNode,
          mouseCursor: SystemMouseCursors.click,
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onActivate(true);
                return null;
              },
            ),
          },
          onShowFocusHighlight: (show) {
            setState(() => _focus = show);
            if (show) {
              widget.onPreview(true);
            } else {
              widget.onBlur();
            }
          },
          child: MouseRegion(
            onEnter: (event) {
              if (event.kind == ui.PointerDeviceKind.mouse &&
                  event.buttons == 0) {
                widget.onPreview(false);
              }
            },
            onExit: (_) {
              if (_pointer == null && !_focus) widget.onBlur();
            },
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) {
                if (_pointer != null || event.buttons != 1) return;
                _pointer = event.pointer;
                _start = event.position;
                widget.onPreview(false);
              },
              onPointerMove: (event) {
                if (_pointer == event.pointer &&
                    (event.position - _start!).distance > 12) {
                  _cancel();
                }
              },
              onPointerCancel: (event) {
                if (_pointer == event.pointer) _cancel();
              },
              onPointerUp: (event) {
                if (_pointer != event.pointer) return;
                _pointer = null;
                _start = null;
                final size = context.size;
                if (size != null &&
                    (Offset.zero & size).contains(event.localPosition)) {
                  widget.onActivate(false);
                } else {
                  widget.onBlur();
                }
              },
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(SoriRadius.xxs),
                  border: _focus
                      ? Border.all(color: const Color(0xffba8143), width: 2)
                      : null,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Resolves only a visible actor's sheet. The active source rectangle advances
/// without decoding the entire texture for each drawing frame.
class _AtlasCell extends StatefulWidget {
  const _AtlasCell(this.path, this.columns, this.rows, this.frame);
  final String path;
  final int columns, rows, frame;
  @override
  State<_AtlasCell> createState() => _AtlasCellState();
}

class _AtlasCellState extends State<_AtlasCell> {
  ImageStream? _stream;
  ImageInfo? _info;
  late final _listener = ImageStreamListener((value, _) {
    final old = _info;
    setState(() => _info = value);
    old?.dispose();
  });
  void _resolve() {
    final next = AssetImage(widget.path)
        .resolve(createLocalImageConfiguration(context));
    if (next.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = next..addListener(_listener);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(_AtlasCell old) {
    super.didUpdateWidget(old);
    if (widget.path != old.path) _resolve();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _AtlasPainter(
      _info?.image,
      widget.columns,
      widget.rows,
      widget.frame,
    ),
  );
  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _info?.dispose();
    super.dispose();
  }
}

class _AtlasPainter extends CustomPainter {
  const _AtlasPainter(this.image, this.columns, this.rows, this.frame);
  final ui.Image? image;
  final int columns, rows, frame;
  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null) return;
    final w = img.width / columns, h = img.height / rows;
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(frame % columns * w, (frame ~/ columns) * h, w, h),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_AtlasPainter old) =>
      image != old.image ||
      frame != old.frame ||
      columns != old.columns ||
      rows != old.rows;
}
