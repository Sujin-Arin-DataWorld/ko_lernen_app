import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/pronunciation_playback.dart';
import '../services/pronunciation_recorder.dart';

/// One local recording per reply. Leaving the task drops the samples.
class CourseSpokenResponse extends StatefulWidget {
  const CourseSpokenResponse({
    super.key,
    required this.onResponse,
    this.onListenAgain,
    this.createRecorder = RecordPronunciationRecorder.new,
  });

  final ValueChanged<Uint8List?> onResponse;
  final VoidCallback? onListenAgain;
  final PronunciationRecorder Function() createRecorder;

  @override
  State<CourseSpokenResponse> createState() => _CourseSpokenResponseState();
}

class _CourseSpokenResponseState extends State<CourseSpokenResponse>
    with WidgetsBindingObserver {
  PronunciationRecorder? _recorder;
  StreamSubscription<Uint8List>? _stream;
  final _bytes = BytesBuilder();
  Timer? _timer;
  bool _busy = false;
  bool _error = false;
  int _epoch = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false && _recorder != null) {
      unawaited(_finish(discard: true));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _recorder != null) {
      unawaited(_finish(discard: true));
    }
  }

  Future<void> _start() async {
    final epoch = ++_epoch;
    final recorder = _recorder = widget.createRecorder();
    setState(() {
      _error = false;
      _busy = true;
    });
    widget.onResponse(null);
    try {
      if (!await recorder.requestPermission()) {
        throw StateError('Microphone permission denied');
      }
      if (epoch != _epoch) return;
      final stream = await recorder.startPcm16Stream();
      if (epoch != _epoch) return;
      _stream = stream.listen(
        (chunk) {
          if (epoch != _epoch) return;
          // Mono 16 kHz PCM16. Bound each turn to six minutes.
          if (_bytes.length + chunk.length > 6 * 60 * 32000) {
            unawaited(_finish());
            return;
          }
          _bytes.add(chunk);
        },
        onError: (Object _) => unawaited(_finish(discard: true)),
        onDone: () => unawaited(_finish()),
      );
      _timer = Timer(const Duration(minutes: 6), _finish);
      setState(() => _busy = false);
    } catch (_) {
      if (epoch == _epoch) await _finish(discard: true);
    }
  }

  Future<void> _finish({bool discard = false}) async {
    final recorder = _recorder;
    if (recorder == null) return;
    ++_epoch;
    _recorder = null;
    _timer?.cancel();
    final stream = _stream;
    _stream = null;
    final samples = _bytes.takeBytes();
    if (mounted) setState(() => _busy = true);
    try {
      await recorder.stop();
    } catch (_) {
      discard = true;
    } finally {
      unawaited(stream?.cancel().catchError((Object _) {}));
      unawaited(recorder.dispose().catchError((Object _) {}));
    }
    if (!mounted) return;
    final usable =
        !discard &&
        samples.length >= 2 &&
        samples.length.isEven &&
        samples.any((value) => value != 0);
    widget.onResponse(usable ? samples : null);
    setState(() {
      _error = !usable;
      _busy = false;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++_epoch;
    _timer?.cancel();
    unawaited(_stream?.cancel());
    unawaited(_recorder?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.phaseTaskRecordingNotice),
        if (widget.onListenAgain != null)
          TextButton(
            onPressed: _busy || _stream != null ? null : widget.onListenAgain,
            child: Text(t.btnHoeren),
          ),
        OutlinedButton.icon(
          icon: Icon(_stream == null ? Icons.mic : Icons.stop),
          onPressed: _busy ? null : (_stream == null ? _start : _finish),
          label: Text(_stream == null ? t.phaseTaskRecord : t.phaseTaskStop),
        ),
        if (_error) Text(t.phaseTaskError),
      ],
    );
  }
}

class CourseResponseReplay extends StatefulWidget {
  const CourseResponseReplay(this.samples, {super.key});
  final Uint8List samples;

  @override
  State<CourseResponseReplay> createState() => _CourseResponseReplayState();
}

class _CourseResponseReplayState extends State<CourseResponseReplay> {
  final _player = AudioplayersPronunciationPlayback();
  bool _playing = false;
  bool _failed = false;

  Future<void> _play() async {
    setState(() {
      _playing = true;
      _failed = false;
    });
    try {
      await _player.play(widget.samples);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _playing = false);
    }
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: _playing ? _player.stop : _play,
          icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
          label: Text(_playing ? t.pronunciationReplayStop : t.phaseTaskReplay),
        ),
        if (_failed) Text(t.pronunciationReplayUnavailable),
      ],
    );
  }
}
