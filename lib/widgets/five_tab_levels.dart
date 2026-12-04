part of 'five_tab_artwork.dart';

/// The approved drawer opens into the space to the left of the current level.
/// Only this row scrolls when the six interactive cells cannot fit at 48 dp.
class _LevelChoices extends StatefulWidget {
  const _LevelChoices({
    required this.library,
    required this.level,
    required this.scale,
    this.inkY,
    required this.group,
    required this.onSelect,
    required this.onDismiss,
  });
  final _ArtLibrary library;
  final String? level;
  final double scale;
  final double? inkY;
  final Object group;
  final ValueChanged<String> onSelect;
  final ValueChanged<bool> onDismiss;

  @override
  State<_LevelChoices> createState() => _LevelChoicesState();
}

class _LevelChoicesState extends State<_LevelChoices> {
  final _nodes = [
    for (final code in _levels) FocusNode(debugLabel: 'Level $code'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index = _levels.indexOf(widget.level ?? '');
      _nodes[index < 0 ? 0 : index].requestFocus();
    });
  }

  void _focus(int index) {
    _nodes[index].requestFocus();
    if (_nodes[index].context case final target?) {
      Scrollable.ensureVisible(target, alignment: .5);
    }
  }

  @override
  Widget build(BuildContext context) => TapRegion(
    groupId: widget.group,
    onTapOutside: (_) => widget.onDismiss(false),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (inside) {
        if (!inside) widget.onDismiss(false);
      },
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          widget.onDismiss(true);
          return KeyEventResult.handled;
        }
        final direction = event.logicalKey == LogicalKeyboardKey.arrowRight
            ? 1
            : event.logicalKey == LogicalKeyboardKey.arrowLeft
            ? -1
            : 0;
        if (direction == 0) return KeyEventResult.ignored;
        final current = _nodes.indexWhere((node) => node.hasFocus);
        _focus((current + direction + _nodes.length) % _nodes.length);
        return KeyEventResult.handled;
      },
      child: LayoutBuilder(
        builder: (context, size) {
          final scale = widget.scale;
          final cell = math.max(48.0, size.maxWidth / _levels.length);
          return Material(
            color: const Color(0xff143f34),
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: const Color(0xffa19164),
                width: .85 * scale,
              ),
              borderRadius: BorderRadius.circular(9 * scale),
            ),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (index, code) in _levels.indexed)
                    SizedBox(
                      width: cell,
                      height: size.maxHeight,
                      child: Semantics(
                        button: true,
                        selected: code == widget.level,
                        label: code,
                        excludeSemantics: true,
                        onTap: () => widget.onSelect(code),
                        child: InkWell(
                          key: ValueKey('five-tab-level-$code'),
                          focusNode: _nodes[index],
                          focusColor: const Color(0x454fa88a),
                          onTap: () => widget.onSelect(code),
                          onFocusChange: (focused) {
                            final target = _nodes[index].context;
                            if (focused && target != null) {
                              Scrollable.ensureVisible(target, alignment: .5);
                            }
                          },
                          child: LayoutBuilder(
                            builder: (context, bounds) {
                              final asset =
                                  'word-lernen-level-${code.toLowerCase()}';
                              final center = Offset(
                                bounds.maxWidth / 2,
                                (widget.inkY ?? bounds.maxHeight / 2)
                                    .clamp(
                                      14 * scale + 2,
                                      bounds.maxHeight - 14 * scale - 2,
                                    )
                                    .toDouble(),
                              );
                              final rect = Rect.fromCenter(
                                center: center,
                                width: 46 * scale,
                                height: 28 * scale,
                              );
                              return Stack(
                                children: [
                                  Positioned.fromRect(
                                    rect: rect,
                                    child: Image.asset(
                                      widget.library.path(asset),
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.medium,
                                      excludeFromSemantics: true,
                                    ),
                                  ),
                                  if (code == widget.level)
                                    Positioned.fromRect(
                                      rect: Rect.fromLTWH(
                                        center.dx - 14 * scale,
                                        center.dy + 20 * scale,
                                        28 * scale,
                                        2 * scale,
                                      ),
                                      child: const ColoredBox(
                                        color: Color(0xffe8e1ab),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }
}
