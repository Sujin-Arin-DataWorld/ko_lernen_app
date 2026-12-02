import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../screens/cloze_game_screen.dart';
import '../services/cloze_loader.dart';

class CourseClozeGameButton extends StatelessWidget {
  const CourseClozeGameButton({super.key, required this.items});
  final List<ClozeItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }
    return OutlinedButton.icon(
      key: const ValueKey('course-cloze-game'),
      icon: const Icon(Icons.short_text),
      label: Text(AppL10n.of(context).clozeTitle),
      onPressed: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) =>
              ClozeGameScreen(items: items, courseSentencePractice: true),
        ),
      ),
    );
  }
}
