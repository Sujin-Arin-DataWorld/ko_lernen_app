import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/course_study_catalog.dart';
import '../models/learner_level.dart';
import '../models/vocab.dart';
import 'course_study_progress.dart';

/// Route intent, independent of placement, browse level and mastery evidence.
enum CourseActivityMode { guided, free }

/// Catalog entries that have a unit-scoped activity and an explicit free library.
const courseActivityRoutes = {
  '/hangul',
  '/calligraphy',
  '/pronunciation',
  '/vocab',
  '/review/hub',
  '/grammar',
  '/listening',
  '/scenarios',
  '/smalltalk',
  '/word_web',
  '/daily',
  '/chosung',
  '/wordle',
  '/cloze',
  '/speed_match',
  '/satz_arcade',
  '/kkeunmari',
};

class CourseActivityScope {
  const CourseActivityScope._(
    this.catalog,
    this.progress,
    this.units,
    this.wordsByUnit,
  );

  final CourseStudyCatalog catalog;
  final CourseStudyProgress progress;
  final List<CourseStudyUnit> units;
  final Map<String, List<Vocab>> wordsByUnit;

  static Future<CourseActivityScope> load([AssetBundle? bundle]) async {
    final store = CourseStudyProgressStore();
    final assets = bundle ?? rootBundle;
    final (catalog, words) = await (
      CourseStudyCatalog.load(assets),
      loadWords(assets),
    ).wait;
    final progress = await store.load(catalog);
    return CourseActivityScope.fromProgress(catalog, progress, words);
  }

  factory CourseActivityScope.fromProgress(
    CourseStudyCatalog catalog,
    CourseStudyProgress progress,
    Map<String, List<Vocab>> words,
  ) {
    final current = progress.currentUnitId;
    final units = [
      for (final level in catalog.levels.reversed)
        for (final unit in level.units.reversed)
          if (progress.studied(unit.id) ||
              (current == unit.id && progress.introduced(unit.id)))
            unit,
    ];
    return CourseActivityScope._(
      catalog,
      progress,
      List.unmodifiable(units),
      Map.unmodifiable({
        for (final unit in units) unit.id: words[unit.id] ?? const <Vocab>[],
      }),
    );
  }

  static Future<Map<String, List<Vocab>>> loadWords([AssetBundle? bundle]) =>
      (bundle ?? rootBundle).loadStructuredData(
        'assets/data/course_practice_words.json',
        (raw) async {
          final data = jsonDecode(raw) as Map<String, dynamic>;
          return Map.unmodifiable(
            data.map((unitId, value) {
              final stage = int.parse(unitId.substring(1, 3));
              final level = stage == 0
                  ? 'Pre-A1'
                  : LearnerLevel.values[(stage - 1) ~/ 2].display;
              final words = [
                for (final row in (value as List).cast<Map<String, dynamic>>())
                  Vocab(
                    courseUnitId: unitId,
                    voice: row['voice'] as String? ?? 'auto',
                    id: '$unitId.${row['ko']}',
                    korean: row['ko'] as String,
                    german: row['de'] as String,
                    english: row['en'] as String,
                    level: level,
                    romanization: '',
                    posDe: '',
                    exampleKorean: '',
                    exampleGerman: '',
                    topic: unitId,
                  ),
              ];
              return MapEntry(unitId, List<Vocab>.unmodifiable(words));
            }),
          );
        },
      );
}
