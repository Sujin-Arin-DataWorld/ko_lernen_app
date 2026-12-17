import '../data/canonical_companion_art.dart';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../widgets/sori/tokens.dart';
import '../widgets/sori/card.dart';
import '../widgets/sori/chip.dart';
import '../widgets/sori/empty_state.dart';
import '../widgets/sori/mascot.dart';
import '../widgets/sori/screen_coach.dart';
import '../widgets/sori/section_header.dart';
import '../widgets/sori/spotlight_coach.dart';
import '../widgets/sori/standard_page.dart';
import '../widgets/sori/window_class.dart';
import '../services/storage_service.dart';
import '../l10n/generated/app_localizations.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, this.now});

  final DateTime? now;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with ScreenCoachMixin<StatsScreen> {
  // ── 코치마크 타겟 ──
  final GlobalKey _streakHeroKey = GlobalKey();

  @override
  String get coachId => 'stats';

  // 첫 진입(빈 상태) 시에는 코치마크 타겟이 없음 — 실제 통계가 있을 때만 발화.
  @override
  bool get coachReady {
    final vokTotal = Storage.vokCorrect + Storage.vokWrong;
    final chosungTotal = Storage.chosungCorrect + Storage.chosungWrong;
    final wordleTotal = Storage.wordleWins + Storage.wordleLosses;
    final isFirstEntry =
        Storage.xp == 0 &&
        Storage.completedScenarios.isEmpty &&
        vokTotal == 0 &&
        chosungTotal == 0 &&
        wordleTotal == 0 &&
        Storage.streakDays == 0;
    return !isFirstEntry;
  }

  @override
  List<SpotlightStep> buildCoachSteps(BuildContext context) {
    final t = AppL10n.of(context);
    return [
      SpotlightStep(
        targetKey: _streakHeroKey,
        title: t.coachStatsTitle,
        body: t.coachStatsBody,
        icon: Icons.bar_chart_rounded,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    Storage.xpChanges.addListener(_refreshXp);
    scheduleCoach();
  }

  void _refreshXp() => setState(() {});

  @override
  void dispose() {
    Storage.xpChanges.removeListener(_refreshXp);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);

    final vokTotal = Storage.vokCorrect + Storage.vokWrong;
    final vokAccuracy = vokTotal == 0
        ? 0
        : (Storage.vokCorrect * 100 ~/ vokTotal);
    final chosungTotal = Storage.chosungCorrect + Storage.chosungWrong;
    final chosungAccuracy = chosungTotal == 0
        ? 0
        : (Storage.chosungCorrect * 100 ~/ chosungTotal);
    final wordleTotal = Storage.wordleWins + Storage.wordleLosses;
    final wordleRate = wordleTotal == 0
        ? 0
        : (Storage.wordleWins * 100 ~/ wordleTotal);

    // 첫 진입 감지 — XP 0 + 시나리오 0 + 모든 퀴즈 카운트 0.
    final isFirstEntry =
        Storage.xp == 0 &&
        Storage.completedScenarios.isEmpty &&
        vokTotal == 0 &&
        chosungTotal == 0 &&
        wordleTotal == 0 &&
        Storage.streakDays == 0;

    if (isFirstEntry) {
      return SoriStandardFrame(
        appBarTitle: t.statsHeader,
        padding: const EdgeInsets.all(Spacing.lg),
        builder: (context, padding) => Center(
          child: Padding(
            padding: padding,
            child: SoriEmptyState(
              asset: CanonicalCompanionArt.magpieGuide,
              icon: Icons.auto_stories_outlined,
              title: t.statsFirstEntryTitle,
              body: t.statsFirstEntryBody,
              ctaLabel: t.statsFirstEntryCta,
              onCta: () => Navigator.of(context).pushNamed('/scenarios'),
              illustrationMaxHeight: 220,
            ),
          ),
        ),
      );
    }

    return SoriStandardFrame(
      appBarTitle: t.statsHeader,
      maxWidth: SoriMaxWidth.hub,
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.md,
        Spacing.lg,
        Spacing.xxl,
      ),
      builder: (context, padding) => ListView(
        padding: padding,
        children: [
          // Keep the former square duo slot; compose the approved originals.
          Center(
            child: SizedBox.square(
              dimension: (MediaQuery.sizeOf(context).width - 32).clamp(
                240.0,
                420.0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Image.asset(
                      CanonicalCompanionArt.baekhoStanding,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) =>
                          const Mascot.tiger(size: 156, animate: false),
                    ),
                  ),
                  Expanded(
                    child: Image.asset(
                      CanonicalCompanionArt.magpieCelebrate,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) =>
                          const Mascot.magpie(size: 156, animate: false),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Streak Hero
          KeyedSubtree(
            key: _streakHeroKey,
            child: _StreakHero(
              streak: Storage.streakDays,
              best: Storage.bestStreak,
              shields: Storage.streakFreezes,
              label: t.statsStreak,
              bestLabel: t.statsBestStreak,
              shieldLabel: t.statsStreakShield,
              shieldHint: t.statsStreakShieldHint,
            ),
          ),
          const SizedBox(height: 12),

          // §E: 섹션 구분은 전부 SoriSectionHeader — 카드 안 제목 중복 제거.
          // P1-4: G9 7일 heatmap
          SoriSectionHeader(t.statsThisWeek),
          _StreakWeekHeatmap(
            streak: Storage.streakDays,
            now: widget.now ?? DateTime.now(),
          ),
          const SizedBox(height: 16),

          // Learning points and XP level
          SoriSectionHeader(t.statsXpTitle),
          _XpCard(
            xp: Storage.xp,
            level: Storage.xpLevel,
            toNext: Storage.xpToNext,
            scenariosDone: Storage.completedScenarios.length,
            badges: Storage.earnedBadges,
            toNextLabel: t.statsToNextLevel(
              Storage.xpToNext,
              Storage.xpLevel + 1,
            ),
            scenariosLabel: t.statsScenariosCompleted,
            badgesTitle: t.statsBadgesTitle,
            noBadges: t.statsNoBadges,
          ),
          const SizedBox(height: 16),

          // Vocab
          SoriSectionHeader(t.statsGamesSection),
          _StatCard(
            icon: Icons.style_outlined,
            title: t.moduleVocabTitle,
            color: SoriColors.info,
            rows: [
              _MetricRow(label: t.statsGotIt, value: '${Storage.vokCorrect}'),
              _MetricRow(label: t.statsNotGotIt, value: '${Storage.vokWrong}'),
              _MetricRow(label: t.statsSkipped, value: '${Storage.vokSkipped}'),
              _MetricRow(
                label: t.statsCardsLearned,
                value: '${Storage.vokSeenIds.length}',
              ),
              _MetricRow(
                label: t.statsAccuracy,
                value: '$vokAccuracy %',
                accent: true,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Chosung
          _StatCard(
            icon: Icons.spellcheck,
            title: t.gameChosungTitle,
            color: SoriColors.primary,
            rows: [
              _MetricRow(
                label: t.statsCorrect,
                value: '${Storage.chosungCorrect}',
              ),
              _MetricRow(label: t.statsWrong, value: '${Storage.chosungWrong}'),
              _MetricRow(
                label: t.statsAccuracy,
                value: '$chosungAccuracy %',
                accent: true,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Wordle
          _StatCard(
            icon: Icons.grid_4x4,
            title: t.gameWordleTitle,
            color: SoriColors.success,
            rows: [
              _MetricRow(
                label: t.statsWordleWins,
                value: '${Storage.wordleWins}',
              ),
              _MetricRow(
                label: t.statsLosses,
                value: '${Storage.wordleLosses}',
              ),
              _MetricRow(
                label: t.statsWordleStreak,
                value: '${Storage.wordleStreak}',
              ),
              _MetricRow(
                label: t.statsBestShort,
                value: '${Storage.wordleBestStreak}',
              ),
              _MetricRow(
                label: t.statsWinRate,
                value: '$wordleRate %',
                accent: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreakHero extends StatelessWidget {
  final int streak;
  final int best;
  final int shields;
  final String label;
  final String bestLabel;
  final String shieldLabel;
  final String shieldHint;
  const _StreakHero({
    required this.streak,
    required this.best,
    required this.shields,
    required this.label,
    required this.bestLabel,
    required this.shieldLabel,
    required this.shieldHint,
  });

  @override
  Widget build(BuildContext context) {
    final ss = SoriSurfaces.of(context);
    return SoriCard(
      variant: SoriCardVariant.hero,
      accent: SoriColors.warning,
      tinted: true,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: SoriColors.warning.withValues(alpha: 0.20),
              borderRadius: SoriRadius.brMd,
            ),
            alignment: Alignment.center,
            child: Icon(
              streak >= 1
                  ? Icons.local_fire_department_rounded
                  : Icons.local_fire_department_outlined,
              size: 38,
              color: SoriColors.warning,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: SoriTextTheme.of(
                    context,
                  ).caption.copyWith(letterSpacing: 0.5),
                ),
                Text(
                  '$streak',
                  // 히어로 스트릭 — tabular(numeral) + 히어로 크기 유지(38).
                  style: SoriTextTheme.of(
                    context,
                  ).numeral.copyWith(color: ss.text, fontSize: 38),
                ),
                const SizedBox(height: 2),
                Text(
                  '$bestLabel: $best',
                  style: SoriTextTheme.of(context).caption,
                ),
                if (shields > 0) ...[
                  const SizedBox(height: 6),
                  Semantics(
                    label: '$shieldLabel: $shields. $shieldHint',
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: SoriColors.primary.withValues(alpha: 0.12),
                        borderRadius: SoriRadius.brPill,
                        border: Border.all(
                          color: SoriColors.primary.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.shield_rounded,
                            size: 13,
                            color: SoriColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$shieldLabel × $shields',
                            style: SoriTextTheme.of(
                              context,
                            ).label.copyWith(color: SoriColors.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final List<_MetricRow> rows;
  const _StatCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final s = SoriSurfaces.of(context);
    final tt = SoriTextTheme.of(context);
    // §E-4: 게임별 카드 규율 — compact + 아이콘 44 박스 + cardTitle
    // (§4.3 카드 제목 w800 금지 — 색·크기 강조 대신 위계는 섹션 헤더가 진다).
    return SoriCard(
      variant: SoriCardVariant.compact,
      accent: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: SoriRadius.brSm,
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(child: Text(title, style: tt.cardTitle)),
            ],
          ),
          Divider(height: 18, color: s.surfaceAlt),
          ...rows,
        ],
      ),
    );
  }
}

class _XpLevelBar extends StatelessWidget {
  const _XpLevelBar({super.key, required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    Widget fill(double value) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: value,
        heightFactor: 1,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF598561), Color(0xFF205B43), Color(0xFF174232)],
            ),
          ),
        ),
      ),
    );

    return Container(
      width: double.infinity,
      height: 16,
      padding: const EdgeInsets.all(2),
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF926027), Color(0xFFF4D28C), Color(0xFF845427)],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SoriRadius.xs),
        child: ColoredBox(
          color: const Color(0xFFF1DEB4),
          child: SoriMotion.reduceMotion(context)
              ? fill(fraction)
              : TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fraction),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  builder: (_, value, _) => fill(value),
                ),
        ),
      ),
    );
  }
}

class _XpCard extends StatelessWidget {
  final int xp;
  final int level;
  final int toNext;
  final int scenariosDone;
  final List<String> badges;
  final String toNextLabel;
  final String scenariosLabel;
  final String badgesTitle;
  final String noBadges;

  const _XpCard({
    required this.xp,
    required this.level,
    required this.toNext,
    required this.scenariosDone,
    required this.badges,
    required this.toNextLabel,
    required this.scenariosLabel,
    required this.badgesTitle,
    required this.noBadges,
  });

  /// Badge id → emoji + label (de/en kombiniert da Badges Eigennamen sind)
  static const _badgeMeta = {
    'cafe_starter': {'emoji': '☕', 'label': 'Café Starter'},
    'airport_arrival': {'emoji': '✈️', 'label': 'Flughafen Pro'},
    'introduce_yourself': {'emoji': '👋', 'label': 'Smooth Intro'},
    'warm_encouragement': {'emoji': '💗', 'label': 'Heart Healer'},
    'couple_argument': {'emoji': '💢', 'label': 'Repair Master'},
  };

  @override
  Widget build(BuildContext context) {
    final s = SoriSurfaces.of(context);
    final pointsInLevel = Storage.xpPerLevel - toNext;

    return SoriCard(
      variant: SoriCardVariant.hero,
      accent: SoriColors.primary,
      tinted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppL10n.of(context).statsLevelLabel(level),
            style: SoriTextTheme.of(context).label.copyWith(color: SoriColors.primary),
          ),
          const SizedBox(height: Spacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$xp',
                          style: SoriTextTheme.of(
                            context,
                          ).numeral.copyWith(color: s.text),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        'XP',
                        style: SoriTextTheme.of(
                          context,
                        ).label.copyWith(color: s.textMuted),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: SoriChip(
                  label: '$scenariosDone $scenariosLabel',
                  icon: Icons.movie_outlined,
                  accent: SoriColors.primary,
                  variant: SoriChipVariant.soft,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          Semantics(
            label: AppL10n.of(context).statsLevelLabel(level),
            value: '$pointsInLevel / ${Storage.xpPerLevel} XP',
            child: _XpLevelBar(
              key: ValueKey(level),
              fraction: pointsInLevel / Storage.xpPerLevel,
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(toNextLabel, style: SoriTextTheme.of(context).cardSubtitle),
          Divider(height: 22, color: s.surfaceAlt),

          // Badges
          Text(
            badgesTitle,
            style: SoriTextTheme.of(context).cardSubtitle.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          if (badges.isEmpty)
            Text(
              noBadges,
              style: SoriTextTheme.of(
                context,
              ).bodySmall.copyWith(color: s.textDim),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: badges.map((id) {
                final meta = _badgeMeta[id] ?? {'emoji': '🏅', 'label': id};
                return SoriChip(
                  label: '${meta['emoji']} ${meta['label']}',
                  accent: SoriColors.warning,
                  variant: SoriChipVariant.soft,
                  fontSize: 13.5,
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

// P1-4: G9 7일 heatmap
class _StreakWeekHeatmap extends StatelessWidget {
  final int streak;
  final DateTime now;
  const _StreakWeekHeatmap({required this.streak, required this.now});

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final s = SoriSurfaces.of(context);
    final locale = Localizations.localeOf(context).toString();
    final today = now.weekday - DateTime.monday;

    // Weekday labels follow calendar dates even when DST changes the day's
    // length. Subtracting 24-hour periods can skip Monday or repeat Sunday.
    DateTime dayAt(int index) => now.isUtc
        ? DateTime.utc(now.year, now.month, now.day + index - today)
        : DateTime(now.year, now.month, now.day + index - today);
    String shortWeekday(int index) {
      final abbreviation = DateFormat.E(
        locale,
      ).format(dayAt(index)).replaceAll('.', '');
      return abbreviation.length <= 2
          ? abbreviation
          : abbreviation.substring(0, 2);
    }

    return SoriCard(
      variant: SoriCardVariant.compact,
      padding: const EdgeInsets.all(12),
      // §E: 제목은 카드 밖 SoriSectionHeader(statsThisWeek) 로 승격.
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: Spacing.xs,
        runSpacing: Spacing.sm,
        children: List.generate(7, (i) {
          final isToday = i == today;
          // Project the current streak backwards from today, never into
          // weekdays that have not happened yet.
          final isDone = i <= today && streak > (today - i);
          final status = switch ((isToday, isDone)) {
            (true, true) => _StreakDayStatus.todayCompleted,
            (true, false) => _StreakDayStatus.today,
            (false, true) => _StreakDayStatus.completed,
            (false, false) => _StreakDayStatus.pending,
          };
          final ({Color color, double fillAlpha, bool outline, Widget? icon})
          visual = switch (status) {
            _StreakDayStatus.completed || _StreakDayStatus.todayCompleted => (
              color: SoriColors.success,
              fillAlpha: 1,
              outline: false,
              icon: const Icon(
                Icons.check_rounded,
                size: 14,
                color: Colors.white,
              ),
            ),
            _StreakDayStatus.today => (
              color: SoriColors.warning,
              fillAlpha: 0.15,
              outline: true,
              icon: const Icon(
                Icons.favorite_rounded,
                size: 10,
                color: SoriColors.warning,
              ),
            ),
            _StreakDayStatus.pending => (
              color: s.border,
              fillAlpha: 0.15,
              outline: false,
              icon: null,
            ),
          };

          return Semantics(
            container: true,
            label: t.statsWeekDaySemantics(
              DateFormat.EEEE(locale).format(dayAt(i)),
              status.name,
            ),
            excludeSemantics: true,
            child: SizedBox(
              width: 48,
              child: Column(
                children: [
                  Text(
                    shortWeekday(i),
                    style: SoriTextTheme.of(
                      context,
                    ).caption.copyWith(color: s.textMuted),
                  ),
                  const SizedBox(height: Spacing.xs),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: visual.color.withValues(alpha: visual.fillAlpha),
                      borderRadius: BorderRadius.circular(SoriRadius.xs),
                      border: visual.outline
                          ? Border.all(color: visual.color, width: 1.5)
                          : null,
                    ),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Center(child: visual.icon),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

enum _StreakDayStatus { pending, completed, today, todayCompleted }

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final bool accent;
  const _MetricRow({
    required this.label,
    required this.value,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = SoriSurfaces.of(context);
    final valueStyle =
        (accent
                ? SoriTextTheme.of(context).h3
                : SoriTextTheme.of(context).cardTitle)
            .copyWith(
              color: accent ? SoriColors.primary : s.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack =
            constraints.maxWidth < SoriAdaptiveWidth.labelValueRow ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.6;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
          child: stack
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(label, style: SoriTextTheme.of(context).body),
                    const SizedBox(height: Spacing.xs),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(value, style: valueStyle),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(label, style: SoriTextTheme.of(context).body),
                    ),
                    const SizedBox(width: Spacing.sm),
                    Text(value, style: valueStyle),
                  ],
                ),
        );
      },
    );
  }
}
