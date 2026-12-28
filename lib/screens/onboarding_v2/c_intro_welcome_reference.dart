import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../widgets/sori/tokens.dart';
import '../../widgets/sori/window_class.dart';
import 'intro_action.dart';
import '../../widgets/sori/type_scale.dart';
import '../../widgets/sori/intro_tokens.dart';
import '../../widgets/sori/approved_chrome_assets.dart';

/// Native text and actions on the complete 941 × 1672 approved welcome artwork.
/// The image fills the viewport; only native text and actions use safe insets.
class CIntroWelcomeReference extends StatelessWidget {
  const CIntroWelcomeReference({
    super.key,
    required this.artwork,
    required this.busy,
    required this.failed,
    required this.onStart,
    required this.onLater,
  });

  final String artwork;
  final bool busy;
  final bool failed;
  final VoidCallback onStart;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          artwork,
          key: const ValueKey('welcome-whole-art'),
          fit: BoxFit.cover,
          semanticLabel: t.welcomeCharacters,
          filterQuality: FilterQuality.medium,
        ),
        if (!IntroLayout.usesReferenceText(context))
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99132e2a),
                  Color(0xb2132e2a),
                  Color(0x86132e2a),
                ],
              ),
            ),
          ),
        // One continuous picture owns the background, including system insets.
        // Only interactive content is inset; no second scene or colored bands.
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: SoriMaxWidth.form),
              child: SoriViewportTypeScale(
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    final compact = bounds.maxHeight < 690;
                    final accessibility = !IntroLayout.usesReferenceText(
                      context,
                    );
                    final narrow =
                        bounds.maxWidth < SoriBreakpoints.narrowPhone;
                    final titleScale = compact ? .9 : 1.0;
                    final top = Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: compact ? 28 : 38,
                          width: 74,
                          child: Image.asset(
                            ApprovedChromeAssets.cloud,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                        ),
                        _brand(context, 1),
                        const SizedBox(height: 10),
                        _title(
                          context,
                          t.welcomeTitle,
                          accessibility && narrow ? .8 : titleScale,
                        ),
                        const SizedBox(height: 8),
                        _body(context, t.welcomeBody, 16),
                      ],
                    );
                    final actions = Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (failed) ...[
                          _error(context, t),
                          const SizedBox(height: 8),
                        ],
                        IntroActionWidth(
                          child: IntroAction(
                            key: const ValueKey('welcome-start'),
                            label: t.welcomeStart,
                            preserveImageAspect: true,
                            busy: busy,
                            onTap: busy ? null : onStart,
                          ),
                        ),
                        const SizedBox(height: 8),
                        IntroActionWidth(
                          secondary: true,
                          child: IntroAction(
                            key: const ValueKey('welcome-later'),
                            label: t.welcomeLater,
                            hint: t.welcomeLaterHint,
                            preserveImageAspect: true,
                            onTap: busy ? null : onLater,
                          ),
                        ),
                      ],
                    );
                    return Padding(
                      key: const ValueKey('welcome-reference-scene'),
                      padding: EdgeInsets.fromLTRB(
                        accessibility ? 12 : 24,
                        compact ? 12 : 28,
                        accessibility ? 12 : 24,
                        16,
                      ),
                      child: accessibility
                          ? LayoutBuilder(
                              builder: (context, contentBounds) =>
                                  SingleChildScrollView(
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minHeight: contentBounds.maxHeight,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          top,
                                          const SizedBox(height: 24),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: SoriAdaptiveWidth
                                                  .onboardingCompactBody,
                                            ),
                                            child: actions,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                            )
                          : Column(
                              children: [
                                top,
                                const Spacer(),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth:
                                        SoriAdaptiveWidth.onboardingCompactBody,
                                  ),
                                  child: actions,
                                ),
                              ],
                            ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _brand(BuildContext context, double scale) => Text(
    'HANGUL SORI',
    textAlign: TextAlign.center,
    style: IntroTypography.localized(
      context,
      IntroTypography.welcomeBrand(scale),
      heading: true,
    ),
  );

  Widget _title(BuildContext context, String title, double scale) => Semantics(
    header: true,
    child: Text(
      title,
      textAlign: TextAlign.center,
      style: IntroTypography.localized(
        context,
        IntroTypography.welcomeTitle(scale),
        heading: true,
      ),
    ),
  );

  Widget _body(BuildContext context, String body, double size) => Text(
    body,
    textAlign: TextAlign.center,
    style: IntroTypography.localized(context, IntroTypography.welcomeBody(size))
        .copyWith(
          shadows: const [
            Shadow(
              color: Color(0xff0c302d),
              offset: Offset(0, 1),
              blurRadius: 2.5,
            ),
            Shadow(
              color: Color(0xff0c302d),
              offset: Offset(-.65, 0),
              blurRadius: .4,
            ),
            Shadow(
              color: Color(0xff0c302d),
              offset: Offset(.65, 0),
              blurRadius: .4,
            ),
            Shadow(
              color: Color(0xff0c302d),
              offset: Offset(0, -.65),
              blurRadius: .4,
            ),
            Shadow(
              color: Color(0xff0c302d),
              offset: Offset(0, .65),
              blurRadius: .4,
            ),
          ],
        ),
  );

  Widget _error(BuildContext context, AppL10n t) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xf2153f3d),
      child: Text(
        t.loadErrorTryAgain,
        textAlign: TextAlign.center,
        style: IntroTypography.localized(context, IntroTypography.welcomeError),
      ),
    ),
  );
}
