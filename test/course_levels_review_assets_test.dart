import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Map<String, dynamic>> _catalog(String path) async {
  final text = await rootBundle.loadString(path);
  return jsonDecode(text) as Map<String, dynamic>;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'review map resolves each shipped task and each introductory unit',
    () async {
      final map = await _catalog('assets/data/course_levels.json');
      final intro = await _catalog('assets/data/hangul_l00.json');
      final oldCourse = await _catalog('assets/data/phase_tasks.json');
      final levels = (map['levels'] as List).cast<Map<String, dynamic>>();
      final units = levels.expand((level) => level['units'] as List);
      final assigned = units.expand((unit) => unit['taskIds'] as List).toList();
      final liveIds = (oldCourse['tasks'] as List).map((task) => task['id']);
      expect(map['status'], 'editorial_review');
      expect(levels.first['id'], 'L00');
      final story = intro['introduction'] as Map<String, dynamic>;
      expect(intro['entryId'], story['id']);
      expect(story['required'], isTrue);
      expect(story['firstSyllable'], '마');
      expect(story['nextId'], 'L00.U01');
      for (final field in ['id', 'required', 'firstSyllable', 'nextId']) {
        expect(levels.first['introduction'][field], story[field]);
      }
      expect(levels.last['id'], 'L12');
      expect(intro['gate']['nextId'], 'L01.U01');
      expect(
        (intro['gate']['sections'] as List).map(
          (s) => (s['items'] as List).length,
        ),
        orderedEquals([10, 8, 6, 1, 1]),
      );
      expect(
        (levels.first['units'] as List).map((unit) => unit['id']),
        (intro['units'] as List).map((unit) => unit['id']),
      );
      expect(assigned, unorderedEquals(liveIds));
      expect(map['taskIdsRole'], 'legacy_practice_bank');
      expect(map['w1Vocabulary']['finalLedgerCounts']['B2'], 560);
      for (final level in levels.skip(1)) {
        expect(level['gate']['items'], isNotEmpty);
        for (final unit in level['units'] as List) {
          expect(unit['status'], 'manuscript');
          expect(
            (unit['missionChecks'] as Map).keys,
            unorderedEquals(['comprehension', 'production']),
          );
        }
      }
    },
  );
}
