import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/storage_service.dart';
import '../../widgets/five_tab_paper.dart';
import '../../widgets/sori/c_gallery/c_palette.dart';
import '../../widgets/sori/pressable.dart';
import '../../widgets/sori/sheet.dart';
import '../../widgets/sori/toast.dart';
import '../../widgets/sori/tokens.dart';
import '../hanok_ruin/hanok_ruin_scene.dart';
import 'traveler_catalog.dart';

/// Changes the traveler from the profile, in a sheet like level and companion.
/// Closing it without the button keeps the stored person.
Future<void> showTravelerSheet(BuildContext context) => showSoriSheet<void>(
  context: context,
  maxTextScaleFactor: double.infinity,
  builder: (sheet) => TravelerPicker(
    current: Traveler.byId(Storage.travelerId),
    actionLabel: AppL10n.of(sheet).btnApply,
    onConfirm: (traveler) async {
      try {
        await Storage.setTravelerId(traveler.id);
        if (sheet.mounted) {
          Navigator.pop(sheet);
        }
      } catch (_) {
        if (sheet.mounted) {
          soriToast(sheet, AppL10n.of(sheet).loadErrorTryAgain);
        }
      }
    },
  ),
);

/// "Choose your traveler": large figure, two groups, six portraits, one button.
///
/// Nobody is preselected. The button wakes up with the first tap on a person.
/// It fills the picture slot and paper of the tab; storing the choice belongs
/// to the caller.
class TravelerPicker extends StatefulWidget {
  const TravelerPicker({
    super.key,
    required this.actionLabel,
    required this.onConfirm,
    this.current,
  });

  final String actionLabel;
  final ValueChanged<Traveler> onConfirm;

  /// The stored choice when the learner comes back to change it.
  final Traveler? current;

  @override
  State<TravelerPicker> createState() => _TravelerPickerState();
}

class _TravelerPickerState extends State<TravelerPicker> {
  /// Free of the paper edge that overlaps the picture.
  static const _inset = EdgeInsets.fromLTRB(
    Spacing.sm,
    Spacing.sm,
    Spacing.sm,
    Spacing.xl,
  );

  late Traveler? _selected = widget.current;
  late TravelerGroup _group = widget.current?.group ?? TravelerGroup.women;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    key: const ValueKey('traveler-picker'),
    builder: (context, bounds) => FiveTabPicturePanel(
      picture: ColoredBox(
        color: const Color(0xffeadabb),
        child: _figure(context),
      ),
      freePictureHeight: 240,
      panelShare: .74,
      panel: _panel(
        context,
        tileLimit: bounds.hasBoundedHeight ? bounds.maxHeight * .125 : 110,
      ),
    ),
  );

  /// The gate the journey starts at, with the hint on a strip of paper. Nobody
  /// stands there until the learner decides who.
  Widget _gate(BuildContext context) => Stack(
    key: const ValueKey('traveler-figure-none'),
    fit: StackFit.expand,
    children: [
      Image(
        key: const ValueKey('traveler-gate'),
        image: hanokRuinImage(context, 'g0'),
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
      Padding(
        padding: _inset,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xfffff7e6),
              borderRadius: SoriRadius.brSm,
              border: Border.all(color: CPalette.fineEdge),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Spacing.md,
                vertical: Spacing.xs,
              ),
              child: Text(
                AppL10n.of(context).travelerHint,
                textAlign: TextAlign.center,
                style: SoriTextTheme.of(
                  context,
                ).body.copyWith(color: FiveTabMaterial.ink),
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _figure(BuildContext context) {
    final t = AppL10n.of(context);
    final selected = _selected;
    return AnimatedSwitcher(
      duration: SoriMotion.respect(context, SoriMotion.medium),
      child: selected == null
          ? _gate(context)
          : Padding(
              key: ValueKey('traveler-figure-${selected.id}'),
              padding: _inset,
              child: SizedBox.expand(
                child: Image.asset(
                  selected.figurePath,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  filterQuality: FilterQuality.medium,
                  semanticLabel: selected.description(t),
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
    );
  }

  Widget _panel(BuildContext context, {required double tileLimit}) {
    final selected = _selected;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            primary: false,
            child: _choices(context, tileLimit),
          ),
        ),
        FiveTabGoldAction(
          key: const ValueKey('traveler-confirm'),
          label: widget.actionLabel,
          onTap: selected == null ? null : () => widget.onConfirm(selected),
        ),
      ],
    );
  }

  Widget _choices(BuildContext context, double tileLimit) {
    final t = AppL10n.of(context);
    final people = [
      for (final traveler in Traveler.values)
        if (traveler.group == _group) traveler,
    ];
    final tile = tileLimit.clamp(48.0, 132.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            t.travelerTitle,
            textAlign: TextAlign.center,
            style: FiveTabMaterial.heading(context),
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Row(
          spacing: Spacing.xs,
          children: [
            for (final group in TravelerGroup.values)
              Expanded(
                child: _GroupTab(
                  key: ValueKey('traveler-group-${group.name}'),
                  label: switch (group) {
                    TravelerGroup.women => t.travelerWomen,
                    TravelerGroup.men => t.travelerMen,
                  },
                  selected: group == _group,
                  onTap: () => setState(() => _group = group),
                ),
              ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        for (var row = 0; row < 2; row++) ...[
          Row(
            spacing: Spacing.sm,
            children: [
              for (final traveler in people.skip(row * 3).take(3))
                Expanded(
                  child: _PortraitTile(
                    key: ValueKey('traveler-${traveler.id}'),
                    traveler: traveler,
                    label: traveler.description(t),
                    height: tile,
                    selected: traveler == _selected,
                    onTap: () => setState(() => _selected = traveler),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
        ],
      ],
    );
  }
}

class _GroupTab extends StatelessWidget {
  const _GroupTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    label: label,
    onTap: onTap,
    child: ExcludeSemantics(
      child: SoriPressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? CPalette.jade : const Color(0xffe6d6b6),
            borderRadius: SoriRadius.brPill,
            border: Border.all(color: CPalette.fineEdge),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: SoriTextTheme.of(context).label.copyWith(
              color: selected ? CPalette.paper : CPalette.ink,
            ),
          ),
        ),
      ),
    ),
  );
}

class _PortraitTile extends StatelessWidget {
  const _PortraitTile({
    super.key,
    required this.traveler,
    required this.label,
    required this.height,
    required this.selected,
    required this.onTap,
  });

  final Traveler traveler;
  final String label;
  final double height;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    label: label,
    onTap: onTap,
    child: ExcludeSemantics(
      child: SoriPressable(
        onTap: onTap,
        child: Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xffe0cfae),
            borderRadius: SoriRadius.brSm,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: SoriRadius.brSm,
            border: Border.all(
              color: selected ? CPalette.jade : CPalette.fineEdge,
              width: selected ? 3 : 1,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                traveler.portraitPath,
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
              if (selected)
                const Positioned(
                  right: 4,
                  bottom: 4,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 24,
                    color: CPalette.jade,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
