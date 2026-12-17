import '../../features/study_library/study_library_models.dart';
import '../../models/practice_history.dart';
import '../../models/scenario.dart';
import '../../services/practice_history_store.dart';
import '../../services/scenario_loader.dart';
import '../../services/smalltalk_context_catalog.dart';
import '../../services/storage_service.dart';

/// One expression from a recorded attempt or a completed scenario. A new
/// install has no previous phrase, even when a recommended scene is available.
final class PreviouslyLearnedPhrase {
  const PreviouslyLearnedPhrase({
    required this.text,
    required this.key,
    required this.sourceId,
    this.voice,
  });

  final LocalizedText text;
  final StudyItemKey key;
  final String sourceId;
  final String? voice;

  factory PreviouslyLearnedPhrase.fromLine(Scenario scene, DialogLine line) =>
      PreviouslyLearnedPhrase(
        text: LocalizedText(ko: line.ko, de: line.de, en: line.en),
        key: StudyItemKey(type: StudyLibraryItemType.sentence, id: line.ko),
        sourceId: scene.id,
        voice: scene.voiceForSpeaker(line.speaker),
      );

  static Future<PreviouslyLearnedPhrase?> load() async {
    final history = PracticeHistoryStore.load().items.where(
      (item) => item.source.kind == PracticeKind.smalltalk,
    );
    if (history.isNotEmpty) {
      final cases = await SmalltalkContextCatalog.load();
      for (final item in history) {
        final source = cases
            .where(
              (candidate) =>
                  candidate.id == item.source.id &&
                  candidate.revision == item.source.revision,
            )
            .firstOrNull;
        if (source == null) continue;
        final attempts =
            [item.assisted, item.independent]
                .whereType<PracticeAttempt>()
                .where((attempt) => attempt.completed)
                .toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        for (final attempt in attempts) {
          final expression = source.intents
              .expand((intent) => intent.expressions)
              .where(
                (candidate) =>
                    candidate.id == attempt.expressionId &&
                    candidate.grammarValid,
              )
              .firstOrNull;
          if (expression != null) {
            return PreviouslyLearnedPhrase(
              text: expression.text,
              key: StudyItemKey(
                type: StudyLibraryItemType.expression,
                id: expression.id,
              ),
              sourceId: source.id,
            );
          }
        }
      }
    }

    final completed = Storage.completedScenarios;
    if (completed.isEmpty) return null;
    final byId = {
      for (final scenario in await ScenarioLoader.load()) scenario.id: scenario,
    };
    for (final id in completed.reversed) {
      final scene = byId[id];
      if (scene == null) continue;
      final line = scene.dialog
          .where(
            (line) =>
                line.speaker.trim().toLowerCase() == 'user' &&
                line.ko.trim().isNotEmpty,
          )
          .firstOrNull;
      if (line != null) {
        return PreviouslyLearnedPhrase.fromLine(scene, line);
      }
    }
    return null;
  }
}
