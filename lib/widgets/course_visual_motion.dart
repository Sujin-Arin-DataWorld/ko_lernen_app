import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/storage_service.dart';
import 'sori/button.dart';
import 'sori/dialog.dart';
import 'sori/tokens.dart';

bool _reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) || Storage.reducedMotion;

class CourseVisualMotion extends StatelessWidget {
  const CourseVisualMotion({
    super.key,
    required this.asset,
    required this.description,
  });

  final String asset;
  final String description;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final reduced = _reduceMotion(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!reduced)
          SoriButton.outlined(
            icon: Icons.play_arrow_rounded,
            label: t.courseStudySilentPlay,
            onTap: () => showSoriDialog<void>(
              context: context,
              builder: (_) => _CourseMotionDialog(asset: asset),
            ),
          ),
        ExpansionTile(
          title: Text(t.courseStudySceneDescription),
          initiallyExpanded: reduced,
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: Spacing.md),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [SelectableText(description)],
        ),
      ],
    );
  }
}

class _CourseMotionDialog extends StatefulWidget {
  const _CourseMotionDialog({required this.asset});

  final String asset;

  @override
  State<_CourseMotionDialog> createState() => _CourseMotionDialogState();
}

class _CourseMotionDialogState extends State<_CourseMotionDialog>
    with WidgetsBindingObserver {
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _playing) {
      setState(() => _playing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final reduced = _reduceMotion(context);
    return SoriDialog(
      semanticLabel: t.courseStudySilentPlay,
      content: SizedBox(
        width: 520,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: TickerMode(
            enabled: _playing && !reduced,
            child: Image.asset(
              widget.asset,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  Center(child: Text(t.courseStudyMotionUnavailable)),
            ),
          ),
        ),
      ),
      actions: [
        if (!reduced)
          SoriButton.ghost(
            icon: _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
            label: _playing
                ? t.courseStudyMotionPause
                : t.courseStudyMotionResume,
            onTap: () => setState(() => _playing = !_playing),
          ),
        SoriButton.filled(
          label: t.btnClose,
          onTap: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
