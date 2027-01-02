import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _lockPath = 'docs/UIUX_BIBLE_APPLICATION_EXECUTION_LOCK.md';

void main() {
  test('execution lock inventories every registered route exactly once', () {
    final mainSource = File('lib/main.dart').readAsStringSync();
    final switchStart = mainSource.indexOf('onGenerateRoute: (settings) {');
    final switchEnd = mainSource.indexOf('\n            default:', switchStart);
    expect(switchStart, greaterThanOrEqualTo(0));
    expect(switchEnd, greaterThan(switchStart));

    final registered = <String>[];
    final unresolved = <String>[];
    final ambiguous = <String>[];
    final routeSwitch = mainSource.substring(switchStart, switchEnd);
    for (final match in RegExp(
      r"case\s+(?:'([^']+)'|([A-Za-z_]\w*))\s*:",
    ).allMatches(routeSwitch)) {
      final literal = match.group(1);
      final identifier = match.group(2);
      final declarations = identifier == null
          ? const <String>[]
          : _stringConstantValues(identifier);
      if (declarations.length > 1) {
        ambiguous.add(identifier!);
      }
      final route = literal ?? declarations.singleOrNull;
      if (route == null) {
        unresolved.add(identifier!);
      } else {
        registered.add(route);
      }
    }
    expect(unresolved, isEmpty);
    expect(ambiguous, isEmpty);
    expect(registered, hasLength(96));
    expect(registered.toSet(), hasLength(registered.length));

    final lock = File(_lockPath).readAsStringSync();
    final sectionStart = lock.indexOf('## 6. Route-by-route audit');
    expect(sectionStart, greaterThanOrEqualTo(0));
    final sectionEnd = lock.indexOf(
      '\n## 7. Embedded and indirect screen audit',
      sectionStart,
    );
    expect(sectionEnd, greaterThan(sectionStart));
    final routeInventory = lock.substring(sectionStart, sectionEnd);
    final documented = RegExp(
      r'^\| `(/[^`]*)` \|',
      multiLine: true,
    ).allMatches(routeInventory).map((match) => match.group(1)!).toList();
    expect(documented, hasLength(96));
    expect(documented.toSet(), hasLength(documented.length));

    registered.sort();
    documented.sort();
    expect(documented, registered);
  });

  test('execution lock names every public screen-like surface owner', () {
    final lock = File(_lockPath).readAsStringSync();
    final sectionStart = lock.indexOf('## 6. Route-by-route audit');
    expect(sectionStart, greaterThanOrEqualTo(0));
    final sectionEnd = lock.indexOf(
      '\n## 8. Common-component audit',
      sectionStart,
    );
    expect(sectionEnd, greaterThan(sectionStart));
    final inventory = lock.substring(sectionStart, sectionEnd);
    final indirectSectionStart = lock.indexOf(
      '## 7. Embedded and indirect screen audit',
      sectionStart,
    );
    expect(indirectSectionStart, greaterThan(sectionStart));
    final indirectInventory = lock.substring(indirectSectionStart, sectionEnd);
    final indirectOwners = RegExp(r'`([^`]+)`')
        .allMatches(indirectInventory)
        .map((match) => match.group(1)!)
        .toSet();
    expect(indirectOwners, isNot(contains('GrammarChoiceQuizScreen')));
    expect(indirectOwners, isNot(contains('ReviewHubScreen')));
    final surfaceNamePattern = RegExp(
      r'^[A-Z][A-Za-z0-9_]*(?:Screen|Layout|App|Shell|Overview|Quest|Sheet)$',
    );
    final documented = RegExp(r'`([^`]+)`')
        .allMatches(inventory)
        .map((match) => match.group(1)!)
        .where(surfaceNamePattern.hasMatch)
        .toSet();
    final seen = <String>{};

    final publicSurfaceSources = <File>[
      ..._dartFiles(Directory('lib/screens')),
      ..._dartFiles(Directory('lib/features/guide')),
      ..._dartFiles(Directory('lib/features/content_learning')),
      ..._dartFiles(Directory('lib/features/dancheong')),
      ..._dartFiles(Directory('lib/features/personas')),
    ];
    for (final source in publicSurfaceSources) {
      final contents = source.readAsStringSync();
      for (final match in RegExp(
        r'^(?:(?:abstract|base|final|interface|sealed)\s+)*class\s+'
        r'([A-Z][A-Za-z0-9_]*(?:Screen|Layout|App|Shell|Overview|Quest|Sheet))\b',
        multiLine: true,
      ).allMatches(contents)) {
        final className = match.group(1)!;
        seen.add(className);
      }
    }

    expect(seen, hasLength(139));
    expect(documented, hasLength(139));
    expect(seen.difference(documented), isEmpty);
    expect(documented.difference(seen), isEmpty);
  });

  test('execution lock assigns every Sori Dart file to one family', () {
    final lock = File(_lockPath).readAsStringSync();
    final sectionStart = lock.indexOf('## 8. Common-component audit');
    final sectionEnd = lock.indexOf(
      '\nTwo non-Sori state widgets',
      sectionStart,
    );
    expect(sectionStart, greaterThanOrEqualTo(0));
    expect(sectionEnd, greaterThan(sectionStart));

    final listed = <String>[];
    final section = lock.substring(sectionStart, sectionEnd);
    for (final line in section.split('\n')) {
      final cells = line.split('|');
      if (cells.length < 4) {
        continue;
      }
      listed.addAll(
        RegExp(r'`([^`]+)`')
            .allMatches(cells[2])
            .map((match) => match.group(1)!),
      );
    }

    final root = Directory('lib/widgets/sori').absolute.path;
    final actual = _dartFiles(Directory(root)).map((file) {
      return file.path
          .substring(root.length + 1)
          .replaceAll(r'\', '/')
          .replaceFirst(RegExp(r'\.dart$'), '');
    }).toList();
    // Integrated recovery/privacy widgets plus the five-tab catalog surfaces.
    // 2026-09-15 (C8): +1 — ai_voice_notice_host joins Study and evidence.
    // 2026-10-03: +3 — persona portrait, scene introduction and touch motion.
    // 2026-10-04: +5 — tactile reveal and auxiliary catalog/settings entrances.
    // 2026-10-18: +1 — approved Einleitung reference typography/material roles.
    // 2026-10-29: +1 — bounded Einleitung contact, selection and scene motion.
    // 2026-10-30: +1 — user-initiated account progress recovery sheet.
    // 2026-10-30: +16 — documented approved C chrome/material/ink/Gye owners.
    // 2026-10-30: +1 — byte-identical shared material asset aliases.
    // 2026-10-31: +2 — independent C5 scenes and matte-free R16 layer painter.
    // 2026-10-31: +2 — live Today card and semantic subject-art mapping.
    // 2026-11-04: +5 — approved grammar, nuance, scenario and stage navigation.
    // +2: approved Dokkaebi introduction and its separately owned flame frame.
    // +7: approved game materials, measured art metrics and presentation views.
    // +2: culture-stories entry card and scenario culture card (#449).
    // Level-up seal artwork and its accessible celebration route.
    // 2027-01-02: -1 — the retired flat gate drawing (hanok/gate_art) is gone.
    expect(actual, hasLength(204));
    expect(actual.toSet(), hasLength(actual.length));
    expect(listed, hasLength(204));
    expect(listed.toSet(), hasLength(listed.length));

    actual.sort();
    listed.sort();
    expect(listed, actual);
  });
}

Iterable<File> _dartFiles(Directory directory) {
  return directory
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));
}

List<String> _stringConstantValues(String identifier) {
  final declaration = RegExp(
    '''const\\s+String\\s+${RegExp.escape(identifier)}\\s*=\\s*['"]([^'"]+)['"]\\s*;''',
  );
  return _dartFiles(Directory('lib'))
      .expand(
        (source) => declaration
            .allMatches(source.readAsStringSync())
            .map((match) => match.group(1)!),
      )
      .toList();
}
