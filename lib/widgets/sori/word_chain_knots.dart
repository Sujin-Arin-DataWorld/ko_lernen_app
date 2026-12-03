import 'package:flutter/widgets.dart';

/// Each loop represents a verified win toward the wind chime, across days.
class WordChainKnots extends StatefulWidget {
  const WordChainKnots({
    super.key,
    required this.wins,
    required this.target,
    this.justEarned = false,
  });
  final int wins;
  final int target;
  final bool justEarned;

  @override
  State<WordChainKnots> createState() => _WordChainKnotsState();
}

class _WordChainKnotsState extends State<WordChainKnots>
    with SingleTickerProviderStateMixin {
  late final _light = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 540),
    value: 1,
  );

  bool _shown = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_shown &&
        widget.justEarned &&
        !MediaQuery.disableAnimationsOf(context)) {
      _light.forward(from: 0);
    }
    _shown = true;
  }

  @override
  void didUpdateWidget(WordChainKnots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.target == oldWidget.target &&
        widget.wins > oldWidget.wins &&
        oldWidget.wins < widget.target &&
        !MediaQuery.disableAnimationsOf(context)) {
      _light.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wins = widget.wins.clamp(0, widget.target);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < widget.target; i++)
            Expanded(
              child: AnimatedBuilder(
                animation: _light,
                child: Image.asset(
                  "assets/five_tabs/art/${i < wins ? 'reward-knot' : 'reward-open-silk'}.webp",
                  height: 20,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  excludeFromSemantics: true,
                ),
                builder: (_, art) {
                  if (reduce || i != wins - 1 || !_light.isAnimating) {
                    return art!;
                  }
                  final glow = 1 - (2 * _light.value - 1).abs();
                  return ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      const Color(0xffffdc85).withValues(alpha: .64 * glow),
                      BlendMode.srcATop,
                    ),
                    child: art,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
