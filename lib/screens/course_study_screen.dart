import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/course_study_catalog.dart';
import '../services/course_activity_scope.dart';
import '../services/course_study_progress.dart';
import '../services/decoration_reward_service.dart';
import '../services/storage_service.dart';
import '../services/workbook_chest_coins.dart';
import '../services/yeopjeon_service.dart';
import '../widgets/course_cloze_game_button.dart';
import '../widgets/course_reading_cards.dart';
import '../widgets/course_sentence_game_button.dart';
import '../widgets/course_study_exercise.dart';
import '../widgets/course_unit_words.dart';
import '../widgets/course_objective_practice.dart';
import '../widgets/sori/app_bar.dart';
import '../widgets/sori/button.dart';
import '../widgets/sori/progress.dart';
import '../widgets/sori/responsive.dart';
import '../widgets/sori/screen_background.dart';
import '../widgets/sori/toast.dart';
import '../widgets/sori/tokens.dart';

enum _StudyPage {
  library,
  story,
  assemble,
  lesson,
  exercise,
  gate,
  result,
  finished,
}

class CourseStudyScreen extends StatefulWidget {
  const CourseStudyScreen({
    super.key,
    this.practice = false,
    this.freePractice = false,
    this.unitId,
    this.speak = speakCourseStudyLine,
  });

  final bool practice;
  final bool freePractice;
  final String? unitId;
  final CourseStudySpeak speak;

  @override
  State<CourseStudyScreen> createState() => _CourseStudyScreenState();
}

class _CourseStudyScreenState extends State<CourseStudyScreen> {
  var _store = CourseStudyProgressStore();
  CourseStudyCatalog? _catalog;
  CourseStudyProgress? _progress;
  CourseStudyLevel? _level;
  CourseStudyUnit? _unit;
  _StudyPage _page = _StudyPage.library;
  bool _requested = false;
  bool _loadError = false;
  bool _saving = false;
  bool _practiceMissed = false;
  bool _practiceChecked = false;
  bool _hasWorkbookCoins = false;
  int _itemIndex = 0;
  bool get _optional => widget.freePractice || widget.practice;
  bool get _isGate => _unit == null;
  List<CourseStudyItem> get _items => _unit?.items ?? _level!.gate.items;
  String get _lang => Localizations.localeOf(context).languageCode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requested) {
      _requested = true;
      _load();
    }
  }

  Future<void> _load() async {
    final bundle = DefaultAssetBundle.of(context);
    try {
      if (!_store.isCurrent) {
        _store = CourseStudyProgressStore();
      }
      final catalog = _catalog ?? await CourseStudyCatalog.load(bundle);
      final progress = widget.freePractice
          ? null
          : widget.practice
          ? await _store.load(catalog)
          : await _store.loadDailyPlan(catalog);
      if (!mounted) {
        return;
      }
      setState(() {
        _catalog = catalog;
        _progress = progress;
        _loadError = false;
        _openEntry();
      });
      if (!_optional) await _refreshChestReceipt();
    } catch (_) {
      if (mounted) {
        setState(() => _loadError = true);
      }
    }
  }

  Future<void> _refreshChestReceipt() async {
    try {
      final pending = await WorkbookChestCoins.pending();
      if (mounted && _store.isCurrent) {
        setState(() => _hasWorkbookCoins = pending.isNotEmpty);
      }
    } on Object {
      // Reward state must not prevent reopening the lesson.
    }
  }

  void _openEntry() {
    final requested = widget.unitId;
    if (_optional) {
      final unit = requested == null ? null : _catalog!.unit(requested);
      if (unit != null &&
          (widget.freePractice || _progress!.gameUnitIds.contains(unit.id))) {
        _selectUnit(unit);
      } else {
        _page = _StudyPage.library;
      }
      return;
    }
    _resume();
  }

  void _resume() {
    final progress = _progress!;
    if (progress.currentGateId case final String id) {
      _selectGate(_catalog!.level(id)!);
    } else if (progress.currentUnitId case final String id) {
      final unit = _catalog!.unit(id)!;
      _selectUnit(unit);
      if (id == 'L00.U01' && !progress.storyCompleted) {
        _page = _StudyPage.story;
      } else if (progress.introduced(id)) {
        _startItems();
      }
    } else {
      _page = _StudyPage.finished;
    }
  }

  void _selectUnit(CourseStudyUnit unit) {
    _unit = unit;
    _level = _catalog!.level(unit.id.split('.').first);
    _itemIndex = 0;
    _practiceMissed = false;
    _practiceChecked = false;
    _page = _StudyPage.lesson;
  }

  void _selectGate(CourseStudyLevel level) {
    _unit = null;
    _level = level;
    _itemIndex = 0;
    _page = _StudyPage.gate;
  }

  CourseStudyOutcome? _previous(CourseStudyItem item) {
    if (_optional) {
      return null;
    }
    return _isGate
        ? _progress!.gateCheck(_level!.id, item.id)
        : _progress!.check(_unit!.id, item.id);
  }

  void _startItems() {
    if (_isGate && !_optional && _progress!.gateReadyToFinish(_level!.id)) {
      _page = _StudyPage.result;
      return;
    }
    _itemIndex = _items.indexWhere((item) {
      final previous = _previous(item);
      return previous == null || previous == CourseStudyOutcome.incorrect;
    });
    _page = _itemIndex < 0 ? _StudyPage.result : _StudyPage.exercise;
  }

  Future<bool> _save(Future<CourseStudyProgress> Function() write) async {
    if (_saving) {
      return false;
    }
    final t = AppL10n.of(context);
    setState(() => _saving = true);
    try {
      final progress = await write();
      if (!mounted) {
        return false;
      }
      setState(() => _progress = progress);
      return true;
    } catch (_) {
      if (mounted) {
        if (!_store.isCurrent) {
          setState(() => _loadError = true);
        }
        soriToast(context, t.courseCheckpointSaveError);
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _finishStory() async {
    if (!_optional && !await _save(() => _store.completeStory(_catalog!))) {
      return;
    }
    if (mounted) {
      setState(() => _selectUnit(_catalog!.levels.first.units.first));
    }
  }

  Future<void> _startUnit() async {
    if (!_optional &&
        !await _save(() => _store.introduce(_catalog!, _unit!.id))) {
      return;
    }
    if (mounted) {
      setState(_startItems);
    }
  }

  Future<bool> _record(CourseStudyOutcome outcome) async {
    if (widget.freePractice) {
      return true;
    }
    final item = _items[_itemIndex];
    if (widget.practice) {
      if (outcome == CourseStudyOutcome.incorrect) {
        final saved = await _save(
          () => _store.recordGame(_catalog!, _unit!.id, correct: false),
        );
        if (saved) {
          _practiceMissed = true;
        }
        return saved;
      }
      if (outcome == CourseStudyOutcome.correct) {
        _practiceChecked = true;
      }
      if (!_practiceMissed &&
          _practiceChecked &&
          _itemIndex == _items.length - 1) {
        return _save(
          () => _store.recordGame(_catalog!, _unit!.id, correct: true),
        );
      }
      return true;
    }
    final unitId = _isGate ? null : _unit!.id;
    final wasFinished = unitId != null && _progress!.studied(unitId);
    final saved = await _save(
      () => _isGate
          ? _store.recordGateItem(_catalog!, _level!.id, item.id, outcome)
          : _store.recordCheck(_catalog!, _unit!.id, item.id, outcome),
    );
    if (saved &&
        unitId != null &&
        !wasFinished &&
        _progress!.studied(unitId) &&
        _store.isCurrent) {
      await YeopjeonService.recoverConfirmedLearningRewards();
      await _refreshChestReceipt();
    }
    return saved;
  }

  void _next() {
    setState(() {
      _itemIndex++;
      while (_isGate && !_optional && _itemIndex < _items.length) {
        final previous = _previous(_items[_itemIndex]);
        if (previous == null || previous == CourseStudyOutcome.incorrect) {
          break;
        }
        _itemIndex++;
      }
      _page = _itemIndex < _items.length
          ? _StudyPage.exercise
          : _StudyPage.result;
    });
  }

  Future<void> _continue() async {
    if (_optional) {
      setState(() => _page = _StudyPage.library);
      return;
    }
    if (_isGate &&
        !await _save(() => _store.finishGate(_catalog!, _level!.id))) {
      return;
    }
    if (mounted) {
      setState(_resume);
    }
  }

  Future<void> _visit(String route, {Object? arguments}) async {
    // The pushed route can change the current lesson or account.
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    if (mounted) {
      await _load();
    }
  }

  ({String route, Object arguments})? get _dailyPractice {
    final progress = _progress;
    final plan = progress?.dailyPlan;
    if (_optional || plan == null) return null;
    return switch (plan.practice) {
      'wordChain' when Storage.lastWordChainWinDay != plan.day => (
        route: '/kkeunmari',
        arguments: CourseActivityMode.free,
      ),
      'dailyChallenge' when Storage.dailyChallengeLastDone != plan.day => (
        route: '/daily',
        arguments: CourseActivityMode.free,
      ),
      final id
          when progress!.gameUnitIds.contains(id) &&
              !progress.practicedToday(id) =>
        (route: '/course/practice', arguments: id),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final media = MediaQuery.of(context);
    final title = widget.freePractice
        ? t.hangulCheckModePractice
        : widget.practice
        ? t.courseStudyGames
        : t.courseStudyTitle;
    final insideLibrary = _optional && _page != _StudyPage.library;
    void returnToLibrary() {
      if (!_saving) {
        setState(() => _page = _StudyPage.library);
      }
    }

    return PopScope(
      canPop: !insideLibrary,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && insideLibrary) {
          returnToLibrary();
        }
      },
      child: Scaffold(
        appBar: SoriAppBar(
          title: title,
          leading: insideLibrary
              ? BackButton(onPressed: returnToLibrary)
              : null,
          textScale: media.textScaler.scale(1),
          viewportWidth: media.size.width,
          locale: Localizations.localeOf(context),
          actions: [
            PopupMenuButton<String>(
              onSelected: _visit,
              itemBuilder: (_) => [
                if (_optional)
                  PopupMenuItem(
                    value: '/course/study',
                    child: Text(t.courseStudyStartNext),
                  ),
                if (!widget.practice)
                  PopupMenuItem(
                    value: '/course/practice',
                    child: Text(t.courseStudyGames),
                  ),
                if (!widget.freePractice)
                  PopupMenuItem(
                    value: '/course/free-practice',
                    child: Text(t.courseStudyBrowse),
                  ),
                PopupMenuItem(
                  value: '/course/legacy-path',
                  child: Text(t.courseStudyLegacy),
                ),
              ],
            ),
          ],
        ),
        body: SoriScreenBackground(
          child: SafeArea(
            top: false,
            child: _loadError
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.loadErrorTryAgain),
                        SoriButton.outlined(onTap: _load, label: t.btnRetry),
                      ],
                    ),
                  )
                : _catalog == null
                ? Center(
                    child: SoriLoadingIndicator(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  )
                : SoriContentClamp(
                    maxWidth: 620,
                    base: Spacing.page,
                    builder: (context, padding) => SingleChildScrollView(
                      key: ValueKey((_page, _unit?.id, _level?.id, _itemIndex)),
                      padding: padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _body(t),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(AppL10n t) {
    final styles = SoriTextTheme.of(context);
    switch (_page) {
      case _StudyPage.library:
        return _library(t);
      case _StudyPage.story:
        return [
          _StoryRecall(
            story: _catalog!.story,
            onNext: () => setState(() => _page = _StudyPage.assemble),
          ),
        ];
      case _StudyPage.assemble:
        return [
          _StoryAssembly(
            story: _catalog!.story,
            onNext: _saving ? null : _finishStory,
          ),
        ];
      case _StudyPage.lesson:
        final unit = _unit!;
        return [
          Text(_level!.title.pick(_lang), style: styles.eyebrow),
          Text(unit.title.pick(_lang), style: styles.h1),
          if (_progress?.legacyPractice(unit.id).isNotEmpty ?? false)
            Text(t.courseStudyLegacyPractice, style: styles.caption),
          const SizedBox(height: Spacing.lg),
          SelectableText(unit.lesson.pick(_lang), style: styles.taskBody),
          if (unit.lessonAudio.isNotEmpty) ...[
            const SizedBox(height: Spacing.md),
            CourseStudyAudioButtons(
              lines: unit.lessonAudio,
              speak: widget.speak,
            ),
          ],
          CourseReadingCards(readings: unit.reading, speak: widget.speak),
          if (unit.sentenceGame.isNotEmpty) ...[
            const SizedBox(height: Spacing.content),
            Text(t.courseStudyExamples, style: styles.h3),
            for (final example in unit.sentenceGame) ...[
              const SizedBox(height: Spacing.sm),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      example.targetKo,
                      style: styles.taskTitle,
                    ),
                  ),
                  CourseStudyAudioButtons(
                    clipLabel: example.targetKo,
                    lines: [CourseStudyAudio(example.targetKo)],
                    speak: widget.speak,
                  ),
                ],
              ),
              Text(
                _lang == 'de' ? example.promptDe : example.promptEn,
                style: styles.body,
              ),
            ],
          ],
          CourseUnitWords(
            unitId: unit.id,
            showGames: _canPlay(unit),
            speak: widget.speak,
          ),
          CourseAllocatedVocabulary(unit: unit),
          if (unit.objectivePractice.isNotEmpty)
            CourseObjectivePractice(unit: unit, speak: widget.speak),
          const SizedBox(height: Spacing.content),
          SoriButton.filled(
            onTap: _saving ? null : _startUnit,
            label: t.courseStudyStartExercise,
          ),
          if (_canPlay(unit)) ...[
            if (unit.sentenceGame.isNotEmpty) _gameButton(unit),
            if (unit.clozeGame.isNotEmpty)
              CourseClozeGameButton(items: unit.clozeGame),
          ],
        ];
      case _StudyPage.gate:
        return [
          Text(_level!.title.pick(_lang), style: styles.eyebrow),
          Text(t.courseStudyGate, style: styles.h1),
          const SizedBox(height: Spacing.lg),
          Text(t.courseStudyCheckpointsScope, style: styles.body),
          const SizedBox(height: Spacing.lg),
          SoriButton.filled(
            onTap: () => setState(_startItems),
            label: t.courseMissionBriefCheckpointCta,
          ),
        ];
      case _StudyPage.exercise:
        final item = _items[_itemIndex];
        final stage = _isGate
            ? t.courseStudyGate
            : switch (item.role) {
                'recall' => t.courseStudyRecall,
                'transfer' => t.courseStudyTransfer,
                'review' => t.reviewHubTitle,
                _ => t.courseMissionStartPractice,
              };
        return [
          Text(
            _unit?.title.pick(_lang) ?? _level!.title.pick(_lang),
            style: styles.eyebrow,
          ),
          Text(stage, style: styles.h1),
          Text(
            t.courseStudyCount(_itemIndex + 1, _items.length),
            style: styles.meta,
          ),
          const SizedBox(height: Spacing.sm),
          SoriProgressBar(value: _itemIndex / _items.length),
          const SizedBox(height: Spacing.content),
          CourseStudyExercise(
            key: ValueKey(item.id),
            speak: widget.speak,
            item: item,
            onRecord: _record,
            onNext: _next,
            reviewLesson: _unit?.lesson.pick(_lang),
            resumeIncorrect: _previous(item) == CourseStudyOutcome.incorrect,
            allowNextAfterReview:
                _isGate &&
                (item.id.startsWith('L00.G.dict') ||
                    item.id.startsWith('L00.G.sound')),
          ),
        ];
      case _StudyPage.result:
        if (_isGate &&
            !_optional &&
            !_progress!.gateReadyToFinish(_level!.id)) {
          return [
            Text(t.courseStudyGate, style: styles.h1),
            SoriButton.filled(
              onTap: () => setState(_startItems),
              label: t.courseStudyCheckpointRetry,
            ),
          ];
        }
        return [
          Text(
            _unit?.title.pick(_lang) ?? _level!.title.pick(_lang),
            style: styles.eyebrow,
          ),
          Text(
            _optional
                ? t.courseStudyCompletedPractice
                : _isGate
                ? t.courseStudyGateDone
                : t.courseStudySavedReview,
            style: styles.h1,
          ),
          const SizedBox(height: Spacing.lg),
          SoriButton.filled(
            onTap: _saving ? null : _continue,
            label: _optional
                ? t.hangulStartChooseLesson
                : t.courseStudyStartNext,
          ),
          if (_dailyPractice case final practice?)
            SoriButton.outlined(
              label: t.homeTodayReviewAction,
              onTap: () =>
                  _visit(practice.route, arguments: practice.arguments),
            ),
          if (!_optional &&
              (_hasWorkbookCoins ||
                  DecorationRewardService.openableBoxCount() > 0))
            SoriButton.outlined(
              label: t.najeonChestOpen,
              onTap: () async {
                await Navigator.of(context).pushNamed('/bojagi');
                await _refreshChestReceipt();
              },
            ),
          if (!_isGate && _canPlay(_unit!)) ...[
            if (_unit!.sentenceGame.isNotEmpty) _gameButton(_unit!),
            if (_unit!.clozeGame.isNotEmpty)
              CourseClozeGameButton(items: _unit!.clozeGame),
          ],
        ];
      case _StudyPage.finished:
        return [
          Text(t.courseStudyFinished, style: styles.h1),
          SoriButton.ghost(
            onTap: () => _visit('/course/free-practice'),
            label: t.courseStudyBrowse,
          ),
        ];
    }
  }

  bool _canPlay(CourseStudyUnit unit) =>
      widget.freePractice || _progress!.gameUnitIds.contains(unit.id);

  Widget _gameButton(CourseStudyUnit unit) {
    final session = _store;
    return CourseSentenceGameButton(
      items: unit.sentenceGame,
      onResult: widget.freePractice
          ? null
          : (correct) async {
              if (mounted && identical(session, _store) && session.isCurrent) {
                final saved = await _save(
                  () =>
                      session.recordGame(_catalog!, unit.id, correct: correct),
                );
                if (!saved) {
                  throw StateError('Course sentence result could not be saved');
                }
              }
            },
    );
  }

  List<Widget> _library(AppL10n t) {
    final styles = SoriTextTheme.of(context);
    if (!widget.freePractice) {
      final ids = _progress!.gameUnitIds;
      return [
        Text(t.courseStudyGames, style: styles.h1),
        if (ids.isEmpty) ...[
          const SizedBox(height: Spacing.md),
          Text(t.courseStudyGamesEmpty),
          SoriButton.filled(
            onTap: () => _visit('/course/study'),
            label: t.hangulStartBeginLesson,
          ),
        ],
        for (final id in ids) _unitTile(_catalog!.unit(id)!),
        const Divider(),
        SoriButton.ghost(
          onTap: () => _visit('/course/free-practice'),
          label: t.courseStudyBrowse,
        ),
      ];
    }
    return [
      Text(t.courseStudyBrowse, style: styles.h1),
      const SizedBox(height: Spacing.sm),
      Text(t.courseStudyFreeNote, style: styles.body),
      const SizedBox(height: Spacing.lg),
      for (final level in _catalog!.levels)
        ExpansionTile(
          key: PageStorageKey(level.id),
          title: Text(level.title.pick(_lang)),
          children: [
            if (level.id == 'L00')
              ListTile(
                title: Text(t.courseStudyStory),
                leading: const Icon(Icons.menu_book),
                onTap: () => setState(() {
                  _level = level;
                  _page = _StudyPage.story;
                }),
              ),
            for (final unit in level.units) _unitTile(unit),
            ListTile(
              title: Text(t.courseStudyGate),
              leading: const Icon(Icons.flag_outlined),
              onTap: () => setState(() => _selectGate(level)),
            ),
          ],
        ),
    ];
  }

  Widget _unitTile(CourseStudyUnit unit) => ListTile(
    key: ValueKey(unit.id),
    title: Text(unit.title.pick(_lang)),
    subtitle: Text(unit.id),
    leading: Icon(
      (_progress?.studied(unit.id) ?? false)
          ? Icons.replay
          : Icons.menu_book_outlined,
    ),
    onTap: () => setState(() => _selectUnit(unit)),
  );
}

class _StoryRecall extends StatefulWidget {
  const _StoryRecall({required this.story, required this.onNext});
  final CourseStudyStory story;
  final VoidCallback onNext;
  @override
  State<_StoryRecall> createState() => _StoryRecallState();
}

class _StoryRecallState extends State<_StoryRecall> {
  bool _answered = false;
  bool _comparing = false;
  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final t = AppL10n.of(context);
    final style = SoriTextTheme.of(context);
    final story = widget.story;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.courseStudyStory, style: style.h1),
        for (final paragraph in story.text[lang] ?? story.text['en']!) ...[
          const SizedBox(height: Spacing.md),
          Text(paragraph, style: style.body),
        ],
        const SizedBox(height: Spacing.content),
        Text(story.recall.pick(lang), style: style.taskTitle),
        const SizedBox(height: Spacing.sm),
        TextField(
          enabled: !_comparing,
          minLines: 1,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: t.courseStudyAnswer,
            border: const OutlineInputBorder(),
          ),
          onChanged: (text) =>
              setState(() => _answered = text.trim().isNotEmpty),
        ),
        const SizedBox(height: Spacing.md),
        if (!_comparing)
          SoriButton.filled(
            onTap: !_answered
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    setState(() => _comparing = true);
                  },
            label: t.courseStudyCompare,
          )
        else ...[
          Text(t.courseStudyModel, style: style.label),
          Text(story.example.pick(lang), style: style.body),
          const SizedBox(height: Spacing.lg),
          SoriButton.filled(onTap: widget.onNext, label: t.courseStudyAssemble),
        ],
      ],
    );
  }
}

class _StoryAssembly extends StatefulWidget {
  const _StoryAssembly({required this.story, required this.onNext});
  final CourseStudyStory story;
  final VoidCallback? onNext;
  @override
  State<_StoryAssembly> createState() => _StoryAssemblyState();
}

class _StoryAssemblyState extends State<_StoryAssembly> {
  int _placed = 0;
  bool _mistake = false;
  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final story = widget.story;
    final style = SoriTextTheme.of(context);
    final done = _placed == story.letters.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.courseStudyAssemble, style: style.h1),
        const SizedBox(height: Spacing.md),
        Text(
          story
              .assemblyPrompt(_placed)
              .pick(Localizations.localeOf(context).languageCode),
          style: style.body,
        ),
        const SizedBox(height: Spacing.content),
        Semantics(
          liveRegion: true,
          child: Center(
            child: Text(
              done ? story.firstSyllable : story.letters.take(_placed).join(),
              style: style.koDisplay,
            ),
          ),
        ),
        if (!done) ...[
          Text(t.courseStudyAssembleHint),
          Wrap(
            spacing: Spacing.md,
            children: [
              for (final (index, letter) in story.letters.indexed)
                SoriButton.outlined(
                  onTap: index < _placed
                      ? null
                      : () => setState(() {
                          _mistake = index != _placed;
                          if (!_mistake) {
                            _placed++;
                          }
                        }),
                  label: letter,
                  textStyle: style.h2,
                  textRole: SoriButtonTextRole.learning,
                ),
            ],
          ),
          if (_mistake)
            Semantics(
              liveRegion: true,
              child: Text(t.vocabPackRecallIncorrect),
            ),
        ] else ...[
          CourseStudyAudioButtons(
            lines: [CourseStudyAudio(story.firstSyllable)],
          ),
          const SizedBox(height: Spacing.lg),
          SoriButton.filled(
            onTap: widget.onNext,
            label: t.hangulStartBeginLesson,
          ),
        ],
      ],
    );
  }
}
