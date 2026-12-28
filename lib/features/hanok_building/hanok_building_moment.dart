import 'package:flutter/material.dart';

import '../../config/hanok_release.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/sarangchae_construction.dart';
import '../../widgets/sori/button.dart';
import '../../widgets/sori/hanok_v3_preview.dart';
import '../../widgets/sori/sheet.dart';
import '../../widgets/sori/tokens.dart';
import '../hanok_ruin/hanok_ruin_material.dart';
import 'hanok_building_stage.dart';

/// Shows the building moment and returns true only if the learner chose to
/// open the Hanok tab. Skipping, swiping and the back button return false.
Future<bool> showHanokBuildingMoment(
  BuildContext context, {
  required SarangchaeConstruction construction,
  required int stage,
  HanokStagePicturePath picturePath = hanokStageGroundPath,
  HanokStagePicturePath materialPath = hanokMaterialPicturePath,
  bool enabled = showUnfinishedHanok,
}) async {
  if (!enabled) {
    return false;
  }
  final openHanok = await showSoriSheet<bool>(
    context: context,
    maxTextScaleFactor: double.infinity,
    builder: (sheet) => HanokBuildingMoment(
      construction: construction,
      stage: stage,
      picturePath: picturePath,
      materialPath: materialPath,
      onOpenHanok: () => Navigator.pop(sheet, true),
      onDismiss: () => Navigator.pop(sheet, false),
    ),
  );
  return openHanok ?? false;
}

/// What a completed unit brought: the house as it stands crossfades to the same
/// view with the new material beside it, then the Korean term appears. The
/// finished stage stays unseen until it is built.
///
/// This is presentation only. The learner still builds the stage, and spends
/// its yeopjeon, in the Hanok tab.
class HanokBuildingMoment extends StatefulWidget {
  const HanokBuildingMoment({
    super.key,
    required this.construction,
    required this.stage,
    required this.onOpenHanok,
    required this.onDismiss,
    this.picturePath = hanokStageGroundPath,
    this.materialPath = hanokMaterialPicturePath,
  }) : assert(stage >= 1 && stage <= 128);

  static const duration = Duration(milliseconds: 3000);

  final SarangchaeConstruction construction;
  final int stage;

  /// The plot before the stage, and the same view with its material.
  final HanokStagePicturePath picturePath;
  final HanokStagePicturePath materialPath;
  final VoidCallback onOpenHanok;
  final VoidCallback onDismiss;

  @override
  State<HanokBuildingMoment> createState() => _HanokBuildingMomentState();
}

class _HanokBuildingMomentState extends State<HanokBuildingMoment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: HanokBuildingMoment.duration,
  );
  late final CurvedAnimation _after = CurvedAnimation(
    parent: _controller,
    curve: const Interval(.3, .85, curve: Curves.easeInOut),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_started) {
      _controller.forward();
    }
    _started = true;
  }

  @override
  void dispose() {
    _after.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Without its picture the material stays unseen; the house does not change.
  Widget _material(int stage) => Image.asset(
    widget.materialPath(stage),
    key: ValueKey('hanok-moment-material-$stage'),
    fit: BoxFit.cover,
    alignment: const Alignment(0, -.16),
    errorBuilder: (_, _, _) => _picture(stage),
  );

  Widget _picture(int stage) => Image.asset(
    widget.picturePath(stage),
    key: ValueKey('hanok-moment-ground-$stage'),
    // The scenes are portrait; keep the building in this landscape frame.
    fit: BoxFit.cover,
    alignment: const Alignment(0, -.16),
    errorBuilder: (context, _, _) =>
        stage == 1 || stage > SarangchaeConstruction.stageCount
        ? ColoredBox(
            color: SoriSurfaces.of(context).surfaceAlt,
            child: const Center(child: Icon(Icons.home_work_outlined)),
          )
        : SarangchaeStageArtwork(
            construction: widget.construction,
            earnedStageCount: stage - 1,
            sequence: stage - 1,
          ),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final type = SoriTextTheme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final copy = hanokRuinResultCopy(
      t,
      widget.stage,
      construction: widget.construction,
      language: language,
    )!;
    final before = _picture(widget.stage);
    final after = _material(widget.stage);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final done = _controller.isCompleted;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                t.hanokMomentTitle,
                style: type.h2,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: Spacing.md),
            Semantics(
              image: true,
              label: hanokRuinMaterialCopy(t, widget.stage).$1,
              child: ExcludeSemantics(
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Visibility(
                        visible: !done,
                        maintainState: true,
                        child: before,
                      ),
                      FadeTransition(opacity: _after, child: after),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: Spacing.md),
            // The space is reserved from the start so nothing jumps.
            Visibility(
              visible: done,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    container: true,
                    child: Column(
                      children: [
                        Text(
                          copy.term,
                          key: const ValueKey('hanok-moment-term'),
                          locale: const Locale('ko'),
                          style: type.koDisplay,
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          copy.gloss,
                          style: type.gloss,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: Spacing.sm),
                        Text(
                          t.hanokMomentBody,
                          style: type.body,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  SoriButton.filled(
                    key: const ValueKey('hanok-moment-open'),
                    label: t.soriStageOpenHanok,
                    fullWidth: true,
                    onTap: widget.onOpenHanok,
                  ),
                ],
              ),
            ),
            SoriButton.ghost(
              key: const ValueKey('hanok-moment-dismiss'),
              label: done ? t.btnClose : t.btnSkip,
              fullWidth: true,
              onTap: widget.onDismiss,
            ),
          ],
        );
      },
    );
  }
}
