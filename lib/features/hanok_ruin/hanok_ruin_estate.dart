import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../widgets/sori/c_gallery/c_materials.dart';
import '../../widgets/sori/tokens.dart';
import 'hanok_ruin_journey.dart';
import 'hanok_ruin_scene.dart';

String hanokRuinPlotName(AppL10n t, HanokRuinPlot plot) => switch (plot) {
  HanokRuinPlot.gate => t.hanokRuinNameGate,
  HanokRuinPlot.sarangchae => t.hanokRuinNameSarangchae,
  HanokRuinPlot.changgo => t.hanokRuinNameChanggo,
  HanokRuinPlot.jungmunganchae => t.hanokRuinNameJungmunganchae,
  HanokRuinPlot.araechae => t.hanokRuinNameAraechae,
  HanokRuinPlot.southPrivy => t.hanokRuinNameSouthPrivy,
  HanokRuinPlot.anchae => t.hanokRuinNameAnchae,
  HanokRuinPlot.anchaeStore => t.hanokRuinNameAnchaeStore,
  HanokRuinPlot.northPrivy => t.hanokRuinNameNorthPrivy,
  HanokRuinPlot.gotganchae => t.hanokRuinNameGotganchae,
  HanokRuinPlot.ansarangchae => t.hanokRuinNameAnsarangchae,
  HanokRuinPlot.sadang => t.hanokRuinNameSadang,
};

/// Valley first, then the plots. It never draws a house that is not built: the
/// picture only knows the gate and empty ground, and the pins tell the rest.
class HanokRuinEstate extends StatelessWidget {
  const HanokRuinEstate({
    super.key,
    required this.near,
    required this.owned,
    required this.current,
    required this.selected,
    required this.onSelected,
  });

  final bool near;

  /// Built season stages; see [HanokEstateBuilding].
  final int owned;

  /// The plot being cleared or built on now.
  final HanokRuinPlot current;
  final HanokRuinPlot selected;
  final ValueChanged<HanokRuinPlot> onSelected;

  static const _target = 44.0;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final duration = SoriMotion.respect(
      context,
      const Duration(milliseconds: 900),
    );
    return ColoredBox(
      color: const Color(0xffcfe0ea),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final unit = math.max(bounds.maxWidth / 3, bounds.maxHeight / 4);
          final map = Size(unit * 3, unit * 4);
          Offset at(HanokRuinPlot plot) =>
              Offset(map.width * plot.x / 100, map.height * plot.y / 100);

          // Neighbouring plots are closer than one finger. A tap belongs to
          // the nearest pin instead of whichever pin happens to lie on top.
          void tap(Offset position) {
            HanokRuinPlot? nearest;
            var best = _target;
            for (final plot in HanokRuinPlot.values) {
              final distance = (at(plot) - position).distance;
              if (distance < best) {
                best = distance;
                nearest = plot;
              }
            }
            if (nearest != null) {
              onSelected(nearest);
            }
          }

          return Stack(
            clipBehavior: Clip.hardEdge,
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                excluding: near,
                child: Semantics(
                  container: true,
                  image: true,
                  label: t.hanokRuinValleyScene,
                  child: AnimatedScale(
                    scale: near ? 1.7 : 1,
                    alignment: const Alignment(0, .24),
                    duration: duration * 2,
                    curve: Curves.easeInOutCubic,
                    child: Image(
                      image: hanokRuinImage(context, 'map'),
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                      errorBuilder: (_, _, _) => const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
              AnimatedOpacity(
                opacity: near ? 1 : 0,
                duration: duration,
                child: IgnorePointer(
                  ignoring: !near,
                  child: ExcludeFocus(
                    excluding: !near,
                    child: OverflowBox(
                      minWidth: map.width,
                      maxWidth: map.width,
                      minHeight: map.height,
                      maxHeight: map.height,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTapUp: (details) => tap(details.localPosition),
                        child: Semantics(
                          container: true,
                          explicitChildNodes: true,
                          label: t.hanokRuinPlotScene,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image(
                                image: hanokRuinImage(context, 'map2'),
                                fit: BoxFit.fill,
                                excludeFromSemantics: true,
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.expand(),
                              ),
                              for (final plot in HanokRuinPlot.values)
                                Positioned.fromRect(
                                  rect: Rect.fromCenter(
                                    center: at(plot),
                                    width: _target,
                                    height: _target,
                                  ),
                                  child: _Pin(
                                    key: ValueKey(
                                      'hanok-ruin-pin-${plot.name}',
                                    ),
                                    plot: plot,
                                    label: hanokRuinPlotName(t, plot),
                                    progress: plot.built(owned) == 0
                                        ? null
                                        : t.hanokRuinPlotStages(
                                            plot.built(owned),
                                            plot.building!.stageCount,
                                          ),
                                    current: plot == current,
                                    complete:
                                        plot.building != null &&
                                        plot.isComplete(owned),
                                    selected: plot == selected,
                                    onSelected: () => onSelected(plot),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Pin extends StatefulWidget {
  const _Pin({
    super.key,
    required this.plot,
    required this.label,
    required this.progress,
    required this.current,
    required this.complete,
    required this.selected,
    required this.onSelected,
  });

  final HanokRuinPlot plot;
  final String label;

  /// Spoken only; the panel below shows the same count for the chosen plot.
  final String? progress;
  final bool current;
  final bool complete;
  final bool selected;
  final VoidCallback onSelected;

  @override
  State<_Pin> createState() => _PinState();
}

class _PinState extends State<_Pin> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final complete = widget.complete;
    final start = widget.current && !complete;
    final size = start ? 32.0 : 24.0;
    // Pointer taps are resolved by the map; this node serves screen readers
    // and keyboards with its own full-size target.
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      label: widget.label,
      value: widget.progress,
      onTap: widget.onSelected,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onSelected();
              return null;
            },
          ),
        },
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: Center(
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: complete
                  ? CPalette.deepJade
                  : start
                  ? const Color(0xfff2b63c)
                  : const Color(0xfffff3dc),
              border: Border.all(
                color: widget.selected || _focused
                    ? Colors.white
                    : const Color(0xff6b4a33),
                width: widget.selected || _focused ? 3 : 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x77000000),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ExcludeSemantics(
              child: widget.plot == HanokRuinPlot.gate
                  ? const Icon(
                      Icons.door_front_door_outlined,
                      size: 16,
                      color: Color(0xff3b2417),
                    )
                  : complete
                  ? const Icon(Icons.check, size: 16, color: CPalette.paper)
                  : Text(
                      '${widget.plot.index + 1}',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: SoriLocaleFonts.of(context).body,
                        fontSize: start ? 16 : 13,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xff3b2417),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
