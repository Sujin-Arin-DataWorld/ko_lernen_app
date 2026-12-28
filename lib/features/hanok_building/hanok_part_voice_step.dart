import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../widgets/sori/button.dart';
import '../../widgets/sori/speakable.dart';
import '../../widgets/sori/tokens.dart';

/// How the learner finished the step. Both are complete and worth the same;
/// never score, compare or gate on this value.
enum HanokPartVoiceChoice { said, listened }

/// "Say the word and the part is set": plays the Korean term of a stage, then
/// lets the learner confirm that they said it or only listened.
///
/// There is no microphone and no recognition here. The app has no on-device
/// speech recognition and its cloud assessment is switched off
/// (`freePronunciationAssessmentEnabled`), so the learner confirms for
/// themselves. Both buttons work immediately, also without sound.
///
/// ## Integration (Hanok tab)
///
/// Show it after the learner taps "build" and *before* the existing payment,
/// then run the unchanged build transaction in [onPlaced]:
///
/// ```dart
/// HanokPartVoiceStep(
///   key: ValueKey(stage.stageId),
///   term: stage.term,
///   gloss: stage.text('gloss', languageCode),
///   onPlaced: (_) => buildNextStage(), // existing YeopjeonService call
/// )
/// ```
///
/// * [onPlaced] fires at most once per state. Give each stage its own key, and
///   a new key to retry after a failed transaction.
/// * The widget never pays, stores or advances anything. Removing it without
///   [onPlaced] leaves everything as it was.
/// * It has no scroll view, surface or outer padding; inside a sheet use
///   `showSoriSheet`, which scrolls.
/// * Only show it when `showUnfinishedHanok` is on, like the rest of the tab.
class HanokPartVoiceStep extends StatefulWidget {
  const HanokPartVoiceStep({
    super.key,
    required this.term,
    required this.gloss,
    required this.onPlaced,
    this.playOnStart = true,
    this.speak,
  });

  final String term;
  final String gloss;
  final ValueChanged<HanokPartVoiceChoice> onPlaced;

  /// Plays the term once when the step appears.
  final bool playOnStart;

  /// Playback; returns false when no sound could be played. Defaults to
  /// [SoriSpeech.replay], which respects the learner's audio settings.
  final Future<bool> Function(String term)? speak;

  @override
  State<HanokPartVoiceStep> createState() => _HanokPartVoiceStepState();
}

class _HanokPartVoiceStepState extends State<HanokPartVoiceStep> {
  int _request = 0;
  bool _heard = false;
  bool _silent = false;
  bool _placed = false;

  @override
  void initState() {
    super.initState();
    if (widget.playOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_placed) {
          unawaited(_play());
        }
      });
    }
  }

  Future<void> _play() async {
    final request = ++_request;
    _heard = true;
    var played = false;
    try {
      played = await (widget.speak ?? SoriSpeech.replay)(widget.term);
    } catch (_) {
      // Sound is a help, never a condition.
    }
    // A replay cancels the previous request, which then reports false.
    if (mounted && request == _request) {
      setState(() => _silent = !played);
    }
  }

  void _place(HanokPartVoiceChoice choice) {
    if (_placed) {
      return;
    }
    setState(() => _placed = true);
    if (choice == HanokPartVoiceChoice.listened && !_heard) {
      unawaited(_play());
    }
    widget.onPlaced(choice);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final type = SoriTextTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Column(
            children: [
              Text(
                widget.term,
                key: const ValueKey('hanok-voice-term'),
                locale: const Locale('ko'),
                style: type.koDisplay,
                textAlign: TextAlign.center,
              ),
              Text(
                widget.gloss,
                style: type.gloss,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.ghost(
          key: const ValueKey('hanok-voice-play'),
          label: t.pronunciationListen,
          icon: Icons.volume_up_rounded,
          onTap: _placed ? null : () => unawaited(_play()),
        ),
        const SizedBox(height: Spacing.sm),
        Semantics(
          liveRegion: _silent,
          child: Text(
            _silent ? t.hanokVoiceNoSound : t.hanokVoicePrompt,
            key: const ValueKey('hanok-voice-hint'),
            style: type.body,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: Spacing.md),
        SoriButton.filled(
          key: const ValueKey('hanok-voice-said'),
          label: t.hanokVoiceSaid,
          fullWidth: true,
          onTap: _placed ? null : () => _place(HanokPartVoiceChoice.said),
        ),
        const SizedBox(height: Spacing.sm),
        SoriButton.filled(
          key: const ValueKey('hanok-voice-listened'),
          label: t.hanokVoiceListenOnly,
          fullWidth: true,
          onTap: _placed ? null : () => _place(HanokPartVoiceChoice.listened),
        ),
      ],
    );
  }
}
