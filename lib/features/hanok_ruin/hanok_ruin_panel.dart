part of 'hanok_ruin_home.dart';

/// Everything the paper below the picture may say: one thing at a time.
class _RuinView {
  const _RuinView({
    required this.title,
    this.term,
    this.gloss,
    this.body,
    this.note,
    this.speak,
    this.cost,
    this.many = false,
    this.link,
    this.onLink,
    this.action,
    this.onAction,
    this.letters = const [],
    this.placed = const {},
    this.onLetter,
  });

  final String title;
  final String? term;
  final String? gloss;
  final String? body;
  final String? note;

  /// Korean the learner can hear again.
  final String? speak;

  /// Shows the coin inside the button. The amount is never hidden.
  final int? cost;
  final bool many;

  /// A quiet way to related content. It never competes with [action].
  final String? link;
  final VoidCallback? onLink;
  final String? action;
  final VoidCallback? onAction;
  final List<(String, String)> letters;
  final Set<String> placed;
  final ValueChanged<String>? onLetter;
}

class _RuinPanel extends StatelessWidget {
  const _RuinPanel({required this.view, required this.busy});
  final _RuinView view;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final type = SoriTextTheme.of(context);
    final ink = type.body.copyWith(color: FiveTabMaterial.ink);
    final soft = type.bodySmall.copyWith(color: FiveTabMaterial.softInk);
    final action = view.action;
    final many = view.letters.length > 3;
    return Column(
      key: const ValueKey('hanok-ruin-panel'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            primary: false,
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: Spacing.xs,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      view.title,
                      key: const ValueKey('hanok-ruin-title'),
                      textAlign: TextAlign.center,
                      style: FiveTabMaterial.heading(context),
                    ),
                  ),
                  if (view.term case final term?)
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: term,
                            style: type.h3.copyWith(
                              fontFamily: SoriFonts.korean,
                              color: FiveTabMaterial.ink,
                            ),
                          ),
                          if (view.gloss case final gloss?)
                            TextSpan(text: '  $gloss'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: ink,
                    ),
                  if (view.body case final body?)
                    Text(body, textAlign: TextAlign.center, style: ink),
                  if (view.note case final note?)
                    Text(
                      note,
                      key: const ValueKey('hanok-ruin-note'),
                      textAlign: TextAlign.center,
                      style: soft,
                    ),
                  // Inside the scroll view: with large text on a small phone
                  // only the main button has a claim to a fixed place.
                  if (view.speak case final text?)
                    SoriSpeechIndicator(text: text),
                  if (view.link case final link?)
                    SoriButton.ghost(
                      key: const ValueKey('hanok-ruin-link'),
                      label: link,
                      onTap: view.onLink,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (view.letters.isNotEmpty) ...[
          SizedBox(height: many ? Spacing.sm : Spacing.md),
          LayoutBuilder(
            builder: (context, bounds) => Wrap(
              alignment: WrapAlignment.center,
              // Four name tags share one row where they fit.
              spacing: many ? Spacing.sm : Spacing.xl,
              runSpacing: Spacing.xs,
              children: [
                for (final (letter, label) in view.letters)
                  _LetterKey(
                    letter: letter,
                    size: many
                        ? ((bounds.maxWidth - Spacing.sm * 3) / 4)
                              .clamp(48.0, 60.0)
                              .floorToDouble()
                        : 72,
                    label: label,
                    onTap: view.placed.contains(letter)
                        ? null
                        : () => view.onLetter?.call(letter),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Spacing.sm),
        ],
        if (action != null) ...[
          const SizedBox(height: Spacing.sm),
          FiveTabGoldAction(
            key: const ValueKey('hanok-ruin-primary'),
            label: action,
            onTap: busy ? null : view.onAction,
            inscription: _priced(context),
          ),
        ],
      ],
    );
  }

  /// The localized sentence decides where the coin stands.
  InlineSpan? _priced(BuildContext context) {
    final cost = view.cost;
    if (cost == null) {
      return null;
    }
    const seat = '\u0000';
    final t = AppL10n.of(context);
    final sentence = view.many
        ? t.hanokRuinPayThem(cost, seat)
        : t.hanokRuinPay(cost, seat);
    final parts = sentence.split(seat);
    return TextSpan(
      children: [
        TextSpan(text: parts.first),
        const WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: ApprovedChromeImage(
            asset: ApprovedChromeAssets.coinFront,
            size: 26,
          ),
        ),
        TextSpan(text: parts.last),
      ],
    );
  }
}

/// The word of the coming part, said or only heard, before anything is paid.
class _VoicePanel extends StatelessWidget {
  const _VoicePanel({super.key, required this.word, required this.onPlaced});
  final HanokStageCopy word;
  final VoidCallback onPlaced;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    primary: false,
    child: HanokPartVoiceStep(
      term: word.term,
      gloss: word.gloss,
      // Both answers count the same, so the choice is not passed on.
      onPlaced: (_) => onPlaced(),
    ),
  );
}

class _LetterKey extends StatelessWidget {
  const _LetterKey({
    required this.letter,
    required this.label,
    required this.size,
    required this.onTap,
  });

  final String letter;
  final String label;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    key: ValueKey('hanok-ruin-letter-$letter'),
    container: true,
    button: true,
    enabled: onTap != null,
    label: label,
    onTap: onTap,
    child: ExcludeSemantics(
      child: AnimatedOpacity(
        opacity: onTap == null ? .25 : 1,
        duration: SoriMotion.respect(context, SoriMotion.medium),
        child: SoriPressable(
          onTap: onTap,
          surfaceDepth: 4,
          surfaceRadius: SoriRadius.md,
          surfaceEdgeColor: CPalette.brass,
          child: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xfffffaf0),
              borderRadius: SoriRadius.brMd,
              border: Border.all(color: CPalette.brass, width: 2),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                letter,
                textScaler: TextScaler.noScaling,
                style: SoriTextTheme.of(context).koDisplay.copyWith(
                  fontSize: 40,
                  height: 1,
                  color: FiveTabMaterial.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _EstateButton extends StatelessWidget {
  const _EstateButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    key: const ValueKey('hanok-ruin-estate-toggle'),
    container: true,
    button: true,
    label: label,
    onTap: onTap,
    child: ExcludeSemantics(
      child: SoriPressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.sm,
          ),
          decoration: BoxDecoration(
            color: CPalette.deepJade.withValues(alpha: .9),
            borderRadius: SoriRadius.brPill,
            border: Border.all(color: CPalette.brass),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: SoriTextTheme.of(
                context,
              ).label.copyWith(color: CPalette.paper),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The ledger could not be read. No stage and no balance is invented here.
class _WalletGap extends StatelessWidget {
  const _WalletGap({required this.loading, required this.onRetry});
  final bool loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox.shrink(key: ValueKey('hanok-ruin-loading'));
    }
    final t = AppL10n.of(context);
    return Center(
      child: FiveTabPaper(
        key: const ValueKey('hanok-ruin-unavailable'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.md,
          children: [
            Text(
              t.loadErrorTryAgain,
              textAlign: TextAlign.center,
              style: SoriTextTheme.of(
                context,
              ).body.copyWith(color: FiveTabMaterial.ink),
            ),
            FiveTabGoldAction(label: t.btnRetry, onTap: onRetry),
          ],
        ),
      ),
    );
  }
}
