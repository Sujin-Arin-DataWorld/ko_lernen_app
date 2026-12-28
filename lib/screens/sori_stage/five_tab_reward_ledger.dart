import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/sori/tokens.dart';
import '../../widgets/sori/pressable.dart';
import '../../widgets/sori/window_class.dart';

import '../../data/quest_catalog.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/quest.dart';
import '../../models/yeopjeon_wallet.dart';
import '../../services/quest_tracker.dart';
import '../../services/storage_service.dart';
import '../../services/yeopjeon_wallet_notifier.dart';
import '../../widgets/five_tab_artwork.dart';
import '../../widgets/quest_lettering.dart';

/// A daily grant, a completed quest and a collected decoration have distinct
/// records. Opening or expanding the ledger only reads those records.
class FiveTabRewardProgress {
  const FiveTabRewardProgress(this.first, this.second, this.wind);

  factory FiveTabRewardProgress.from(
    YeopjeonWallet? wallet,
    Iterable<QuestProgress>? quests,
    String day,
  ) => FiveTabRewardProgress(
    wallet == null ? null : wallet.claims['daily:$day:first'] == 20,
    wallet == null ? null : wallet.claims['daily:$day:second'] == 10,
    quests
        ?.where((q) => q.questId == 'q_punggyeong' && q.completionVerified)
        .firstOrNull,
  );
  final bool? first;
  final bool? second;
  final QuestProgress? wind;

  int? get doneCount {
    if (first == null || second == null || wind == null) return null;
    return [
      first,
      second,
      wind!.completed,
    ].where((done) => done == true).length;
  }

  Map<String, String> get values => {
    if (first != null) 'firstUnitCredited': '$first',
    if (second != null) 'secondUnitCredited': '$second',
    if (wind != null) ...{
      'wordChainWins': '${wind!.current.clamp(0, wind!.target)}',
      'wordChainTarget': '${wind!.target}',
      'wordChainDone': '${wind!.completed}',
    },
    if (doneCount case final count?) 'dailyDone': '$count',
  };
}

class FiveTabRewardLedger extends StatefulWidget {
  const FiveTabRewardLedger({
    super.key,
    required this.tabIndex,
    required this.onTabSelected,
    required this.initialHanok,
    required this.initialQuests,
    required this.wallet,
  });
  final int tabIndex;
  final ValueChanged<int> onTabSelected;
  final bool initialHanok;
  final List<QuestProgress>? initialQuests;
  final YeopjeonWalletNotifier? wallet;

  @override
  State<FiveTabRewardLedger> createState() => _FiveTabRewardLedgerState();
}

class _FiveTabRewardLedgerState extends State<FiveTabRewardLedger>
    with WidgetsBindingObserver {
  // The six illustrated source entries, in their original order.
  static const _illustrations = {
    'q_punggyeong': 5,
    'q_jangdokdae': 0,
    'q_maehwa': 1,
    'q_sonamu': 2,
    'q_pond': 3,
    'q_seokdeung': 4,
  };
  late bool _hanok = widget.initialHanok;
  late Future<List<QuestProgress>> _quests = QuestTracker.computeAll();
  Timer? _midnight;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.wallet?.addListener(_rebuild);
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = DateTime.now();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      _refresh,
    );
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _refresh() {
    if (!mounted) return;
    setState(() => _quests = QuestTracker.computeAll());
    unawaited(widget.wallet?.refresh());
    _scheduleMidnight();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    _midnight?.cancel();
    widget.wallet?.removeListener(_rebuild);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _open(String route) async {
    if (_opening) return;
    _opening = true;
    try {
      await Navigator.pushNamed(context, route);
      _refresh();
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final german = Localizations.localeOf(context).languageCode == 'de';
    final enlarged = MediaQuery.textScalerOf(context).scale(16) > 18;
    final heading = german ? t.soriStageHanokTasks : t.homeQuestsCardTitle;
    return FiveTabDetailSurface(
      tabIndex: widget.tabIndex,
      onTabSelected: widget.onTabSelected,
      onBack: () => Navigator.pop(context),
      title: heading,
      ledger: true,
      heading: enlarged
          ? null
          : german
          ? FiveTabDetailIllustration(
              assetId: 'p1-tabs-4-ledger-title',
              semanticLabel: heading,
            )
          : QuestWordmark('tasks', label: heading, alignment: Alignment.center),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final scale = bounds.maxWidth / 507.64;
          final titleSize = (25 * scale).clamp(17, 29).toDouble();
          final detailSize = (18 * scale).clamp(14, 21).toDouble();
          Widget label(
            String id,
            String text, {
            bool status = false,
            double? size,
          }) => QuestWordmark(
            id,
            label: text,
            darkSurface: true,
            status: status,
            size: size ?? (status ? detailSize : titleSize),
          );
          Widget action(String id, String name, String route) => ListTile(
            title: label(id, name, size: (20 * scale).clamp(16, 23).toDouble()),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _open(route),
          );
          return FutureBuilder<List<QuestProgress>>(
            future: _quests,
            initialData: widget.initialQuests,
            builder: (context, results) {
              final quests = {
                for (final q in results.data ?? const <QuestProgress>[])
                  q.questId: q,
              };
              final progress = FiveTabRewardProgress.from(
                widget.wallet?.value.wallet,
                results.data,
                Storage.todayIso(),
              );
              final pending = Storage.pendingBoxes.toSet();
              final owned = Storage.ownedDecor.toSet();
              Widget grant(
                bool? credited,
                String title,
                String image,
                int amount,
              ) {
                final state = switch (credited) {
                  true => t.fiveTabsCredited,
                  false => t.fiveTabsPending,
                  null => '—',
                };
                return ListTile(
                  key: ValueKey('five-tab-grant-$amount'),
                  minTileHeight: 82 * scale,
                  title: label(image, title),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: credited == null
                        ? QuestInkText(
                            state,
                            size: detailSize,
                            darkSurface: true,
                          )
                        : label(
                            credited ? 'credited' : 'pending',
                            state,
                            status: true,
                          ),
                  ),
                  trailing: Semantics(
                    label: '+$amount',
                    child: SizedBox(
                      width: 96 * scale,
                      child: Row(
                        children: [
                          SizedBox.square(
                            dimension: 30 * scale,
                            child: const FiveTabDetailIllustration(
                              assetId: 'p1-tabs-4-ledger-graphics-coin',
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: FiveTabDetailIllustration(
                              assetId: 'p1-tabs-4-ledger-graphics-plus$amount',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              Widget quest(String id, {bool daily = false}) {
                final definition = kQuestById[id]!;
                final q = quests[id];
                final known = q != null && q.completionVerified;
                final name = german ? definition.name.de : definition.name.en;
                final dailyName = german
                    ? t.kkeunmariTitle
                    : t.soriStageActivityTitle('kkeunmari');
                final value = known
                    ? '${q.current.clamp(0, q.target)} / ${q.target}'
                    : '—';
                final state = known
                    ? (q.completed
                          ? t.questsSectionCompleted
                          : t.questsSectionInProgress)
                    : '—';
                final illustration = SizedBox.square(
                  dimension: 68 * scale,
                  child: FiveTabDetailIllustration(
                    assetId:
                        'p1-tabs-4-ledger-quests-${_illustrations[id]}-image',
                    fit: BoxFit.fill,
                  ),
                );
                return ExpansionTile(
                  key: PageStorageKey(
                    daily ? 'five-tab-daily-quest-$id' : 'five-tab-quest-$id',
                  ),
                  initiallyExpanded: !daily && id == 'q_punggyeong',
                  minTileHeight: 87 * scale,
                  trailing: illustration,
                  title: daily
                      ? label(german ? 'chain' : 'ledger_chain', dailyName)
                      : label(id, name),
                  subtitle: Semantics(
                    label: known ? '$value · $state' : value,
                    excludeSemantics: true,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          QuestInkText(
                            known ? '$value ·' : value,
                            size: detailSize,
                            darkSurface: true,
                            status: true,
                          ),
                          if (known)
                            label(
                              q.completed ? 'completed' : 'in_progress',
                              state,
                              status: true,
                            ),
                        ],
                      ),
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    QuestInkText(
                      german
                          ? definition.description.de
                          : definition.description.en,
                      size: (18 * scale).clamp(16, 20).toDouble(),
                      darkSurface: true,
                    ),
                    if (owned.contains(definition.decorationSlug))
                      ListTile(
                        leading: const Icon(Icons.check_circle_outline),
                        title: label(
                          'owned',
                          t.fiveTabsOwned,
                          size: detailSize,
                        ),
                        onTap: () => _open('/sarangbang/furnish'),
                      ),
                    if (pending.contains(id))
                      ListTile(
                        leading: const Icon(Icons.card_giftcard),
                        title: label(
                          'open_gift',
                          t.questsOpenGiftCta,
                          size: detailSize,
                        ),
                        onTap: () => _open('/bojagi'),
                      ),
                  ],
                );
              }

              Widget sectionButton(bool section) {
                final selected = _hanok == section;
                void select() => setState(() => _hanok = section);
                return Semantics(
                  button: true,
                  selected: selected,
                  onTap: select,
                  child: SoriPressable(
                    key: ValueKey(
                      section
                          ? 'five-tab-hanok-quests'
                          : 'five-tab-daily-quests',
                    ),
                    onTap: select,
                    child: Container(
                      constraints: BoxConstraints(
                        minWidth: 48,
                        minHeight: (66 * scale).clamp(48, 86).toDouble(),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xff234f40)
                            : const Color(0xfffae9c9),
                        border: Border.all(color: const Color(0xff705f43)),
                        borderRadius: BorderRadius.circular(SoriRadius.xxs),
                      ),
                      child: QuestWordmark(
                        section ? 'hanok_tasks' : 'daily_tasks',
                        label: section
                            ? t.fiveTabsHanokTasks
                            : t.fiveTabsDailyTasks,
                        darkSurface: selected,
                        size: (23 * scale).clamp(15, 25).toDouble(),
                        alignment: Alignment.center,
                      ),
                    ),
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                children: [
                  if (enlarged &&
                      bounds.maxWidth <
                          SoriAdaptiveWidth.rewardLedgerSections) ...[
                    sectionButton(false),
                    const SizedBox(height: 8),
                    sectionButton(true),
                  ] else
                    Row(
                      children: [
                        Expanded(child: sectionButton(false)),
                        const SizedBox(width: 8),
                        Expanded(child: sectionButton(true)),
                      ],
                    ),
                  SizedBox(height: Spacing.comfortable * scale),
                  if (_hanok)
                    for (final id in _illustrations.keys) quest(id)
                  else ...[
                    Container(
                      constraints: BoxConstraints(minHeight: 78 * scale),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xffaf9463)),
                        borderRadius: BorderRadius.circular(SoriRadius.xxs),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Semantics(
                        label:
                            '${t.fiveTabsDailyTasks} · ${progress.doneCount ?? '—'} / 3',
                        child: ExcludeSemantics(
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              QuestProgressMarks(
                                [
                                  progress.first,
                                  progress.second,
                                  progress.wind?.completed,
                                ],
                                size: MediaQuery.textScalerOf(context)
                                    .scale(detailSize),
                                darkSurface: true,
                              ),
                              QuestInkText(
                                '${progress.doneCount ?? '—'} / 3',
                                size: detailSize + 2,
                                darkSurface: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    grant(
                      progress.first,
                      t.fiveTabsFirstUnit,
                      german ? 'first' : 'ledger_first',
                      20,
                    ),
                    grant(
                      progress.second,
                      t.fiveTabsSecondUnit,
                      german ? 'second' : 'ledger_second',
                      10,
                    ),
                    quest('q_punggyeong', daily: true),
                  ],
                  const Divider(),
                  action('special_quests', t.questsTitle, '/quests'),
                  action('open_bojagi', t.soriStageOpenBojagi, '/bojagi'),
                  if (_hanok)
                    action('stamps', t.soriStageHanokStamps, '/dojangcheop'),
                  action(
                    'furnish',
                    t.sarangbangStudyFurnish,
                    '/sarangbang/furnish',
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
