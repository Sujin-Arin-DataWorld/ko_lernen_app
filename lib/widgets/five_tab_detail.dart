part of 'five_tab_artwork.dart';

/// A single authored illustration or original wordmark inside a live activity.
class FiveTabDetailIllustration extends StatelessWidget {
  const FiveTabDetailIllustration({
    super.key,
    required this.assetId,
    this.fit = BoxFit.contain,
    this.semanticLabel,
  });
  final String assetId;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => FutureBuilder<_ArtLibrary>(
    initialData: _ArtLibrary._ready[DefaultAssetBundle.of(context)],
    future: _ArtLibrary.load(DefaultAssetBundle.of(context)),
    builder: (context, snapshot) {
      final library = snapshot.data;
      if (library == null || !library.files.containsKey(assetId)) {
        return const SizedBox.shrink();
      }
      return Image.asset(
        library.path(assetId),
        fit: fit,
        filterQuality: FilterQuality.medium,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      );
    },
  );
}

/// Reuses the original mobile page material and full five-button navigation
/// around live quest, lesson, and room content supplied by their owners.
class FiveTabDetailSurface extends StatelessWidget {
  const FiveTabDetailSurface({
    super.key,
    required this.tabIndex,
    required this.onTabSelected,
    required this.child,
    this.title,
    this.onBack,
    this.heading,
    this.trailing,
    this.ledger = false,
    this.headingArtSize,
  });
  final int tabIndex;
  final ValueChanged<int> onTabSelected;
  final Widget child;
  final String? title;
  final VoidCallback? onBack;
  final Widget? heading;
  final Widget? trailing;
  final bool ledger;
  final Size? headingArtSize;

  @override
  Widget build(BuildContext context) {
    final inherited = Theme.of(context);
    final paper = ColorScheme.fromSeed(seedColor: const Color(0xff255941))
        .copyWith(
          surface: const Color(0xfff5dfb9),
          onSurface: const Color(0xff382518),
          onSurfaceVariant: const Color(0xff594730),
          primary: const Color(0xff22513e),
          onPrimary: Colors.white,
        );
    final colors = ledger
        ? ColorScheme.fromSeed(
            seedColor: const Color(0xff285740),
            brightness: Brightness.dark,
          ).copyWith(
            surface: const Color(0xff173f31),
            onSurface: const Color(0xffffebc9),
            onSurfaceVariant: const Color(0xffe6d3af),
            primary: const Color(0xffefd096),
            outline: const Color(0xffab8b57),
          )
        : paper;
    final theme =
        ThemeData.from(
          colorScheme: colors,
          useMaterial3: inherited.useMaterial3,
          textTheme: inherited.textTheme.apply(
            bodyColor: colors.onSurface,
            displayColor: colors.onSurface,
          ),
        ).copyWith(
          extensions: inherited.extensions.values,
          platform: inherited.platform,
          visualDensity: inherited.visualDensity,
        );
    return Theme(
      data: theme,
      child: Material(
        color: const Color(0xff09382d),
        child: _FiveTabSafeSurface(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final view = _ArtViewport(constraints.biggest);
              final width = 540 * view.scale;
              final english =
                  Localizations.localeOf(context).languageCode == 'en';
              final page = [
                'heute',
                'lernen-1',
                'spiele-1',
                'hanok',
                'belohnungen',
              ][tabIndex];
              final titleHeight = ledger && heading == null
                  ? MediaQuery.textScalerOf(context).scale(24) * 2.4
                  : 48.0;
              final controlWidth = math.max(
                48.0,
                width * (ledger ? .145 : .115),
              );
              final barHeight = math.max(
                math.max(48.0, titleHeight) + (ledger ? width * .03 : 0),
                width * (ledger ? .198 : .162),
              );
              final header = Semantics(
                header: true,
                child:
                    heading ??
                    Text(
                      title ?? '',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: _fiveTabHeading,
                        fontSize: 24,
                        color: paper.onSurface,
                      ),
                    ),
              );
              return Center(
                child: SizedBox.fromSize(
                  size: view.size,
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: FiveTabDetailIllustration(
                          assetId: 'p1-art-green',
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        left: view.side + width * .027,
                        right: view.side + width * .027,
                        top: barHeight,
                        bottom: view.railHeight + math.max(16, width * .065),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: ledger ? null : paper.surface,
                            gradient: ledger
                                ? const LinearGradient(
                                    colors: [
                                      Color(0x26a46b2d),
                                      Colors.transparent,
                                      Colors.transparent,
                                      Color(0x30926331),
                                    ],
                                  )
                                : null,
                            borderRadius: BorderRadius.circular(SoriRadius.xxs),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x700c251c),
                                blurRadius: 5,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              if (!ledger)
                                const Positioned.fill(
                                  child: FiveTabDetailIllustration(
                                    assetId: 'p1-art-paper',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              Material(
                                type: MaterialType.transparency,
                                child: Column(
                                  children: [
                                    if (!ledger &&
                                        (heading != null || title != null))
                                      Padding(
                                        padding: EdgeInsets.fromLTRB(
                                          width * .08,
                                          width *
                                              (heading == null ? .04 : .096),
                                          width * .08,
                                          4,
                                        ),
                                        child: heading == null
                                            ? header
                                            : SizedBox(
                                                width:
                                                    (headingArtSize?.width ??
                                                        357.6) *
                                                    view.scale,
                                                height:
                                                    (headingArtSize?.height ??
                                                        129.76) *
                                                    view.scale,
                                                child: header,
                                              ),
                                      ),
                                    Expanded(child: child),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (ledger)
                        Positioned(
                          left: view.side + width * .03,
                          right: view.side + width * .03,
                          top: width * .03,
                          height: barHeight - width * .03,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                SoriRadius.xs * view.scale,
                              ),
                              border: Border.all(
                                color: const Color(0xffaa7c44),
                              ),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xffead1a8),
                                  Color(0xfff8e6c6),
                                  Color(0xfff9e9cf),
                                  Color(0xffedd3ab),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: view.side + width * .032,
                        right: view.side + width * .032,
                        top: ledger ? width * .03 : 0,
                        height: ledger ? barHeight - width * .03 : barHeight,
                        child: Row(
                          children: [
                            SizedBox(
                              width: controlWidth,
                              child: onBack == null
                                  ? null
                                  : IconButton(
                                      onPressed: onBack,
                                      tooltip: MaterialLocalizations.of(context)
                                          .backButtonTooltip,
                                      icon: SizedBox(
                                        width: width * (ledger ? .075 : .05),
                                        height: 24,
                                        child: const FiveTabDetailIllustration(
                                          assetId: 'p1-art-back',
                                        ),
                                      ),
                                    ),
                            ),
                            Expanded(
                              child: ledger
                                  ? Center(
                                      child: heading == null
                                          ? header
                                          : SizedBox(
                                              width: 274.28 * view.scale,
                                              height: 69.23 * view.scale,
                                              child: Transform.translate(
                                                offset: Offset(
                                                  0,
                                                  1.25 * view.scale,
                                                ),
                                                child: header,
                                              ),
                                            ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            SizedBox(
                              width: controlWidth,
                              child: Center(child: trailing),
                            ),
                          ],
                        ),
                      ),
                      Positioned.fill(
                        child: FutureBuilder<_ArtLibrary>(
                          initialData: _ArtLibrary
                              ._ready[DefaultAssetBundle.of(context)],
                          future: _ArtLibrary.load(
                            DefaultAssetBundle.of(context),
                          ),
                          builder: (context, snapshot) {
                            final lib = snapshot.data;
                            if (lib == null) return const SizedBox.shrink();
                            final scene = lib.scenes[page]!;
                            return Stack(
                              children: [
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: Stack(
                                      children: [
                                        for (final l in scene.layers.where(
                                          (x) => x.id.startsWith('nav-'),
                                        ))
                                          _placeLayer(
                                            l,
                                            view,
                                            lib,
                                            english: english,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                for (final z in scene.actions.where(
                                  (x) => x.tab != null,
                                ))
                                  Positioned.fromRect(
                                    rect: view.target(z),
                                    child: Semantics(
                                      button: true,
                                      selected: z.tab == tabIndex,
                                      label: lib.label(z, english),
                                      child: SoriPressable(
                                        key: ValueKey(
                                          'five-tab-detail-nav-${z.tab}',
                                        ),
                                        onTap: () => onTabSelected(z.tab!),
                                        child: const SizedBox.expand(),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
