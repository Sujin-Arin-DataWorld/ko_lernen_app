import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../services/course_study_progress.dart';
import '../services/pronunciation_recorder.dart';
import '../services/tts_service.dart';
import 'course_spoken_response.dart';
import 'course_visual_motion.dart';
import 'sori/button.dart';
import 'sori/quiz_choice.dart';
import 'sori/tokens.dart';
import 'sori/tts_unavailable_banner.dart';

typedef CourseStudySpeak = Future<bool> Function(
  CourseStudyAudio line,
  bool slow,
);

Future<bool> speakCourseStudyLine(CourseStudyAudio line, bool slow) =>
    TtsService.speak(
      line.textKo,
      voice: line.voice,
      rateMultiplier: line.rateMultiplier * (slow ? 0.65 : 1),
      completionTimeout: Duration(
        seconds: (30 + line.textKo.runes.length * 2).clamp(30, 900),
      ),
    );

class CourseStudyAudioButtons extends StatefulWidget {
  const CourseStudyAudioButtons({
    super.key,
    required this.lines,
    this.clipLabel,
    this.onHeard,
    this.speak = speakCourseStudyLine,
  });

  final List<CourseStudyAudio> lines;
  final String? clipLabel;
  final VoidCallback? onHeard;
  final CourseStudySpeak speak;

  @override
  State<CourseStudyAudioButtons> createState() =>
      _CourseStudyAudioButtonsState();
}

class _CourseStudyAudioButtonsState extends State<CourseStudyAudioButtons>
    with WidgetsBindingObserver {
  bool _playing = false;
  bool _failed = false;
  String? _playingSpeaker;
  int _playback = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = ModalRoute.isCurrentOf(context) ?? true;
    if (_playing && !visible) {
      _stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _playing) {
      _stop();
    }
  }

  void _stop() {
    _playback++;
    setState(() => _playing = false);
    unawaited(TtsService.stop());
  }

  Future<void> _play(bool slow) async {
    final playback = ++_playback;
    setState(() {
      _playing = true;
      _failed = false;
      _playingSpeaker = widget.lines.firstOrNull?.speaker;
    });
    bool heard = true;
    try {
      for (var index = 0; index < widget.lines.length; index++) {
        final line = widget.lines[index];
        if (line.speaker != _playingSpeaker) {
          setState(() => _playingSpeaker = line.speaker);
        }
        if (!await widget.speak(line, slow)) {
          heard = false;
          break;
        }
        if (!mounted || playback != _playback) {
          return;
        }
        if (line.pauseMs > 0 && index < widget.lines.length - 1) {
          await Future<void>.delayed(Duration(milliseconds: line.pauseMs));
        }
        if (!mounted || playback != _playback) {
          return;
        }
      }
    } catch (_) {
      heard = false;
    }
    if (!mounted || playback != _playback) {
      return;
    }
    setState(() {
      _failed = !heard;
      _playing = false;
    });
    if (heard) {
      widget.onHeard?.call();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playback++;
    if (_playing) {
      unawaited(TtsService.stop());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final unavailable = TtsService.unavailable.value;
    final label = _playing
        ? t.courseStudyStopAudio
        : _failed
        ? t.courseStudyRetrySound
        : t.btnHoeren;
    final icon = _playing
        ? Icons.stop_circle_outlined
        : Icons.volume_up_outlined;
    if (widget.clipLabel case final String clip) {
      return IconButton(
        tooltip: '$label · $clip',
        icon: Icon(_failed ? Icons.refresh : icon),
        onPressed: _playing ? _stop : () => _play(false),
      );
    }
    final speaker = _playing
        ? _playingSpeaker
        : widget.lines.firstOrNull?.speaker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (speaker != null &&
            widget.lines.any((line) => line.speaker != speaker)) ...[
          Text(
            t.courseStudySpeaker,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Semantics(
            container: true,
            liveRegion: true,
            label: speaker,
            localeForSubtree: const Locale('ko'),
            excludeSemantics: true,
            child: Text(speaker),
          ),
        ],
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.xs,
          children: [
            SoriButton.outlined(
              onTap: _playing ? _stop : () => _play(false),
              icon: icon,
              label: label,
            ),
            SoriButton.ghost(
              onTap: _playing ? null : () => _play(true),
              label: t.diktatListenSlow,
            ),
          ],
        ),
        if (_failed)
          Semantics(
            liveRegion: true,
            child: Text(
              unavailable == null
                  ? t.ttsUnavailableAudio
                  : TtsUnavailableBanner.messageFor(t, unavailable),
            ),
          ),
      ],
    );
  }
}

enum _AnswerPage { answer, compare, incorrect, review, correct }

class CourseStudyExercise extends StatefulWidget {
  const CourseStudyExercise({
    super.key,
    required this.item,
    required this.onRecord,
    required this.onNext,
    this.reviewLesson,
    this.resumeIncorrect = false,
    this.allowNextAfterReview = false,
    this.recordSpokenResponse = false,
    this.partnerCues,
    this.createRecorder = RecordPronunciationRecorder.new,
    this.speak = speakCourseStudyLine,
  });

  final CourseStudyItem item;
  final Future<bool> Function(CourseStudyOutcome) onRecord;
  final VoidCallback onNext;
  final String? reviewLesson;
  final bool resumeIncorrect;
  final bool allowNextAfterReview;
  final bool recordSpokenResponse;
  final List<CourseStudyAudio>? partnerCues;
  final PronunciationRecorder Function() createRecorder;
  final CourseStudySpeak speak;

  @override
  State<CourseStudyExercise> createState() => _CourseStudyExerciseState();
}

class _CourseStudyExerciseState extends State<CourseStudyExercise> {
  List<CourseStudyAudio> get _partner =>
      widget.partnerCues ?? widget.item.partnerAudio;
  final _text = TextEditingController();
  int? _choice;
  bool _heard = false;
  bool _saving = false;
  int _turn = 0;
  int _reviewTurn = 0;
  final _responses = <int, Uint8List>{};
  late _AnswerPage _page = widget.resumeIncorrect
      ? _AnswerPage.incorrect
      : _AnswerPage.answer;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() {
      _choice = null;
      _heard = false;
      _turn = 0;
      _reviewTurn = 0;
      _responses.clear();
      _text.clear();
      _page = _AnswerPage.answer;
    });
  }

  Future<void> _record(CourseStudyOutcome outcome) async {
    if (_saving) {
      return;
    }
    setState(() => _saving = true);
    final saved = await widget.onRecord(outcome);
    if (!mounted) {
      return;
    }
    setState(() {
      _saving = false;
      if (saved) {
        _page = outcome == CourseStudyOutcome.incorrect
            ? _AnswerPage.incorrect
            : _AnswerPage.correct;
      }
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final item = widget.item;
    if (item.kind == 'selfCheck') {
      if (_turn + 1 < _partner.length + (item.learnerOpens ? 1 : 0)) {
        setState(() {
          _turn++;
          _heard = false;
        });
        return;
      }
      setState(() => _page = _AnswerPage.compare);
      return;
    }
    final correct = item.kind == 'choice'
        ? _choice == item.answerIndex
        : item.accepted.any(
            (value) => _normalize(value) == _normalize(_text.text),
          );
    unawaited(
      _record(
        correct ? CourseStudyOutcome.correct : CourseStudyOutcome.incorrect,
      ),
    );
  }

  String _normalize(String value) =>
      unorm.nfc(value).trim().replaceAll(RegExp(r'\s+'), ' ');

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final item = widget.item;
    final lang = Localizations.localeOf(context).languageCode;
    final partnerIndex = _turn - (item.learnerOpens ? 1 : 0);
    final partner = _partner;
    final lines = partner.isNotEmpty && partnerIndex >= 0
        ? [partner[partnerIndex]]
        : item.audio;
    final listening = lines.isNotEmpty;
    final recorded =
        item.responseMode == 'recorded' ||
        (widget.recordSpokenResponse &&
            item.skill == 'speaking' &&
            item.kind == 'selfCheck');
    final moreTurns = _turn + 1 < partner.length + (item.learnerOpens ? 1 : 0);
    final spoken =
        !recorded &&
        item.kind == 'selfCheck' &&
        (item.responseMode == 'spoken' ||
            (item.responseMode == null &&
                (item.skill == 'speaking' || item.id == 'L00.G.sign1')));
    final byHand =
        item.kind == 'selfCheck' && item.responseMode == 'handwritten';
    final feedback = item.feedback.pick(lang);
    final dialogue = item.audio.map((turn) => turn.speaker).toSet().length > 1;
    final theme = Theme.of(context).textTheme;
    final responding = _page == _AnswerPage.answer;
    final showModel =
        _page == _AnswerPage.compare ||
        _page == _AnswerPage.review ||
        _page == _AnswerPage.correct;
    final canAnswer =
        (!listening || _heard) &&
        (item.kind == 'choice'
            ? _choice != null
            : recorded
            ? _responses.containsKey(_turn)
            : spoken || byHand || _text.text.trim().isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(item.prompt.pick(lang), style: theme.titleLarge),
        if (item.sourceAnimation case final String asset) ...[
          const SizedBox(height: Spacing.md),
          CourseVisualMotion(asset: asset, description: item.sourceKo),
        ] else if (item.sourceKo.isNotEmpty) ...[
          const SizedBox(height: Spacing.md),
          Text(t.courseStudySource, style: theme.labelLarge),
          if (item.sourceImage case final String asset) ...[
            const SizedBox(height: Spacing.sm),
            Image.asset(asset, fit: BoxFit.contain, excludeFromSemantics: true),
            const SizedBox(height: Spacing.sm),
          ],
          SelectableText(item.sourceKo, style: theme.titleMedium),
        ],
        const SizedBox(height: Spacing.lg),
        if (partner.isNotEmpty && responding)
          Text(
            '${_turn + 1} / ${partner.length + (item.learnerOpens ? 1 : 0)}',
          ),
        if (listening && responding && (!recorded || !_heard)) ...[
          Text(t.courseStudyListenFirst),
          CourseStudyAudioButtons(
            key: ValueKey('${item.id}.$_turn'),
            lines: lines,
            speak: widget.speak,
            onHeard: () => setState(() => _heard = true),
          ),
          const SizedBox(height: Spacing.sm),
        ],
        if (responding) ...[
          if (item.kind == 'choice')
            for (final (index, label) in item.choices.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Spacing.compact),
                child: QuizChoice(
                  text: label,
                  isCorrect: index == item.answerIndex,
                  isSelected: _choice == index,
                  idleBorderColor: _choice == index
                      ? Theme.of(context).colorScheme.primary
                      : null,
                  semanticTapEnabled: true,
                  onSelected: _saving || listening && !_heard
                      ? null
                      : () => setState(() => _choice = index),
                ),
              )
          else if (recorded && (!listening || _heard))
            CourseSpokenResponse(
              key: ValueKey('${item.id}.response.$_turn'),
              createRecorder: widget.createRecorder,
              onListenAgain: listening
                  ? () => setState(() {
                      _heard = false;
                      _responses.remove(_turn);
                    })
                  : null,
              onResponse: (samples) => setState(() {
                if (samples == null) {
                  _responses.remove(_turn);
                } else {
                  _responses[_turn] = samples;
                }
              }),
            )
          else if (!recorded && !spoken && !byHand)
            TextField(
              controller: _text,
              enabled: !_saving && (!listening || _heard),
              minLines: 1,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: t.courseStudyAnswer,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
          const SizedBox(height: Spacing.md),
          SoriButton.filled(
            onTap: canAnswer && !_saving ? _submit : null,
            label: moreTurns
                ? t.btnNext
                : spoken
                ? t.courseStudySpoken
                : item.kind == 'selfCheck'
                ? t.courseStudyCompare
                : t.btnSubmit,
          ),
        ],
        if (_page == _AnswerPage.incorrect) ...[
          Semantics(
            liveRegion: true,
            child: Text(t.vocabPackRecallIncorrect, style: theme.titleMedium),
          ),
          const SizedBox(height: Spacing.md),
          SoriButton.filled(
            onTap: () => setState(() => _page = _AnswerPage.review),
            label: t.courseStudyReview,
          ),
        ],
        if (showModel) ...[
          if (_page == _AnswerPage.correct && item.kind != 'selfCheck')
            Semantics(
              liveRegion: true,
              child: Text(t.questCorrect, style: theme.titleMedium),
            ),
          if (_page == _AnswerPage.compare) Text(t.courseStudySelfNote),
          if (_page == _AnswerPage.review && _choice != null) ...[
            Text(t.courseStudyAnswer, style: theme.labelLarge),
            SelectableText(item.choices[_choice!]),
          ],
          if (_responses.isNotEmpty) ...[
            if (_responses.length > 1)
              DropdownButton<int>(
                value: _reviewTurn,
                items: [
                  for (final turn in _responses.keys)
                    DropdownMenuItem(
                      value: turn,
                      child: Text('${t.courseStudyAnswer} ${turn + 1}'),
                    ),
                ],
                onChanged: (value) => setState(() => _reviewTurn = value!),
              ),
            CourseResponseReplay(
              _responses[_reviewTurn]!,
              key: ValueKey(_reviewTurn),
            ),
          ],
          if (_text.text.trim().isNotEmpty && _page == _AnswerPage.compare) ...[
            const SizedBox(height: Spacing.md),
            Text(t.courseStudyAnswer, style: theme.labelLarge),
            SelectableText(_text.text.trim()),
          ],
          if (_page == _AnswerPage.review && widget.reviewLesson != null) ...[
            Text(t.courseStudyReviewTitle, style: theme.titleMedium),
            SelectableText(widget.reviewLesson!),
          ],
          if (item.modelKo.isNotEmpty) ...[
            const SizedBox(height: Spacing.md),
            Text(t.courseStudyModel, style: theme.labelLarge),
            SelectableText(item.modelKo, style: theme.titleMedium),
          ],
          if (listening || partner.isNotEmpty) ...[
            const SizedBox(height: Spacing.md),
            Text(t.courseStudyTranscript, style: theme.labelLarge),
            SelectableText(
              (partner.isEmpty ? item.audio : partner)
                  .map(
                    (line) =>
                        (dialogue || partner.isNotEmpty) &&
                            line.speaker.isNotEmpty
                        ? '${line.speaker} · ${line.textKo}'
                        : line.textKo,
                  )
                  .join('\n'),
            ),
            CourseStudyAudioButtons(
              lines: partner.isEmpty ? item.audio : partner,
              speak: widget.speak,
            ),
          ] else if (item.modelAudio.isNotEmpty)
            CourseStudyAudioButtons(
              lines: item.modelAudio,
              speak: widget.speak,
            ),
          if (feedback.isNotEmpty) ...[
            const SizedBox(height: Spacing.md),
            Text(feedback),
          ],
          for (final criterion in item.criteriaFor(lang)) Text('• $criterion'),
          const SizedBox(height: Spacing.lg),
          if (_page == _AnswerPage.review) ...[
            SoriButton.filled(onTap: _retry, label: t.courseStudyReturn),
            if (widget.allowNextAfterReview)
              SoriButton.ghost(onTap: widget.onNext, label: t.btnNext),
          ] else if (_page == _AnswerPage.compare) ...[
            SoriButton.filled(
              onTap: _saving
                  ? null
                  : () => _record(CourseStudyOutcome.selfChecked),
              label: t.courseStudySelfChecked,
            ),
            SoriButton.ghost(onTap: _saving ? null : _retry, label: t.btnRetry),
          ] else
            SoriButton.filled(onTap: widget.onNext, label: t.btnNext),
        ],
      ],
    );
  }
}
