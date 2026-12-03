part of 'five_tab_artwork.dart';

/// Both illustrations share this 540 × 1080 design frame. Register the blank
/// paper inside its gilt edge, preserving the original ring, chest and handle.
class _RewardChestFace extends StatefulWidget {
  const _RewardChestFace({
    required this.library,
    required this.ready,
    required this.english,
  });
  final _ArtLibrary library;
  final bool ready;
  final bool english;

  @override
  State<_RewardChestFace> createState() => _RewardChestFaceState();
}

class _RewardChestFaceState extends State<_RewardChestFace>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );

  @override
  void didUpdateWidget(_RewardChestFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.ready &&
        widget.ready &&
        !MediaQuery.disableAnimationsOf(context)) {
      _turn.forward(from: 0);
    } else if (!widget.ready) {
      _turn.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) _turn.value = 1;
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  Widget art(String id) => Image.asset(
    widget.library.path(id),
    fit: BoxFit.fill,
    excludeFromSemantics: true,
    filterQuality: FilterQuality.high,
  );

  Widget blankPaper() => ClipPath(
    clipper: const _TagFaceOutline(),
    child: Transform.translate(
      offset: const Offset(-1, -16),
      child: art('rewards-paper-and-chest'),
    ),
  );

  Widget printedFace(bool ready) {
    if (ready && !widget.english) {
      return art('p1-tabs-4-herohd');
    }
    final label = ready
        ? 'Unwrap\ngift'
        : widget.english
        ? 'Hanok\nquests'
        : 'Hanok-\nAufgaben';
    return Stack(
      fit: StackFit.expand,
      children: [
        blankPaper(),
        Positioned(
          left: 64,
          top: 377,
          width: 82,
          height: 43,
          child: Transform.rotate(
            angle: .25,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontFamily: 'FiveLesson',
                  fontSize: 17,
                  height: 1.03,
                  decoration: TextDecoration.none,
                  color: Color(0xff402514),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      fit: BoxFit.fill,
      child: SizedBox(
        width: 540,
        height: 1080,
        child: Stack(
          fit: StackFit.expand,
          children: [
            art('p1-tabs-4-herohd'),
            AnimatedBuilder(
              animation: _turn,
              builder: (context, _) {
                final t = Curves.easeInOut.transform(_turn.value);
                final ready = widget.ready && t >= .5;
                if (t == 1 && ready && !widget.english) {
                  return const SizedBox.expand(
                    key: ValueKey('gift-tag-ready-original'),
                  );
                }
                final face = ClipPath(
                  key: ValueKey(ready ? 'gift-tag-ready' : 'gift-tag-quests'),
                  clipper: const _TagFaceOutline(),
                  child: printedFace(ready),
                );
                if (t == 1) return face;
                // Turn the lettered leaf about its brass eyelet. The unprinted backing leaf stays on the cord.
                final angle = (t < .5 ? t : t - 1) * math.pi;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    blankPaper(),
                    Transform(
                      origin: const Offset(121, 361),
                      alignment: Alignment.topLeft,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, .002)
                        ..rotateY(angle),
                      child: face,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _TagFaceOutline extends CustomClipper<Path> {
  const _TagFaceOutline();
  @override
  Path getClip(Size size) => Path()
    ..moveTo(77, 357)
    ..lineTo(108, 347)
    ..lineTo(140, 356)
    ..lineTo(160, 379)
    ..lineTo(143, 431)
    ..lineTo(57, 407)
    ..close();
  @override
  bool shouldReclip(_TagFaceOutline oldClipper) => false;
}
