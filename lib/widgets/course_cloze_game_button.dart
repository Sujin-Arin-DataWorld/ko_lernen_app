import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../motion/transitions.dart';
import '../screens/cloze_game_screen.dart';
import '../services/cloze_loader.dart';
import 'sori/button.dart';

class CourseClozeGameButton extends StatelessWidget {
  const CourseClozeGameButton({super.key, required this.items});
  final List<ClozeItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return SoriButton.outlined(
      key: const ValueKey('course-cloze-game'),
      icon: Icons.short_text,
      label: AppL10n.of(context).clozeTitle,
      onTap: () => Navigator.of(context).push<void>(
        SoriTransitions.page<void>(
          (_) => ClozeGameScreen(items: items, courseSentencePractice: true),
        ),
      ),
    );
  }
}
