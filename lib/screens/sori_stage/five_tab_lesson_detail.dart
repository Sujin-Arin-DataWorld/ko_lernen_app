import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';

import '../../widgets/sori/pressable.dart';
import '../../widgets/sori/button.dart';

import '../../features/study_library/typed_study_bookmark_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/scenario.dart';
import '../../services/catalog_history_lease.dart';
import '../../services/scenario_loader.dart';
import '../../widgets/five_tab_artwork.dart';
import '../../widgets/sori/speakable.dart';
import '../../widgets/sori/toast.dart';
import 'previously_learned_phrase.dart';

/// These two illustrations belong to specific lines in the shipped A1 corpus.
/// A sample is never used as a selection, completion or previous expression.
class FiveTabLessonExample {
  static const marketId = 'mart_grocery';
  static const hearingId = 'bakery_payment_bag';
  const FiveTabLessonExample._(
    this.scene,
    this.phrase,
    this.hearing,
    this.choices,
  );
  final Scenario scene;
  final PreviouslyLearnedPhrase phrase;
  final bool hearing;
  final List<({LocalizedText text, bool correct})> choices;

  static Future<FiveTabLessonExample?> load({required bool hearing}) async {
    final id = hearing ? hearingId : marketId;
    final scenarios = await ScenarioLoader.loadLevel(LearnerLevel.a1);
    final scene = scenarios.where((s) => s.id == id).firstOrNull;
    if (scene == null || scene.dialog.isEmpty) return null;
    final line = scene.dialog.first;
    if (line.ko.trim().isEmpty) return null;
    final choices = <({LocalizedText text, bool correct})>[];
    if (hearing) {
      final quest = scene.quests
          .where(
            (q) =>
                q.type == QuestType.hoerverstehen &&
                q.data['audioKo'] == line.ko,
          )
          .firstOrNull;
      final options = quest?.data['options'];
      final correct = quest?.data['correctIndex'];
      if (options is! List ||
          correct is! int ||
          correct < 0 ||
          correct >= options.length) {
        return null;
      }
      // The authored screen uses the bakery's third option followed by its
      // correct answer. Correctness still comes from the current quest data.
      final distractor =
          options
              .asMap()
              .entries
              .where((e) => e.key != correct && e.key == 2)
              .firstOrNull ??
          options.asMap().entries.where((e) => e.key != correct).firstOrNull;
      if (distractor == null) return null;
      for (final index in [distractor.key, correct]) {
        final option = options[index];
        if (option is! Map<String, dynamic>) return null;
        choices.add((
          text: LocalizedText.fromJson(option),
          correct: index == correct,
        ));
      }
    }
    return FiveTabLessonExample._(
      scene,
      PreviouslyLearnedPhrase.fromLine(scene, line),
      hearing,
      choices,
    );
  }
}

class FiveTabLessonDetail extends StatefulWidget {
  const FiveTabLessonDetail({
    super.key,
    required this.phrase,
    required this.tabIndex,
    required this.onTabSelected,
    this.example,
    this.previouslyLearned = false,
    this.openSession,
    this.openCatalog,
  });
  final PreviouslyLearnedPhrase phrase;
  final FiveTabLessonExample? example;
  final bool previouslyLearned;
  final int tabIndex;
  final ValueChanged<int> onTabSelected;
  final Future<void> Function(BuildContext)? openSession;
  final Future<void> Function(BuildContext)? openCatalog;

  @override
  State<FiveTabLessonDetail> createState() => _FiveTabLessonDetailState();
}

class _FiveTabLessonDetailState extends State<FiveTabLessonDetail>
    with WidgetsBindingObserver {
  final _store = TypedStudyBookmarkStore.production();
  final _lease = CatalogHistoryLease.capture();
  bool _saving = false;
  bool? _answer;
  int? _speech;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _stop() {
    final speech = _speech;
    if (speech != null) {
      _speech = null;
      unawaited(SoriSpeech.stopIfRequestCurrent(speech));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  Future<void> _listen() async {
    if (!_lease.isCurrent) return;
    final request = SoriSpeech.speak(
      widget.phrase.text.ko,
      voice: widget.phrase.voice,
    );
    _speech = SoriSpeech.speechRequestGeneration;
    final played = await request;
    if (mounted && !played && SoriSpeech.speechRequestGeneration == _speech) {
      soriToast(context, AppL10n.of(context).listeningTtsFailedTitle);
    }
  }

  Future<void> _bookmark(bool saved, String lang) async {
    if (_saving || !_lease.isCurrent) return;
    final p = widget.phrase;
    final t = AppL10n.of(context);
    setState(() => _saving = true);
    try {
      final result = saved
          ? await _store.remove(p.key)
          : await _store.upsert(
              TypedStudyBookmark(
                key: p.key,
                primaryText: p.text.ko,
                secondaryText: p.text.pick(lang),
                secondaryLanguage: lang,
                sourceUnitId: p.sourceId,
              ),
            );
      if (mounted &&
          _lease.isCurrent &&
          (result == TypedStudyBookmarkMutationResult.blockedCorrupt ||
              result ==
                  TypedStudyBookmarkMutationResult.blockedFutureVersion)) {
        soriToast(context, t.studyLibraryBookmarkWriteBlocked);
      }
    } catch (_) {
      if (mounted && _lease.isCurrent) {
        soriToast(context, t.studyLibraryBookmarkWriteError);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _leave(Future<void> Function(BuildContext) open) async {
    _stop();
    await open(context);
    if (mounted) setState(() {});
  }

  // Only print an original image-text layer when the actual corpus string
  // still matches the approved layer. Translations and revised text stay live.
  static const _authoredLines = {
    '307cf999b0c0b925133d41e171475d4df9a72c02ac0d256650d79da27dcb3aed':
        'p1-art-marketko',
    'b2bf48f639f6847d1bad65c4fa8d7d247204a5c1c90a7ab2f29e031b6bde23de':
        'p1-art-marketde',
    '7bde35cfeffd3ecd92307b04de1c6bd021bc14991a99844b0974b3964f72f327':
        'p1-art-hearingde',
    'a35e77e2286871833f9bcc4874f9c53467bdff6e1ef4b71c197dd29a4f3304de':
        'p1-art-alternative',
  };

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final example = widget.example;
    final hearing = example?.hearing == true;
    final art =
        example != null && MediaQuery.textScalerOf(context).scale(16) <= 18;
    final illustratedHeading = art && lang == 'de';
    final phrase = widget.phrase;
    final bookmarks = _store.read();
    final saved = bookmarks.bookmarks.any((b) => b.key == phrase.key);
    final bookmarkLabel = saved
        ? t.studyLibraryRemoveBookmark
        : t.studyLibrarySaveBookmark;
    final title = example?.scene.title.pick(lang) ?? t.fiveTabsPrevious;
    Widget line(String value, double scale) {
      final layer = art
          ? _authoredLines[sha256.convert(utf8.encode(value)).toString()]
          : null;
      return layer == null
          ? Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            )
          : SizedBox.fromSize(
              size:
                  switch (layer) {
                    'p1-art-marketko' => const Size(412, 97),
                    'p1-art-marketde' => const Size(343, 76),
                    'p1-art-alternative' => const Size(390, 74),
                    _ => const Size(390, 26),
                  } *
                  scale,
              child: FiveTabDetailIllustration(
                assetId: layer,
                semanticLabel: value,
                fit: BoxFit.fill,
              ),
            );
    }

    return FiveTabDetailSurface(
      tabIndex: widget.tabIndex,
      onTabSelected: widget.onTabSelected,
      onBack: () => Navigator.pop(context),
      heading: illustratedHeading
          ? FiveTabDetailIllustration(
              assetId: hearing ? 'p1-art-hearingtitle' : 'p1-art-markettitle',
              fit: BoxFit.fill,
              semanticLabel: hearing ? t.btnHoeren : title,
            )
          : null,
      headingArtSize: hearing
          ? const Size(266, 86.5)
          : const Size(357.6, 129.76),
      trailing: IconButton(
        key: const ValueKey('five-tab-detail-bookmark'),
        tooltip: bookmarkLabel,
        onPressed: _saving || bookmarks.needsQuarantine
            ? null
            : () => _bookmark(saved, lang),
        icon: saved
            ? const Icon(Icons.favorite, color: Color(0xff94372c))
            : const SizedBox.square(
                dimension: 32,
                child: FiveTabDetailIllustration(assetId: 'p1-art-heart'),
              ),
      ),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final scale = bounds.maxWidth / 510.88;
          final caption = Text(
            widget.previouslyLearned ? t.fiveTabsPrevious : t.fiveTabsExample,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          );
          final listen = TextButton.icon(
            key: const ValueKey('five-tab-detail-listen'),
            onPressed: _listen,
            icon: const Icon(Icons.volume_up_outlined),
            label: Text(t.btnHoeren),
          );
          return ListView(
            padding: EdgeInsets.fromLTRB(12 * scale, 0, 12 * scale, 16),
            children: [
              if (!illustratedHeading)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      hearing ? t.btnHoeren : title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
              if (example != null) ...[
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: 22 * scale),
                  child: Center(child: caption),
                ),
                Center(
                  child: SizedBox(
                    width: 429.12 * scale,
                    height: (hearing ? 268.16 : 294.12) * scale,
                    child: SoriPressable(
                      onTap: _listen,
                      child: FiveTabDetailIllustration(
                        assetId: hearing
                            ? 'p1-art-hearingart'
                            : 'p1-art-marketart',
                        fit: BoxFit.fill,
                        semanticLabel: t.btnHoeren,
                      ),
                    ),
                  ),
                ),
              ],
              SizedBox(
                height: math.max(48.0, (hearing ? 40 : 81) * scale),
                child: Center(child: listen),
              ),
              if (!hearing) ...[
                SoriPressable(
                  onTap: _listen,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(child: line(phrase.text.ko, scale)),
                  ),
                ),
                SizedBox(height: 19 * scale),
                SoriPressable(
                  onTap: _listen,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(child: line(phrase.text.pick(lang), scale)),
                  ),
                ),
              ],
              if (hearing && example != null) ...[
                if (art && lang == 'de')
                  Center(
                    child: Transform.translate(
                      offset: Offset(
                        0,
                        -((48 - 40 * scale).clamp(0.0, 8 * scale)).toDouble(),
                      ),
                      child: SizedBox(
                        width: 292 * scale,
                        height: 32 * scale,
                        child: FiveTabDetailIllustration(
                          assetId: 'p1-art-question',
                          semanticLabel: t.fiveTabsHearingQuestion,
                        ),
                      ),
                    ),
                  )
                else
                  Text(t.fiveTabsHearingQuestion, textAlign: TextAlign.center),
                for (final (index, choice) in example.choices.indexed) ...[
                  SizedBox(height: (index == 0 ? 39 : 78) * scale),
                  SoriButton.ghost(
                    onTap: () => setState(() => _answer = choice.correct),
                    label: choice.text.pick(lang),
                    textRole: SoriButtonTextRole.learning,
                    surfaceBuilder: (_, _) => ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      child: line(choice.text.pick(lang), scale),
                    ),
                  ),
                ],
                if (_answer != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _answer! ? t.questCorrect : t.questWrong,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              if (widget.openSession case final open?)
                SoriButton.filled(
                  onTap: () => _leave(open),
                  label: t.courseMissionStartPractice,
                ),
              if (widget.openCatalog case final open?)
                SoriButton.ghost(
                  onTap: () => _leave(open),
                  label: hearing
                      ? t.fiveTabsAllListening
                      : t.fiveTabsAllScenarios,
                ),
              SoriButton.ghost(
                onTap: () => _leave(
                  (c) => Navigator.pushNamed<void>(c, '/study-library'),
                ),
                label: t.studyLibraryAppBarTitle,
              ),
            ],
          );
        },
      ),
    );
  }
}
