import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../widgets/sori/c_gallery/c_materials.dart';
import '../../widgets/sori/c_gallery/c_palette.dart';
import '../../widgets/sori/tokens.dart';
import '../../widgets/sori/top_chrome.dart';
import 'c_stage_chrome.dart';

import '../../config/hanok_release.dart';

class HanokTeaserScreen extends StatelessWidget {
  const HanokTeaserScreen({
    super.key,
    required this.onLearn,
    this.showBack = false,
  });

  final VoidCallback onLearn;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = AppL10n.of(context);
    final type = SoriTextTheme.of(context);
    return Scaffold(
      key: const ValueKey('hanok-public-teaser'),
      body: CStageBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                    sliver: SliverToBoxAdapter(
                      child: LayoutBuilder(
                        builder: (context, constraints) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: Spacing.sm),
                            SoriTopChrome(
                              width: constraints.maxWidth,
                              foreground: CPalette.paper,
                            ),
                            Row(
                              children: [
                                if (showBack)
                                  const BackButton(color: CPalette.paper),
                                Expanded(
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      t.soriStageHanokNow,
                                      style: type.h1.copyWith(
                                        color: CPalette.paper,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      Spacing.md,
                      Spacing.sm,
                      Spacing.md,
                      Spacing.lg,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: CPalette.brass,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x55091e16),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(13),
                                child: AspectRatio(
                                  aspectRatio: 4 / 3,
                                  child: Image.asset(
                                    hanokCourtyardTeaserAsset,
                                    fit: BoxFit.cover,
                                    excludeFromSemantics: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: Spacing.md),
                          CPaperPanel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.hanokTeaserTitle, style: type.cardTitle),
                                const SizedBox(height: Spacing.xs),
                                Text(t.hanokTeaserBody, style: type.body),
                              ],
                            ),
                          ),
                          const SizedBox(height: Spacing.md),
                          CMaterialAction(
                            key: const ValueKey(
                              'hanok-teaser-continue-learning',
                            ),
                            label: t.hanokTeaserContinue,
                            exactSurface: true,
                            onTap: onLearn,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
