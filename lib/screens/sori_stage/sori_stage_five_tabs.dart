import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/hanok_release.dart';
import '../../data/sori_activity_catalog.dart';
import '../../features/dancheong/dancheong_catalog.dart';
import '../../features/dancheong/dancheong_screens.dart';
import '../../features/dancheong/dancheong_store.dart';
import '../../features/dancheong/dancheong_visitor_entry.dart';
import '../../features/spielprofil/spielprofil_draft.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/learner_level.dart';
import '../../models/personal_room.dart';
import '../../models/sarangchae_construction.dart';
import '../../models/sori_stage_progression.dart';
import '../../motion/transitions.dart';
import '../../services/account/cloud_write_session.dart';
import '../../services/auth_service.dart';
import '../../services/catalog_history_lease.dart';
import '../../services/local_data_lifetime.dart';
import '../../services/custom_pack_service.dart';
import '../../services/gye_service.dart';
import '../../services/learning_focus.dart';
import '../../services/mission_recommender.dart';
import '../../services/room_layout_service.dart';
import '../../services/storage_service.dart';
import '../../services/decoration_reward_service.dart';
import '../../services/today_learning_snapshot.dart';
import '../../services/vocab_pack_service.dart';
import '../../widgets/five_tab_artwork.dart';
import '../../widgets/sori/dialog.dart';
import '../../widgets/sori/free_room_layer.dart';
import '../../widgets/sori/level_filter_bar.dart';
import '../../widgets/sori/learning_focus.dart';
import '../../widgets/sori/sheet.dart';
import '../../widgets/sori/toast.dart';
import '../../widgets/sori/top_chrome.dart';
import '../../widgets/sori/yeopjeon_wallet_card.dart';
import '../hangul_start_screen.dart';
import 'five_tab_lesson_detail.dart';
import 'five_tab_reward_ledger.dart';
import 'daily_aufgaben.dart';
import 'previously_learned_phrase.dart';
import 'sori_stage_catalog_screen.dart';
import 'sori_stage_hanok_screen.dart';

/// The approved artwork supplies controls. Course launches, evidence, TTS,
/// membership, rewards and saved packs continue to use their existing owners.
class SoriStageFiveTabs extends StatefulWidget {
  const SoriStageFiveTabs({
    super.key,
    required this.tabIndex,
    required this.snapshot,
    required this.refreshGeneration,
    required this.continueKey,
    required this.onSelect,
    required this.onDetails,
    required this.onRefresh,
    required this.onReady,
  });

  final int tabIndex;
  final int refreshGeneration;
  final SoriStageProgressionSnapshot? snapshot;
  final Key continueKey;
  final ValueChanged<int> onSelect;
  final VoidCallback? onDetails;
  final VoidCallback onRefresh;
  final VoidCallback onReady;

  @override
  State<SoriStageFiveTabs> createState() => _SoriStageFiveTabsState();
}

class _SoriStageFiveTabsState extends State<SoriStageFiveTabs>
    with WidgetsBindingObserver {
  late Future<PreviouslyLearnedPhrase?> _history;
  Future<({int count, String? name})?>? _groups;
  bool _opening = false;
  Future<DailyAufgaben>? _daily;
  void _reloadDaily() {
    if (widget.tabIndex == 4) _daily = DailyAufgaben.load();
  }

  String _day = Storage.todayIso();
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _history = PreviouslyLearnedPhrase.load();
    if (widget.tabIndex == 3) _groups = _readMembership();
    _scheduleDayChange();
  }

  @override
  void didUpdateWidget(covariant SoriStageFiveTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    final refreshed = oldWidget.refreshGeneration != widget.refreshGeneration;
    if (refreshed || (widget.tabIndex == 0 && oldWidget.tabIndex != 0)) {
      _history = PreviouslyLearnedPhrase.load();
    }
    if (refreshed) {
      _groups = null;
      _reloadDaily();
    }
    if (widget.tabIndex == 3) _groups ??= _readMembership();
    if (oldWidget.tabIndex != widget.tabIndex) _scheduleDayChange();
  }

  void _scheduleDayChange() {
    _midnight?.cancel();
    _day = Storage.todayIso();
    if (widget.tabIndex != 4) return;
    _reloadDaily();
    final now = DateTime.now();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        if (mounted) setState(_scheduleDayChange);
      },
    );
  }

  Future<({int count, String? name})?> _readMembership() async {
    final lease = CatalogHistoryLease.capture();
    try {
      final ids = await GyeService.myGyeIdsFromServer();
      if (!lease.isCurrent) return null;
      final group = ids.isEmpty ? null : await GyeService.fetchGye(ids.first);
      return lease.isCurrent ? (count: ids.length, name: group?.name) : null;
    } catch (_) {
      // Cache-only and offline reads cannot establish an empty membership.
      return null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(_scheduleDayChange);
    }
  }

  @override
  void dispose() {
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  static const _activityIds = {
    'pronunciation': 'pronunciation',
    'vocab': 'vocab_packs',
    'listening': 'listening',
    'grammar': 'grammar',
    'scenarios': 'scenarios',
    'hangul': 'hangul',
    'dailyLetter': 'calligraphy',
    'review': 'srs',
    'wordbook': 'my_words',
    'smallTalk': 'smalltalk',
    'nuances': 'word_web',
    'syllables': 'syllable_cross',
    'initials': 'chosung',
    'cloze': 'cloze',
    'sentence': 'sentence_arcade',
    'pairs': 'speed_match',
    'wordChain': 'kkeunmari',
    'dailyChallenge': 'daily_game',
    'ownWords': 'custom_practice',
  };

  Future<void> _action(String action, PreviouslyLearnedPhrase? phrase) async {
    if (_opening || action == 'lantern') return;
    _opening = true;
    final scope = LearningFocusScope.maybeOf(context)!;
    final focus = scope.notifier!.value;
    final lease = CatalogHistoryLease.capture();
    final t = AppL10n.of(context);
    try {
      if (action.startsWith('level:')) {
        final level = LearnerLevel.fromCode(action.substring('level:'.length));
        if (level != null) await _chooseBrowseLevel(level, lease);
        return;
      }
      final activityId = _activityIds[action];
      if (activityId != null) {
        final activity = soriActivityCatalog.firstWhere(
          (entry) => entry.id == activityId,
        );
        final destination = TodayLearningDestination(
          route: activity.route,
          arguments: activity.arguments,
        );
        if ((action == 'listening' || action == 'scenarios') &&
            SoriLevelFilterBar.resolveStartLevel() == LearnerLevel.a1.code) {
          final hearing = action == 'listening';
          final example = await FiveTabLessonExample.load(hearing: hearing);
          if (!mounted ||
              !lease.isCurrent ||
              widget.tabIndex != SoriStageTab.learn.index) {
            return;
          }
          if (example != null) {
            await _pushDetail(
              '/lernen/example/${example.scene.id}',
              (context, onTabSelected) => FiveTabLessonDetail(
                tabIndex: widget.tabIndex,
                onTabSelected: onTabSelected,
                phrase: example.phrase,
                example: example,
                openSession: (c) => scope.open(
                  c,
                  TodayLearningDestination(
                    route: hearing ? '/listening/play' : '/scenario',
                    arguments: hearing ? example.scene : example.scene.id,
                  ),
                  activityId: activity.id,
                ),
                openCatalog: (c) =>
                    scope.open(c, destination, activityId: activity.id),
              ),
            );
            return;
          }
        }
        if (!mounted) return;
        await scope.open(context, destination, activityId: activity.id);
        return;
      }
      switch (action) {
        case 'continue':
          if (focus?.today.pick is! WorkbookPick &&
              focus?.today.showHangulA11 == true &&
              focus?.brief?.hasStarted != true) {
            await openHangulStartA11(context);
          } else if (focus != null && focus.ready) {
            await scope.open(context, focus.destination!, focus: focus);
          } else {
            widget.onRefresh();
            await scope.notifier!.refresh(force: true);
          }
        case 'previous':
          await _showPrevious(phrase, lease);
        case 'todayDetails':
          (widget.onDetails ?? widget.onRefresh)();
        case 'profile':
          await Navigator.pushNamed(context, '/profile');
        case 'settings':
          await Navigator.pushNamed(context, '/settings');
        case 'coins':
          await showSoriSheet<void>(
            context: context,
            maxTextScaleFactor: double.infinity,
            builder: (_) => const YeopjeonWalletCard(),
          );
          if (mounted) await SoriWalletScope.maybeOf(context)?.refresh();
        case 'capture':
          await Navigator.pushNamed(context, '/book');
          if (lease.isCurrent) {
            await Storage.recordCatalogActivity('book_capture', lease: lease);
          }
        case 'courses':
        case 'games':
          await _browse(
            action == 'courses' ? SoriStageTab.learn : SoriStageTab.games,
            scope,
          );
        case 'learningPath':
          final selected = await Navigator.pushNamed<int>(
            context,
            '/course/globe',
            arguments: focus?.today.pick is WorkbookPick
                ? (focus!.today.pick as WorkbookPick).stageId
                : _courseLevel(focus),
          );
          if (mounted && selected != null) widget.onSelect(selected);
        case 'hanok':
          await _showHanok();
        case 'room':
          await _showRoom();
        case 'hanokBook':
          await Navigator.pushNamed(context, '/bookshelf');
        case 'hanokQuests':
          await _showLedger(hanok: true);
        case 'gye':
          await Navigator.pushNamed(context, '/gye/hub');
        case 'gyeSolo':
          widget.onSelect(0);
        case 'dancheong':
        case 'dancheongPatterns':
          await Navigator.pushNamed(context, '/dancheong-studio');
        case 'dancheongArtworks':
          await Navigator.pushNamed(
            context,
            '/dancheong-studio',
            arguments: const DancheongStudioArgs(
              tab: DancheongStudioTab.artwork,
            ),
          );
        case 'dancheongEdit':
          final mayCreate =
              knownOwnedMotifs(Storage.earnedStamps).isNotEmpty &&
              DancheongStore().currentOwner().drafts.length < 30;
          await Navigator.pushNamed(
            context,
            mayCreate ? '/dancheong-studio/edit' : '/dancheong-studio',
            arguments: mayCreate
                ? DancheongEditorArgs(
                    template: DancheongVisitorEntry.pending()?.template,
                  )
                : const DancheongStudioArgs(),
          );
        case 'dailyQuests':
        case 'rewards':
          await _showLedger(hanok: false);
        case 'collection':
          if (DecorationRewardService.openableBoxCount() > 0) {
            await Navigator.pushNamed(context, '/bojagi');
          } else {
            await _showLedger(hanok: true);
          }
          if (mounted) {
            widget.onRefresh();
            setState(_reloadDaily);
          }
        case 'practice:cards':
        case 'practice:pairs':
        case 'practice:typing':
        case 'practice:quiz':
          await _choosePack(action, scope, lease);
      }
    } catch (_) {
      if (mounted && lease.isCurrent) soriToast(context, t.loadErrorTryAgain);
    } finally {
      _opening = false;
    }
  }

  Future<void> _chooseBrowseLevel(
    LearnerLevel picked,
    CatalogHistoryLease lease,
  ) async {
    if (SoriLevelFilterBar.resolveStartLevel() == picked.code) return;
    final t = AppL10n.of(context);
    final confirmed = await showSoriDialog<bool>(
      context: context,
      builder: (context) => SoriDialog(
        title: Text(t.settingsBrowseLevelTitle),
        content: Text('${picked.display}\n${t.settingsBrowseLevelDescription}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.btnCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.btnApply),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted || !lease.isCurrent) return;
    await Storage.setBrowseLevelCodeStrict(
      picked.code,
      assertCurrentWrite: () {
        if (!lease.isCurrent) throw const StaleLocalDataLifetimeException();
      },
    );
    if (mounted && lease.isCurrent) setState(() {});
  }

  Future<void> _browse(SoriStageTab tab, LearningFocusScope scope) {
    final t = AppL10n.of(context);
    final wallet = SoriWalletScope.maybeOf(context);
    return Navigator.of(context).push<void>(
      SoriTransitions.page<void>(
        (_) => SoriWalletScope(
          notifier: wallet,
          child: LearningFocusScope(
            controller: scope.notifier!,
            open: scope.open,
            child: Scaffold(
              appBar: AppBar(
                title: Text(
                  tab == SoriStageTab.learn
                      ? t.soriStageNavLearn
                      : t.soriStageNavGames,
                ),
              ),
              body: SoriStageCatalogScreen(tab: tab, initialShowAll: true),
            ),
          ),
        ),
        settings: RouteSettings(
          name: tab == SoriStageTab.learn
              ? '/lernen/catalog'
              : '/spiele/catalog',
        ),
      ),
    );
  }

  Future<void> _choosePack(
    String action,
    LearningFocusScope scope,
    CatalogHistoryLease lease,
  ) async {
    final (route, minimum) = switch (action) {
      'practice:cards' => ('/custom_pack/play', 1),
      'practice:pairs' => ('/custom_pack/matching', 2),
      'practice:typing' => ('/custom_pack/typing', 1),
      _ => ('/custom_pack/quiz', 4),
    };
    final packs = CustomPackService.getAll()
        .where((p) => p.words.length >= minimum)
        .toList();
    final t = AppL10n.of(context);
    final String? id;
    if (packs.length == 1) {
      id = packs.single.id;
    } else {
      id = await showSoriSheet<String>(
        context: context,
        maxTextScaleFactor: double.infinity,
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              t.fiveTabsChoosePack,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (packs.isEmpty) ...[
              Text(t.fiveTabsNeedWords(minimum)),
              ListTile(
                title: Text(t.bookshelfSectionCustomPacks),
                onTap: () => Navigator.pop(context, ''),
              ),
            ],
            for (final pack in packs)
              ListTile(
                title: Text(pack.displayName()),
                onTap: () => Navigator.pop(context, pack.id),
              ),
          ],
        ),
      );
    }
    if (!mounted || !lease.isCurrent || id == null) return;
    if (id.isEmpty) {
      await Navigator.pushNamed(context, '/my_words');
    } else {
      await scope.open(
        context,
        TodayLearningDestination(route: route, arguments: id),
        activityId: 'custom_practice',
      );
    }
  }

  Future<void> _pushDetail(
    String route,
    Widget Function(BuildContext, ValueChanged<int>) build,
  ) async {
    final owner = CatalogHistoryLease.capture();
    final selected = await Navigator.of(context).push<int>(
      SoriTransitions.page<int>(
        (detail) => ListenableBuilder(
          listenable: Listenable.merge([
            LocalDataLifetime.changes,
            cloudWriteSessionController.changes,
          ]),
          builder: (context, _) => owner.isCurrent
              ? build(context, (i) => Navigator.pop(detail, i))
              : Scaffold(appBar: AppBar(), body: const SizedBox.shrink()),
        ),
        settings: RouteSettings(name: route),
      ),
    );
    if (mounted && selected != null) widget.onSelect(selected);
  }

  Future<void> _showPrevious(
    PreviouslyLearnedPhrase? phrase,
    CatalogHistoryLease lease,
  ) async {
    if (phrase == null) {
      await Navigator.pushNamed(context, '/hanok/practice');
      return;
    }
    final illustrated = switch (phrase.sourceId) {
      FiveTabLessonExample.marketId => await FiveTabLessonExample.load(
        hearing: false,
      ),
      FiveTabLessonExample.hearingId => await FiveTabLessonExample.load(
        hearing: true,
      ),
      _ => null,
    };
    if (!mounted ||
        !lease.isCurrent ||
        widget.tabIndex != SoriStageTab.today.index) {
      return;
    }
    await _pushDetail(
      '/heute/previous',
      (context, onTabSelected) => FiveTabLessonDetail(
        tabIndex: widget.tabIndex,
        onTabSelected: onTabSelected,
        phrase: phrase,
        example: illustrated?.phrase.key == phrase.key ? illustrated : null,
        previouslyLearned: true,
      ),
    );
  }

  Future<void> _showLedger({required bool hanok}) {
    final wallet = SoriWalletScope.maybeOf(context);
    return _pushDetail(
      '/belohnungen/ledger',
      (context, onTabSelected) => FiveTabRewardLedger(
        tabIndex: widget.tabIndex,
        onTabSelected: onTabSelected,
        initialHanok: hanok,
        initialQuests: widget.snapshot?.quests,
        wallet: wallet,
      ),
    );
  }

  Future<void> _showRoom() async {
    if (!showUnfinishedHanok) {
      await Navigator.pushNamed(context, '/sarangbang');
      return;
    }
    final lease = CatalogHistoryLease.capture();
    final ledger = SoriWalletScope.maybeOf(context);
    await ledger?.refresh();
    if (!mounted ||
        !lease.isCurrent ||
        widget.tabIndex != SoriStageTab.hanok.index) {
      return;
    }
    final read = ledger?.value;
    final snapshot = widget.snapshot;
    final owned = read?.loading == true || read?.failed == true
        ? null
        : read?.wallet?.sarangchaeOwnedStage ??
              (snapshot != null && !snapshot.walletUnavailable
                  ? snapshot.ownedSarangchaeStage
                  : null);
    if (owned != SarangchaeConstruction.stageCount) {
      await Navigator.pushNamed(context, '/sarangbang');
      return;
    }
    await _pushDetail('/hanok/sarangbang-overview', (context, onTabSelected) {
      final t = AppL10n.of(context);
      final illustratedHeading =
          MediaQuery.textScalerOf(context).scale(16) <= 18;
      return FiveTabDetailSurface(
        tabIndex: widget.tabIndex,
        onTabSelected: onTabSelected,
        onBack: () => Navigator.pop(context),
        heading: illustratedHeading
            ? FiveTabDetailIllustration(
                assetId: 'p1-art-roomtitle',
                semanticLabel: t.sarangbangStudyTitle,
                fit: BoxFit.fill,
              )
            : null,
        child: StatefulBuilder(
          builder: (context, refreshRoom) {
            final placements =
                RoomLayoutService.load().layouts[PersonalRoomSurface
                    .sarangbang] ??
                const [];
            Future<void> openRoom(String route) async {
              await Navigator.pushNamed<void>(context, route);
              if (!context.mounted) return;
              if (!lease.isCurrent) {
                await Navigator.maybePop(context);
                return;
              }
              refreshRoom(() {});
            }

            return LayoutBuilder(
              builder: (context, bounds) {
                final scale = bounds.maxWidth / 510.88;
                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    12 * scale,
                    13 * scale,
                    12 * scale,
                    16,
                  ),
                  children: [
                    if (!illustratedHeading)
                      Semantics(
                        header: true,
                        child: Text(
                          t.sarangbangStudyTitle,
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    Center(
                      child: SizedBox(
                        width: 429.12 * scale,
                        height: 605.55 * scale,
                        child: InkWell(
                          onTap: () => openRoom('/sarangbang'),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              FiveTabDetailIllustration(
                                assetId: 'p1-art-roomart',
                                fit: BoxFit.fill,
                                semanticLabel: t.sarangbangStudySceneLabel,
                              ),
                              if (placements.isNotEmpty)
                                IgnorePointer(
                                  child: FreeRoomLayer(
                                    items: placements,
                                    interactive: false,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => openRoom('/sarangbang'),
                      child: Text(t.sarangbangStudyTitle),
                    ),
                    TextButton(
                      key: const ValueKey('five-tab-room-furnish'),
                      onPressed: () => openRoom('/sarangbang/furnish'),
                      child: Text(t.sarangbangStudyFurnish),
                    ),
                  ],
                );
              },
            );
          },
        ),
      );
    });
  }

  Future<void> _showHanok() async {
    if (!showUnfinishedHanok) {
      await Navigator.pushNamed(context, '/hanok');
      return;
    }
    final wallet = SoriWalletScope.maybeOf(context);
    await Navigator.of(context).push<void>(
      SoriTransitions.page<void>(
        (context) => SoriWalletScope(
          notifier: wallet,
          child: Scaffold(
            appBar: AppBar(
              actions: [
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/hanok'),
                  child: Text(AppL10n.of(context).sarangbangReturnCourtyard),
                ),
              ],
            ),
            body: const SoriStageHanokScreen(),
          ),
        ),
        settings: const RouteSettings(name: '/hanok/overview'),
      ),
    );
  }

  String _courseLevel(LearningFocus? focus) =>
      focus?.brief?.unit.level.toUpperCase() ??
      todayRecommendationLevel(
        placementLevelCode: Storage.dedicatedCoursePlacementLevelCode,
        legacyLevelCode: Storage.userLevelCode,
      ).display;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final focus = LearningFocusScope.maybeOf(context)?.notifier?.value;
    final pick = focus?.today.pick;
    final wallet = SoriWalletScope.maybeOf(context)?.value.wallet;
    final rewards = FiveTabRewardProgress.from(
      wallet,
      widget.snapshot?.quests,
      _day,
    );
    final a11 =
        pick is! WorkbookPick &&
        focus?.today.showHangulA11 == true &&
        focus?.brief?.hasStarted != true;
    final title = a11
        ? t.hangulStartA11CardTitle
        : switch (pick) {
            WorkbookPick(:final title) => title.pick(lang),
            CoursePick(:final unit) => unit.title.pick(lang),
            HangulIntroPick(:final start) =>
              start?.nextLesson?.title.pick(lang) ?? t.todayFirstSyllable,
            PackPick(:final pack) => VocabPackService.displayLabel(
              pack.id,
              lang: lang,
            ),
            ReviewPick() => t.todayMissionReviewTitle,
            ScenarioPick() => focus?.today.scenario?.title.pick(lang),
            null => null,
          };
    final number = a11
        ? null
        : switch (pick) {
            WorkbookPick(:final unitNumber) => unitNumber,
            CoursePick(:final missionNumber) => missionNumber,
            HangulIntroPick(:final start) => start?.nextLesson?.order,
            _ => null,
          };
    return FutureBuilder<PreviouslyLearnedPhrase?>(
      future: _history,
      builder: (context, history) {
        final phrase = history.connectionState == ConnectionState.done
            ? history.data
            : null;
        return FutureBuilder<({int count, String? name})?>(
          future: _groups,
          builder: (context, groups) {
            final memberships = groups.connectionState == ConnectionState.done
                ? groups.data
                : null;
            final account = AuthService.accountSnapshot;
            final profileName =
                SpielprofilDraft.completedNameFor(account) ??
                (account.providers.isDurable
                    ? AuthService.current?.displayName
                    : null);
            Widget artwork(DailyAufgaben? daily, {bool failed = false}) =>
                FiveTabArtwork(
                  tabIndex: widget.tabIndex,
                  dailyTasks: widget.tabIndex != 4
                      ? null
                      : daily == null || wallet == null
                      ? (failed || wallet == null
                            ? TextButton(
                                onPressed: () {
                                  widget.onRefresh();
                                  setState(_reloadDaily);
                                },
                                child: Text(t.loadErrorTryAgain),
                              )
                            : const Center(
                                child: CircularProgressIndicator.adaptive(),
                              ))
                      : DailyAufgabenRows(
                          daily: daily,
                          wallet: wallet,
                          pending: DecorationRewardService.openableBoxCount(),
                          wins: rewards.wind?.current,
                          target: rewards.wind?.target ?? 10,
                          open: (route, args) async {
                            if (_opening) return;
                            _opening = true;
                            try {
                              await Navigator.pushNamed(
                                context,
                                route,
                                arguments: args,
                              );
                            } finally {
                              _opening = false;
                              if (mounted) {
                                widget.onRefresh();
                                setState(_reloadDaily);
                              }
                            }
                          },
                        ),
                  continueKey: widget.continueKey,
                  onReady: widget.onReady,
                  onTabSelected: widget.onSelect,
                  onAction: (action) => unawaited(_action(action, phrase)),
                  values: {
                    if (profileName != null) 'profileName': profileName,
                    'selectedLevel': SoriLevelFilterBar.resolveStartLevel()
                        .toUpperCase(),
                    if (wallet != null) 'coins': '${wallet.balance}',
                    if (title != null) 'unitTitle': title,
                    if (number != null)
                      'unitNumber': number.toString().padLeft(2, '0'),
                    if (pick is WorkbookPick && pick.sublevel != null)
                      'unitLevel': pick.sublevel!
                    else if (a11)
                      'unitLevel': 'A1.1'
                    else if (pick is CoursePick)
                      'unitLevel': pick.unit.level.toUpperCase()
                    else if (pick is PackPick)
                      'unitLevel': pick.pack.level.toUpperCase()
                    else if (pick is ScenarioPick)
                      'unitLevel': pick.level.display,
                    'previous': phrase?.text.ko ?? '',
                    if (memberships != null) 'gyeCount': '${memberships.count}',
                    if (memberships?.name case final name?) 'gyeName': name,
                    if (widget.snapshot case final snap?) ...{
                      'bojagiCount': '${snap.pendingBojagiCount}',
                      if (wallet == null && !snap.walletUnavailable) ...{
                        'ownedSarangchaeStage': '${snap.ownedSarangchaeStage}',
                        'ownedB2Stage': '${snap.ownedB2Stage}',
                      },
                      'ownsWindChime':
                          '${Storage.hasQuestCompleted('q_punggyeong')}',
                      'pendingWindChime':
                          '${Storage.pendingBoxes.contains('q_punggyeong')}',
                    },
                    if (wallet != null) ...{
                      'ownedSarangchaeStage': '${wallet.sarangchaeOwnedStage}',
                      'ownedB2Stage': '${wallet.b2OwnedStage}',
                    },
                    ...rewards.values,
                    if (widget.tabIndex == 4) ...{
                      'liveTasks': 'true',
                      'openableGifts':
                          '${DecorationRewardService.openableBoxCount()}',
                    },
                    if (daily != null && wallet != null) ...{
                      'dailyDone': '${daily.done(wallet)}',
                      'dailyTotal': '${daily.total(wallet)}',
                    },
                  },
                );
            if (widget.tabIndex != 4) return artwork(null);
            return FutureBuilder<DailyAufgaben>(
              future: _daily,
              builder: (context, result) => artwork(
                result.connectionState == ConnectionState.done
                    ? result.data
                    : null,
                failed: result.hasError,
              ),
            );
          },
        );
      },
    );
  }
}
