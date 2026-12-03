import '../../widgets/sori/word_chain_knots.dart';

import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/quest_catalog.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/quest.dart';
import '../../models/yeopjeon_wallet.dart';
import '../../services/quest_tracker.dart';
import '../../services/storage_service.dart';
import '../../services/decoration_reward_service.dart';
import '../../services/yeopjeon_wallet_notifier.dart';
import '../../widgets/five_tab_artwork.dart';
import 'daily_aufgaben.dart';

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

  Map<String, String> get values => {
    if (first != null) 'firstUnitCredited': '$first',
    if (second != null) 'secondUnitCredited': '$second',
    if (wind != null) ...{
      'wordChainWins': '${wind!.current.clamp(0, wind!.target)}',
      'wordChainTarget': '${wind!.target}',
      'wordChainDone': '${wind!.completed}',
    },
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
  late Future<DailyAufgaben> _daily = DailyAufgaben.load();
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
    setState(() {
      _quests = QuestTracker.computeAll();
      _daily = DailyAufgaben.load();
    });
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

  Future<void> _open(String route, [Object? arguments]) async {
    if (_opening) return;
    _opening = true;
    try {
      await Navigator.pushNamed(context, route, arguments: arguments);
      _refresh();
    } finally {
      _opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final german = Localizations.localeOf(context).languageCode == 'de';
    final lettering =
        german && MediaQuery.textScalerOf(context).scale(16) <= 18;
    return FiveTabDetailSurface(
      tabIndex: widget.tabIndex,
      onTabSelected: widget.onTabSelected,
      onBack: () => Navigator.pop(context),
      title: t.homeQuestsCardTitle,
      ledger: true,
      heading: lettering
          ? FiveTabDetailIllustration(
              assetId: 'p1-tabs-4-ledger-title',
              semanticLabel: t.homeQuestsCardTitle,
            )
          : null,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final scale = bounds.maxWidth / 507.64;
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
              Widget quest(String id) {
                final definition = kQuestById[id]!;
                final q = quests[id];
                final known = q != null && q.completionVerified;
                final name = german ? definition.name.de : definition.name.en;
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
                  key: PageStorageKey('five-tab-quest-$id'),
                  initiallyExpanded: id == 'q_punggyeong',
                  minTileHeight: 87 * scale,
                  trailing: illustration,
                  title: Text(
                    name,
                    style: TextStyle(
                      fontFamily: 'MaruBuri',
                      fontWeight: FontWeight.w600,
                      fontSize: (25 * scale).clamp(16, 29).toDouble(),
                    ),
                  ),
                  subtitle: Text(
                    '$value · $state',
                    style: TextStyle(
                      fontSize: (19 * scale).clamp(14, 22).toDouble(),
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (id == 'q_punggyeong' && known && q.target > 0)
                      WordChainKnots(wins: q.current, target: q.target),
                    Text(
                      german
                          ? definition.description.de
                          : definition.description.en,
                    ),
                    if (Storage.hasQuestCompleted(id))
                      ListTile(
                        leading: const Icon(Icons.check_circle_outline),
                        title: Text(t.fiveTabsOwned),
                        onTap: () => _open('/hanok'),
                      ),
                    if (pending.contains(id))
                      ListTile(
                        leading: const Icon(Icons.card_giftcard),
                        title: Text(t.fiveTabsUnwrapGift),
                        onTap: () => _open('/bojagi'),
                      ),
                  ],
                );
              }

              Widget sectionButton(bool section) {
                final selected = _hanok == section;
                return Semantics(
                  selected: selected,
                  child: OutlinedButton(
                    key: ValueKey(
                      section
                          ? 'five-tab-hanok-quests'
                          : 'five-tab-daily-quests',
                    ),
                    onPressed: () => setState(() => _hanok = section),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: selected
                          ? const Color(0xff234f40)
                          : const Color(0xfffae9c9),
                      foregroundColor: selected
                          ? const Color(0xffffefcf)
                          : const Color(0xff382518),
                      minimumSize: Size(
                        48,
                        (66 * scale).clamp(48, 86).toDouble(),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    child: Text(
                      section ? t.fiveTabsHanokTasks : t.fiveTabsDailyTasks,
                      style: TextStyle(
                        fontFamily: 'MaruBuri',
                        fontSize: (21 * scale).clamp(14, 24).toDouble(),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                children: [
                  Row(
                    children: [
                      Expanded(child: sectionButton(false)),
                      const SizedBox(width: 8),
                      Expanded(child: sectionButton(true)),
                    ],
                  ),
                  SizedBox(height: 18 * scale),
                  if (_hanok)
                    for (final id in _illustrations.keys) quest(id)
                  else
                    FutureBuilder<DailyAufgaben>(
                      future: _daily,
                      builder: (context, snap) {
                        final daily =
                            snap.connectionState == ConnectionState.done
                            ? snap.data
                            : null;
                        final wallet = widget.wallet?.value.wallet;
                        if (snap.hasError || wallet == null) {
                          return TextButton(
                            onPressed: _refresh,
                            child: Text(t.loadErrorTryAgain),
                          );
                        }
                        if (daily == null) {
                          return const Center(
                            child: CircularProgressIndicator.adaptive(),
                          );
                        }
                        return ColoredBox(
                          color: const Color(0xfff8e6c6),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                Text(
                                  '${daily.done(wallet)} / ${daily.total(wallet)}',
                                  semanticsLabel:
                                      '${t.fiveTabsDailyTasks} · ${daily.done(wallet)} / ${daily.total(wallet)}',
                                  style: const TextStyle(
                                    fontFamily: 'FiveNumber',
                                    fontSize: 20,
                                    color: Color(0xff235344),
                                  ),
                                ),
                                DailyAufgabenRows(
                                  daily: daily,
                                  wallet: wallet,
                                  pending:
                                      DecorationRewardService.openableBoxCount(
                                        pending: pending,
                                      ),
                                  wins: progress.wind?.current,
                                  target: progress.wind?.target ?? 10,
                                  open: _open,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  const Divider(),
                  ListTile(
                    title: Text(t.questsTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open('/quests'),
                  ),
                  if (_hanok &&
                      DecorationRewardService.openableBoxCount(
                            pending: pending,
                          ) >
                          0)
                    ListTile(
                      title: Text(t.soriStageOpenBojagi),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open('/bojagi'),
                    ),
                  if (_hanok)
                    ListTile(
                      title: Text(t.soriStageHanokStamps),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _open('/dojangcheop'),
                    ),
                  ListTile(
                    title: Text(t.sarangbangStudyFurnish),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open('/sarangbang/furnish'),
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
