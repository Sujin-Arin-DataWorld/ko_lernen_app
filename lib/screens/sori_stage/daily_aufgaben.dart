import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../models/course_study_catalog.dart';
import '../../models/yeopjeon_wallet.dart';
import '../../services/course_activity_scope.dart';
import '../../services/course_study_progress.dart';
import '../../services/storage_service.dart';

class DailyAufgaben {
  const DailyAufgaben(this.plan, this.unit, this.practiceDone);
  final WorkbookDailyPlan plan;
  final CourseStudyUnit? unit;
  final bool practiceDone;

  static Future<DailyAufgaben> load() async {
    final store = CourseStudyProgressStore();
    final catalog = await CourseStudyCatalog.load();
    final progress = await store.loadDailyPlan(catalog);
    final plan = progress.dailyPlan!;
    final done = switch (plan.practice) {
      'wordChain' => Storage.lastWordChainWinDay == plan.day,
      'dailyChallenge' => Storage.dailyChallengeLastDone == plan.day,
      final id => progress.practicedToday(id),
    };
    return DailyAufgaben(plan, catalog.unit(plan.practice), done);
  }

  ({String route, Object? args}) get practiceDestination =>
      switch (plan.practice) {
        'wordChain' => (route: '/kkeunmari', args: CourseActivityMode.free),
        'dailyChallenge' => (route: '/daily', args: CourseActivityMode.free),
        final id => (route: '/course/practice', args: id),
      };

  int grants(YeopjeonWallet wallet) => [
    wallet.claims['daily:${plan.day}:first'] == 20,
    wallet.claims['daily:${plan.day}:second'] == 10,
  ].where((granted) => granted).length;

  // Preserve grants from the other established learning entry points as well.
  int slots(YeopjeonWallet wallet) => plan.unitSlots.clamp(grants(wallet), 2);
  int total(YeopjeonWallet wallet) => slots(wallet) + 1;
  int done(YeopjeonWallet wallet) => grants(wallet) + (practiceDone ? 1 : 0);
}

/// Shared by the illustrated reward sheet and its accessible detail view.
class DailyAufgabenRows extends StatelessWidget {
  const DailyAufgabenRows({
    super.key,
    required this.daily,
    required this.wallet,
    required this.pending,
    required this.open,
    this.wins,
    this.target = 10,
  });
  final DailyAufgaben daily;
  final YeopjeonWallet wallet;
  final int pending;
  final int? wins;
  final int target;
  final void Function(String route, Object? args) open;

  static Widget _art(String id, {double? width, double? height}) => Image.asset(
    'assets/five_tabs/art/$id.webp',
    width: width,
    height: height,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    filterQuality: FilterQuality.high,
  );

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final de = lang == 'de';
    final credit = daily.grants(wallet);
    final large = MediaQuery.textScalerOf(context).scale(16) > 18;
    final textStyle = TextStyle(
      fontFamily: 'FiveLesson',
      fontSize: 20,
      height: 1.15,
      color: const Color(0xff402914),
    );
    Widget row(
      String key,
      String title,
      String action,
      VoidCallback tap, {
      String? art,
      Widget? trailing,
      Widget? detail,
    }) {
      return Semantics(
        button: true,
        label: '$title, $action',
        excludeSemantics: true,
        onTap: tap,
        child: InkWell(
          key: ValueKey(key),
          onTap: tap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: art != null && de && !large
                            ? Align(
                                alignment: Alignment.centerLeft,
                                child: _art(
                                  art,
                                  height: 28,
                                  width: art.endsWith('wordchain') ? 107 : 205,
                                ),
                              )
                            : Text(title, style: textStyle),
                      ),
                      if (trailing != null) trailing,
                    ],
                  ),
                  if (detail != null) detail,
                ],
              ),
            ),
          ),
        ),
      );
    }

    final content = <Widget>[];
    if (credit < daily.slots(wallet)) {
      final amount = credit == 0 ? 20 : 10;
      content.add(
        row(
          'five-tab-grant-$amount',
          credit == 0 ? t.fiveTabsFirstUnit : t.fiveTabsSecondUnit,
          '+$amount',
          () => open('/course/study', null),
          art: credit == 0
              ? 'p1-tabs-4-ledger-graphics-unit1'
              : 'p1-tabs-4-ledger-graphics-unit2',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _art('p1-tabs-4-ledger-graphics-coin', width: 23, height: 23),
              _art(
                'p1-tabs-4-ledger-graphics-plus$amount',
                width: 48,
                height: 29,
              ),
            ],
          ),
        ),
      );
    }
    if (!daily.practiceDone) {
      final word = daily.plan.practice == 'wordChain';
      final dest = daily.practiceDestination;
      final title = word
          ? t.soriStageActivityTitle('kkeunmari')
          : daily.unit?.title.pick(lang) ??
                t.soriStageActivityTitle('daily_game');
      final known = word && wins != null && target > 0;
      final n = known ? wins!.clamp(0, target) : 0;
      final hint = word
          ? (de ? 'Heute eine Runde gewinnen' : 'Win one round today')
          : daily.unit == null
          ? t.fiveTabsDailyTasks
          : (de ? 'Heute wiederholen' : 'Review today');
      content.add(
        row(
          'five-tab-daily-practice',
          title,
          known ? '$hint · $n/$target' : hint,
          () => open(dest.route, dest.args),
          art: word ? 'p1-tabs-4-ledger-graphics-wordchain' : null,
          trailing: word && known
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _art('reward-fish', width: 42, height: 34),
                    if (n < target && de)
                      _art('reward-gift-lettering', width: 62, height: 24),
                  ],
                )
              : null,
          detail: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hint,
                style: const TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 14,
                  color: Color(0xff573b25),
                ),
              ),
              if (known)
                Row(
                  children: [
                    Text(
                      '$n/$target',
                      style: const TextStyle(
                        fontFamily: 'FiveNumber',
                        fontSize: 16,
                        color: Color(0xff235344),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Row(
                        children: [
                          for (var i = 0; i < target; i++)
                            Expanded(
                              child: _art(
                                i < n ? 'reward-knot' : 'reward-open-silk',
                                height: 20,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    }
    if (daily.done(wallet) == daily.total(wallet)) {
      content.add(
        Semantics(
          header: true,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _art('reward-knot', width: 67, height: 54),
                Text(
                  de ? 'Alles geschafft!' : 'All done!',
                  style: textStyle,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (pending > 0) {
      content.add(
        row(
          'five-tab-pending-gift',
          t.questsOpenGiftCta,
          '$pending',
          () => open('/bojagi', null),
          trailing: Text('×$pending', style: textStyle),
        ),
      );
    }
    return Material(
      type: MaterialType.transparency,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < content.length; i++) ...[
            if (i > 0) const Divider(height: 5, color: Color(0x44725129)),
            content[i],
          ],
        ],
      ),
    );
  }
}
