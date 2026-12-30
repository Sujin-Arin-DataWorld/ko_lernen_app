import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../services/audio_policy.dart';
import '../../services/diagnostics_service.dart';
import '../../services/haptic_service.dart';
import '../../widgets/sori/tiger_video.dart' show TigerStageVideo;
import '../../widgets/sori/video_lease.dart';
import 'hanok_ruin_scene.dart';

/// The rebuilt gate: one take from the path, through the doorway, to the yard.
///
/// The still is the first frame of the film and the film ends on the view of
/// the yard picture below, so neither end shows a cut. Without a decoder, or
/// when it is not ready in time, the still simply fades into the yard.
class HanokRuinGateScene extends StatefulWidget {
  const HanokRuinGateScene({
    super.key,
    required this.opening,
    required this.onOpened,
    required this.semanticLabel,
  });

  static const film = 'assets/video/hanok/gate_open.mp4';

  /// The last second already shows the yard and dissolves into its picture.
  static const dissolve = Duration(milliseconds: 550);

  /// How long an opening waits for the decoder before it goes on without it.
  static const patience = Duration(milliseconds: 1500);

  /// Touch follows the sound: ring, bolt, first give, stop.
  static const _touch = <(int, Future<void> Function())>[
    (1420, HapticService.lightImpact),
    (1700, HapticService.mediumImpact),
    (2060, HapticService.lightImpact),
    (4160, HapticService.heavyImpact),
  ];

  /// Starts the film. The scene stays as a still while this is false.
  final bool opening;

  /// Called once, when the yard may take over.
  final VoidCallback onOpened;
  final String semanticLabel;

  @override
  State<HanokRuinGateScene> createState() => _HanokRuinGateSceneState();
}

class _HanokRuinGateSceneState extends State<HanokRuinGateScene> {
  late final VideoLeaseEligibilityBinding _eligibility;
  late final VideoLeaseRequest<VideoPlayerController> _lease;
  VideoPlayerController? _video;
  Timer? _wait;
  int _touched = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _eligibility = VideoLeaseEligibilityBinding(onChanged: _sync);
    _lease = soriVideoLease.register(
      asset: HanokRuinGateScene.film,
      eligible: false,
      prepare: (video) => video.setVolume(
        AudioPolicy.instance.volumeFor(SoundChannel.cinematic),
      ),
      onGranted: _granted,
      onRevoked: _revoked,
      onFailed: (error, stack) => unawaited(
        DiagnosticsService.reportSwallowed(
          'hanok_gate.film',
          StateError(error.runtimeType.toString()),
          stack,
        ),
      ),
    );
    if (widget.opening) {
      _open();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _eligibility.attach(context);
    _sync();
  }

  @override
  void didUpdateWidget(covariant HanokRuinGateScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.opening && !oldWidget.opening) {
      _open();
    } else if (!widget.opening && oldWidget.opening) {
      // A reset during the walk closes the gate again.
      _wait?.cancel();
      _done = false;
      _touched = 0;
      final video = _video;
      if (video != null) {
        unawaited(video.pause());
        unawaited(video.seekTo(Duration.zero));
      }
      _sync();
    }
  }

  void _sync() {
    if (mounted) {
      _lease.setEligible(
        !_done &&
            _eligibility.isEligible(
              context,
              videoReady: TigerStageVideo.videoReady,
            ),
      );
    }
  }

  void _granted(VideoPlayerController video) {
    _video = video..addListener(_tick);
    if (!mounted) {
      return;
    }
    setState(() {});
    if (widget.opening && !_done) {
      _wait?.cancel();
      unawaited(video.play());
    }
  }

  void _revoked() {
    _video?.removeListener(_tick);
    _video = null;
    if (!mounted) {
      return;
    }
    setState(() {});
    if (widget.opening) {
      _finish();
    }
  }

  void _open() {
    final video = _video;
    if (video != null) {
      unawaited(video.play());
    } else if (!TigerStageVideo.videoReady) {
      scheduleMicrotask(_finish);
    } else {
      _wait = Timer(HanokRuinGateScene.patience, _finish);
    }
  }

  void _tick() {
    final value = _video?.value;
    if (value == null || _done || !widget.opening) {
      return;
    }
    final now = value.position.inMilliseconds;
    const touch = HanokRuinGateScene._touch;
    while (_touched < touch.length && now >= touch[_touched].$1) {
      unawaited(touch[_touched].$2());
      _touched += 1;
    }
    if (value.hasError ||
        (value.duration > Duration.zero &&
            value.position >=
                value.duration - HanokRuinGateScene.dissolve)) {
      _finish();
    }
  }

  void _finish() {
    if (_done || !mounted || !widget.opening) {
      return;
    }
    _done = true;
    _wait?.cancel();
    widget.onOpened();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _video?.removeListener(_tick);
    _eligibility.disposeBinding();
    unawaited(_lease.release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    return Semantics(
      container: true,
      image: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        key: const ValueKey('hanok-ruin-gate-skip'),
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.opening ? _finish : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const HanokRuinStill(name: 'g0'),
            if (video != null && widget.opening)
              ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: HanokRuinPicture.alignment,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: video.value.size.width,
                    height: video.value.size.height,
                    child: VideoPlayer(video),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
