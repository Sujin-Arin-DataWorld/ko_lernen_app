import '../../services/haptic_service.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/scenario.dart';
import '../../services/sound_service.dart';
import '../../widgets/sori/speakable.dart';
import '../../widgets/sori/tokens.dart';
import '../../widgets/sori/scenario_c.dart';
import 'quest_content.dart';
import 'quest_flow.dart';
import 'quest_layout.dart';
import 'quest_models.dart';
import 'quest_text.dart';

/// Art des Fehlers beim Zusammensetzen — steuert das gezielte Feedback.
enum SatzError { none, order, particle, tooMany, tooFew, word }

/// Satz-bauen-Quest (문장 짓기): aus durcheinandergewürfelten Wort-Kacheln
/// den koreanischen Satz **selbst zusammensetzen** — produktives Üben statt
/// Erkennen. Die Zielsätze stammen aus den echten `speaker:"user"`-Zeilen der
/// Szenarien (KO/DE/EN bereits muttersprachlich vorhanden).
///
/// data-Schema:
/// ```json
/// {
///   "targetKo": "아이스 아메리카노 톨 사이즈로 주세요.",
///   "promptDe": "Einen Iced Americano in Tall, bitte.",
///   "promptEn": "One iced Americano, tall, please.",
///   "distractors": ["주문", "포장", "아메리카노"],
///   "audioKo": "아이스 아메리카노 톨 사이즈로 주세요."   // optional
/// }
/// ```
class SatzBauenQuest extends StatefulWidget {
  final Map<String, dynamic> data;
  final void Function(QuestResult) onComplete;
  final VoidCallback? onAttempt;
  final VoidCallback? onContinue;
  final bool isLast;
  final bool showMascot;
  final bool compact;
  final bool showSpeedControl;
  final bool allowDontKnow;
  final String? promptSpeaker;
  final SoriQuestCorrectFeedback correctFeedback;

  const SatzBauenQuest({
    super.key,
    required this.data,
    required this.onComplete,
    this.onAttempt,
    this.onContinue,
    this.isLast = false,
    this.showMascot = false,
    this.compact = false,
    this.showSpeedControl = true,
    this.allowDontKnow = false,
    this.promptSpeaker,
    this.correctFeedback = const SoriQuestCorrectFeedback(),
  });

  @override
  State<SatzBauenQuest> createState() => _SatzBauenQuestState();

  // ── Reine Logik (testbar, keine UI) ──────────────────────────────────

  /// Entfernt führende/abschließende Satzzeichen und trimmt einen Token.
  static String normalizeToken(String t) => normalizeQuestWordToken(t);

  /// Zerlegt einen koreanischen Satz in vergleichbare Wort-Tokens (어절).
  static List<String> tokenize(String sentence) => questWordTokens(sentence);

  /// Returns the terminal question/exclamation mark taught as its own tile.
  static String? terminalPunctuation(String sentence) {
    return RegExp(r'([?!])\s*$').firstMatch(sentence.trim())?.group(1);
  }

  /// The punctuation tile is required exactly once and only at the end.
  static bool hasCorrectTerminalPunctuation(
    List<String> assembled,
    String targetKo,
  ) {
    final expected = terminalPunctuation(targetKo);
    final punctuationCount = assembled
        .where((token) => token == '?' || token == '!')
        .length;
    if (expected == null) {
      return punctuationCount == 0;
    }
    return punctuationCount == 1 &&
        assembled.isNotEmpty &&
        assembled.last == expected;
  }

  /// True, wenn die zusammengesetzten Tokens (in Reihenfolge) dem Ziel
  /// entsprechen. Satzzeichen/Leerraum werden ignoriert.
  static bool isCorrectOrder(List<String> assembled, String targetKo) {
    final target = tokenize(targetKo);
    if (target.isEmpty || !hasQuestAnswerText(targetKo)) {
      return false;
    }
    final got = assembled
        .map(normalizeToken)
        .where((t) => t.isNotEmpty)
        .toList();
    if (got.length != target.length) {
      return false;
    }
    for (var i = 0; i < target.length; i++) {
      if (got[i] != target[i]) {
        return false;
      }
    }
    return true;
  }

  /// Index der ersten falschen/fehlenden Position (für Fehler-Hinweis),
  /// oder -1 wenn alles korrekt.
  static int firstMismatch(List<String> assembled, String targetKo) {
    final target = tokenize(targetKo);
    final got = assembled.map(normalizeToken).toList();
    for (var i = 0; i < target.length; i++) {
      if (i >= got.length || got[i] != target[i]) {
        return i;
      }
    }
    return got.length > target.length ? target.length : -1;
  }

  /// Bekannte Partikel (조사) — längste zuerst, für die Stamm-Extraktion.
  static const List<String> josaSuffixes = [
    '에서',
    '까지',
    '부터',
    '으로',
    '이랑',
    '한테',
    '에게',
    '처럼',
    '보다',
    '마다',
    '밖에',
    '조차',
    '마저',
    '이나',
    '이요',
    '은',
    '는',
    '이',
    '가',
    '을',
    '를',
    '에',
    '도',
    '만',
    '의',
    '랑',
    '과',
    '와',
    '로',
    '나',
    '요',
  ];

  /// Entfernt eine abschließende Partikel (조사) → Wortstamm.
  static String stripJosa(String token) {
    for (final p in josaSuffixes) {
      if (token.length > p.length && token.endsWith(p)) {
        return token.substring(0, token.length - p.length);
      }
    }
    return token;
  }

  /// Diagnostiziert die ART des Fehlers für gezieltes Feedback.
  /// Korrekte Eingaben liefern immer [SatzError.none] (keine Falsch-Diagnose).
  static SatzError diagnose(List<String> assembled, String targetKo) {
    if (isCorrectOrder(assembled, targetKo)) {
      return SatzError.none;
    }
    final target = tokenize(targetKo);
    final got = assembled
        .map(normalizeToken)
        .where((t) => t.isNotEmpty)
        .toList();
    if (got.length > target.length) {
      return SatzError.tooMany;
    }
    if (got.length < target.length) {
      return SatzError.tooFew;
    }
    // Gleiche Länge: Reihenfolge, Partikel oder falsches Wort?
    final sortedGot = [...got]..sort();
    final sortedTarget = [...target]..sort();
    var sameMultiset = true;
    for (var i = 0; i < sortedGot.length; i++) {
      if (sortedGot[i] != sortedTarget[i]) {
        sameMultiset = false;
        break;
      }
    }
    if (sameMultiset) {
      return SatzError.order;
    }
    final diffs = <int>[];
    for (var i = 0; i < target.length; i++) {
      if (got[i] != target[i]) {
        diffs.add(i);
      }
    }
    if (diffs.length == 1) {
      final stemGot = stripJosa(got[diffs.first]);
      final stemTarget = stripJosa(target[diffs.first]);
      if (stemGot.isNotEmpty && stemGot == stemTarget) {
        return SatzError.particle;
      }
    }
    return SatzError.word;
  }
}

/// Eine Kachel mit stabiler Identität (erlaubt doppelte Wörter).
class _Tile {
  final int id;
  final String text;
  const _Tile(this.id, this.text);
}

class _SatzBauenQuestState extends State<SatzBauenQuest> {
  final List<_Tile> _bank = [];
  final List<_Tile> _answer = [];

  int _tries = 0;
  String? _punct;
  bool _completed = false;
  bool _wrong = false; // letzte Prüfung war falsch → Hinweis anzeigen
  int _mismatchIdx = -1;
  SatzError _diag = SatzError.none;

  String get _targetKo => (widget.data['targetKo'] as String?) ?? '';
  String get _promptDe => (widget.data['promptDe'] as String?) ?? '';
  String get _promptEn => (widget.data['promptEn'] as String?) ?? '';
  String get _audioKo => (widget.data['audioKo'] as String?) ?? '';

  @override
  void initState() {
    super.initState();
    if (!_hasContent) {
      return;
    }
    final tokens = SatzBauenQuest.tokenize(_targetKo);
    final distractors = <String>{};
    for (final phrase
        in (widget.data['distractors'] as List? ?? const [])
            .whereType<String>()) {
      final token = SatzBauenQuest.tokenize(phrase)
          .where(
            (word) => !tokens.contains(word) && !distractors.contains(word),
          )
          .firstOrNull;
      if (token != null) distractors.add(token);
    }

    _punct = SatzBauenQuest.terminalPunctuation(_targetKo);
    final all = <String>[
      ...tokens,
      ...distractors,
      if (_punct != null) _punct!,
    ];
    // Deterministisch mischen (stabil pro Quest, variiert je Satz).
    final rng = math.Random(_targetKo.hashCode);
    for (var i = all.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = all[i];
      all[i] = all[j];
      all[j] = tmp;
    }
    for (var i = 0; i < all.length; i++) {
      _bank.add(_Tile(i, all[i]));
    }

    // 듣고 푸는 문항인데 스피커를 매번 눌러야 해서 불편하다는 피드백(Jin,
    // 2026-08-12 실기기). 첫 프레임 뒤에 한 번 자동 재생하고, 다시 듣기 버튼은
    // 그대로 둔다 — 자동 재생은 놓치기 쉬우므로 대체가 아니라 추가다.
    //
    // initState 로 충분한 이유: 호스트가 문항마다 State 를 새로 만든다
    // (satz_arcade_screen.dart:260 `ValueKey('satz_${_roundId}_$_idx')`).
    // 여기에 걸면 문항 전환도 함께 커버되므로 didUpdateWidget 은 필요 없다.
    //
    // _playTts 가 아니라 speak 를 직접 부르는 것도 의도다 — 사용자가 누르지
    // 않았는데 햅틱이 울리면 오작동처럼 느껴진다.
    if (_audioKo.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _hasContent) {
          SoriSpeech.speak(_audioKo);
        }
      });
    }
  }

  String _prompt(String langCode) {
    if (langCode == 'en' && _promptEn.isNotEmpty) {
      return _promptEn;
    }
    return _promptDe.isNotEmpty ? _promptDe : _promptEn;
  }

  String _diagText(AppL10n t) {
    switch (_diag) {
      case SatzError.order:
        return t.questDiagOrder;
      case SatzError.particle:
        return t.questDiagParticle;
      case SatzError.tooMany:
      case SatzError.tooFew:
        return t.questDiagCount;
      case SatzError.word:
      case SatzError.none:
        return t.questDiagWord;
    }
  }

  void _placeTile(_Tile t) {
    if (_completed) {
      return;
    }
    HapticService.selectionClick();
    setState(() {
      _bank.remove(t);
      _answer.add(t);
      _wrong = false;
      _mismatchIdx = -1;
      _diag = SatzError.none;
    });
  }

  void _removeTile(_Tile t) {
    if (_completed) {
      return;
    }
    HapticService.selectionClick();
    setState(() {
      _answer.remove(t);
      _bank.add(t);
      _wrong = false;
      _mismatchIdx = -1;
      _diag = SatzError.none;
    });
  }

  Future<void> _check() async {
    if (_completed || _answer.isEmpty) {
      return;
    }
    widget.onAttempt?.call();
    final assembled = _answer.map((t) => t.text).toList();
    final punctuationOk = SatzBauenQuest.hasCorrectTerminalPunctuation(
      assembled,
      _targetKo,
    );

    final answers = [
      _targetKo,
      ...(widget.data['acceptedOrders'] as List? ?? const [])
          .whereType<String>(),
    ];
    if (punctuationOk &&
        answers.any(
          (answer) => SatzBauenQuest.isCorrectOrder(assembled, answer),
        )) {
      widget.correctFeedback.play(context);
      setState(() {
        _completed = true;
        _wrong = false;
        _mismatchIdx = -1;
      });
      widget.onComplete(QuestResult(passed: true, firstTry: _tries == 0));
      return;
    }

    // Falsch.
    SoundService.wrong();
    _tries++;
    final punctuationIndex = assembled.indexWhere(
      (token) => token == '?' || token == '!',
    );
    final mismatch = punctuationOk
        ? SatzBauenQuest.firstMismatch(assembled, _targetKo)
        : (punctuationIndex >= 0 ? punctuationIndex : assembled.length);
    final diag = punctuationOk
        ? SatzBauenQuest.diagnose(assembled, _targetKo)
        : SatzError.order;

    if (_tries >= 2) {
      // Richtige Lösung aufzeigen.
      final target = SatzBauenQuest.tokenize(_targetKo);
      setState(() {
        _answer
          ..clear()
          ..addAll([
            for (var i = 0; i < target.length; i++) _Tile(-1 - i, target[i]),
            if (_punct != null) _Tile(-1000, _punct!),
          ]);
        _bank.clear();
        _completed = true;
        _wrong = true;
        _mismatchIdx = -1;
      });
      widget.onComplete(const QuestResult(passed: false, firstTry: false));
    } else {
      setState(() {
        _wrong = true;
        _mismatchIdx = mismatch;
        _diag = diag;
      });
    }
  }

  void _revealAnswer() {
    if (_completed) return;
    widget.onAttempt?.call();
    HapticService.selectionClick();
    final target = SatzBauenQuest.tokenize(_targetKo);
    setState(() {
      _answer
        ..clear()
        ..addAll([
          for (var i = 0; i < target.length; i++) _Tile(-1 - i, target[i]),
          if (_punct != null) _Tile(-1000, _punct!),
        ]);
      _bank.clear();
      _completed = true;
      _wrong = true;
      _mismatchIdx = -1;
      _diag = SatzError.none;
    });
    widget.onComplete(const QuestResult(passed: false, firstTry: false));
  }

  bool get _hasContent =>
      hasPlayableQuestContent(QuestType.satzBauen, widget.data);

  @override
  Widget build(BuildContext context) {
    if (!_hasContent) {
      return const SoriQuestEmptyState();
    }
    final t = AppL10n.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final s = SoriSurfaces.of(context);

    final revealedOk = _completed && !_wrong;

    // 유한 높이에서는 문제 내용만 내부 스크롤하고 CTA는 엄지 영역에 고정한다.
    // 무한 높이 부모에서는 flex를 쓰지 않고 자연 높이로 흘려 기존 임베드 호출도
    // 안전하게 유지한다.
    final compactGap = widget.compact ? Spacing.sm : Spacing.md;
    final slotCount =
        SatzBauenQuest.tokenize(_targetKo).length + (_punct != null ? 1 : 0);

    final paper = ScenarioCTheme.of(context);
    final tray = SoriAnswerTray(
      minHeight: paper
          ? 56
          : widget.compact
          ? 72
          : 96,
      accent: revealedOk
          ? SoriColors.success
          : (_wrong ? SoriColors.danger : SoriColors.primary),
      slotCount: slotCount,
      tiles: [
        for (var i = 0; i < _answer.length; i++)
          _buildTile(
            _answer[i],
            s,
            inAnswer: true,
            highlightWrong: _wrong && i == _mismatchIdx,
            highlightOk: revealedOk,
          ),
      ],
    );
    final bank = LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            paper || constraints.maxWidth < SoriBreakpoints.narrowPhone ? 3 : 4;
        if (_bank.isEmpty) {
          return const SizedBox.shrink();
        }
        const gridSpacing = 12.0;
        final tileWidth =
            (constraints.maxWidth - gridSpacing * (columns - 1)) / columns;
        final tileHeight = paper
            ? _bank.fold<double>(48, (height, tile) {
                final painter = TextPainter(
                  text: TextSpan(
                    text: tile.text,
                    style: ScenarioC.korean.copyWith(fontSize: 21),
                  ),
                  textDirection: TextDirection.ltr,
                  textScaler: MediaQuery.textScalerOf(context),
                )..layout(maxWidth: tileWidth - 24);
                return math.max(height, painter.height + 30);
              })
            : math.max(48.0, tileWidth / 1.9);
        return GridView.count(
          crossAxisCount: columns,
          mainAxisExtent: tileHeight,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: gridSpacing,
          crossAxisSpacing: gridSpacing,
          children: [
            for (final tile in _bank)
              _buildTile(tile, s, inAnswer: false, expand: true),
          ],
        );
      },
    );
    final instruction = widget.data['matchRecordingOrder'] == true
        ? t.questRebuildRecordingInstruction
        : t.questSatzBauenInstruction;
    final exerciseBody = Semantics(
      label: paper && widget.compact
          ? '${t.questBuildAnswerLabel}. $instruction'
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SoriPromptCard(
            key: const ValueKey('quest-prompt-card'),
            sentence: _prompt(langCode),
            speakText: _audioKo.isEmpty ? null : _audioKo,
            compact: widget.compact,
            speaker: widget.promptSpeaker,
          ),
          SizedBox(height: paper ? 8 : SoriGaps.questionToOptions),
          if (!paper || !widget.compact) ...[
            Text(
              t.questBuildAnswerLabel,
              style: SoriTextTheme.of(context).label.copyWith(color: s.text),
            ),
            const SizedBox(height: Spacing.xs),
            Text(
              instruction,
              style: SoriTextTheme.of(context).bodySmall
                  .copyWith(color: s.textMuted),
            ),
            SizedBox(height: compactGap),
          ],
          if (paper) ...[bank, const SizedBox(height: 8)],
          tray,
          if (_wrong && !_completed && _diag != SatzError.none)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _diagText(t),
                style: SoriTextTheme.of(context).label.copyWith(
                  color: s.brightness == Brightness.light
                      ? SoriColors.accent
                      : SoriColors.danger,
                ),
              ),
            )
          else if (!paper)
            SizedBox(height: widget.compact ? 20 : 24),
          if (!paper) ...[SizedBox(height: compactGap), bank],
        ],
      ),
    );
    final action = ScenarioQuestAction(
      canSubmit: _answer.isNotEmpty,
      onSubmit: _check,
      resolved: _completed ? !_wrong : null,
      onContinue: widget.onContinue,
      isLast: widget.isLast,
      pendingHint: _tries == 1 ? _diagText(t) : null,
      onDontKnow: widget.allowDontKnow ? _revealAnswer : null,
    );

    return QuestLayout(
      content: exerciseBody,
      action: action,
      gap: compactGap,
      contentAlignment: Alignment.center,
      showTtsSpeed: _audioKo.isNotEmpty && widget.showSpeedControl,
    );
  }

  Widget _buildTile(
    _Tile tile,
    SoriSurfaces _, {
    required bool inAnswer,
    bool highlightWrong = false,
    bool highlightOk = false,
    bool expand = false,
  }) {
    const scale = 1.0;

    return SoriWordTile(
      label: tile.text,
      scale: scale,
      compact: widget.compact,
      expand: expand,
      state: highlightWrong
          ? SoriWordTileState.wrong
          : highlightOk
          ? SoriWordTileState.correct
          : inAnswer
          ? SoriWordTileState.selected
          : SoriWordTileState.idle,
      onTap: () {
        if (inAnswer) {
          _removeTile(tile);
        } else {
          _placeTile(tile);
        }
      },
    );
  }
}
