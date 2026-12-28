import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/models/course_study_catalog.dart';

/// 번들에 들어가는데 아무도 안 부르는 에셋을 잡는 **전 폴더** 가드.
/// (2026-08-07 신설 — docs/ASSET_INVENTORY_2026-08-06.md §"가드 사각지대")
///
/// 왜 필요했나. pubspec 에 등록된 에셋 폴더 22 개 중 디렉터리를 스캔하는
/// 테스트가 있는 것은 3 개뿐이었고, 그마저 `video/loops` 하나만 양방향이었다.
/// 그래서 `scenes/pharmacy.png`(1.6MB)·`decorations/dokkaebi_fire.png`(786KB)·
/// `video/character/magpie_right_walking_flying.mp4`(1.98MB) 가 전부 "APK 에는
/// 들어가지만 코드가 부르지 않는" 상태로 오래 살아남았다. AAB 기기별 다운로드
/// 여유가 10MB 뿐이라 무시할 크기가 아니다.
///
/// 판정. 파일명 또는 확장자를 뗀 stem 이 `lib/` 의 Dart 소스 어디에도 문자열로
/// 안 나타나면 고아로 본다. 카테고리 조립(`'scenes/$key.png'`)은 key 가
/// 소스에 리터럴로 있으므로 stem 검사에 걸린다 — 실제로 `pharmacy` 는 이 방식
/// 으로 잡혔을 것이다.
void main() {
  /// 런타임에 경로를 통째로 조립해 파일명이 소스에 안 나타나는 폴더.
  ///
  /// 면제는 공짜가 아니다 — 아래 `조립 근거` 문자열이 `lib/` 에 실제로 있어야
  /// 하고, 없으면 그 폴더를 렌더하는 코드가 사라졌다는 뜻이라 테스트가 깨진다.
  /// 면제 폴더를 늘릴 때는 반드시 근거 문자열을 함께 적을 것.
  const dynamicDirs = <String, String>{
    // QuestWordmark selects the locale, live label and light/dark substrate.
    // The reward and ledger tests decode these independent lettering originals.
    'assets/quests/lettering/de/': r'assets/quests/lettering/$language/',
    'assets/quests/lettering/en/': r'assets/quests/lettering/$language/',
    // Both seal levels and languages load their actual atlases and titles in
    // level_seal_celebration_test, which checks the whole directory for orphans.
    'assets/illustrations/milestones/': r"'seal-$level-$i'",
    // IlDuR16ArtCatalog validates the content-addressed paths; ildu_r16_art_test
    // verifies every referenced image's SHA and the complete file set.
    'assets/illustrations/ildu_r16/': 'assets/illustrations/ildu_r16/',
    // The R16 layer catalog validates each foreground/shadow address; the
    // layer source test verifies exact folder coverage, provenance and bytes.
    'assets/illustrations/ildu_r16_layers/':
        'assets/illustrations/ildu_r16_layers/',
    // HanokRuinArt assembles m/p/s/w scene names; hanok_ruin_art_test compares
    // the whole folder with the reviewed manifest and its SHA-256 values.
    'assets/illustrations/hanok_ruin/': 'assets/illustrations/hanok_ruin/',
    // Traveler assembles figure-/portrait-/hand- names; traveler_test compares
    // the folder with its reviewed manifest, including the spare sleeves.
    'assets/illustrations/travelers/': 'assets/illustrations/travelers/',
    // ApprovedFigmaScene loads these five scene exports and their atlas map.
    'assets/illustrations/concept_c/approved_20261018/':
        'assets/illustrations/concept_c/approved_20261018/',
    // CIntroArt assembles intro-$name.png; IntroMedal selects level-$code.
    // c_onboarding_native_test renders every page and loads every level, and
    // verify_einleitung_asset_delivery.py checks all shipped bytes against
    // the reviewed source manifest, including the user-supplied check image.
    'assets/illustrations/einleitung_generated/':
        'assets/illustrations/einleitung_generated',
    // R16 native export receipts verify each bundled support image and SHA.
    // 도장은 획득 id 로 `stamp_*.png` 를 조립한다.
    'assets/illustrations/stamps/': 'illustrations/stamps/',
    // 듣기 카드는 chaekgadoCardAsset() 이 `{imageKey}.webp` 를 조립한다
    // (imageKey 는 lib/data/chaekgado_shelf.dart 의 리터럴 표라 stem 검사에는
    // 걸리지만, C1/C2 처럼 아직 그림이 없는 키와 남는 파일이 섞이는 폴더라
    // 폴더째 조립으로 면제한다 — 2026-08-23 선반 재작성으로 번들 진입).
    'assets/illustrations/listening/': 'illustrations/listening/',
    // LearningPhaseCatalog validates the exact per-Phase asset path from JSON.
    // learning_phases_test decodes every referenced WebP from the bundle.
    'assets/illustrations/phases/': 'assets/illustrations/phases/',
    'assets/illustrations/ildu_r16_support/construction/left/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/construction/shrine/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/lessons/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/anchae/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/angotgan/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/ansarang/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/arae/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/changgo/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/gokgan/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/jung/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/left/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/main_gate/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/right/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/sadang/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/sarang/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/shrine/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/toilet/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/turnarounds/toilet1/': 'assets/illustrations/ildu_r16_support/',
    'assets/illustrations/ildu_r16_support/world/': 'assets/illustrations/ildu_r16_support/',
    // sha1 파일명이라 lib/ 소스에 리터럴로 안 나온다 — tts_bundled_manifest.dart
    // 가 'assets/tts/' 접두사만 검사(런타임 검증)해 조립한다.
    'assets/tts/v3/female/': 'assets/tts/',
    'assets/tts/v3/male/': 'assets/tts/',
  };

  /// 파일명이 런타임에 조립되는 **개별 파일**. 폴더째 면제할 수 없는 자리다 —
  /// `assets/data/` 에는 리터럴로 불리는 파일이 훨씬 많다.
  /// `dynamicDirs` 와 같은 규칙: 아래 근거 문자열이 `lib/` 에 살아 있어야 한다.
  const dynamicAssets = <String, String>{
    // ScenarioLoader 가 사용자 레벨로 'assets/data/scenarios_${level.code}.json'
    // 을 조립한다 (2026-08-17 레벨 샤딩).
    'assets/data/scenarios_a1.json': r'assets/data/scenarios_$',
    'assets/data/scenarios_a2.json': r'assets/data/scenarios_$',
    'assets/data/scenarios_b1.json': r'assets/data/scenarios_$',
    'assets/data/scenarios_b2.json': r'assets/data/scenarios_$',
    'assets/data/scenarios_c1.json': r'assets/data/scenarios_$',
    'assets/data/scenarios_c2.json': r'assets/data/scenarios_$',
  };

  /// 앱이 아니라 **테스트**가 읽는 번들 파일. 지우면 그 테스트가 깨진다.
  // F6 (2026-09-01): content_audit_manifest.json은 번들 제외를 위해
  // assets/data/ 밖 tools/content_factory/ 로 옮겨 이 목록에서 뺐다 —
  // 이제 pubspec 에 등록된 assets/data/ 폴더 자체에 없으니 이 가드가 애초에
  // 훑지 않는다.
  const testOnlyAssets = <String, String>{
    // R1 packages the proposed curriculum for validation before navigation switches.
    'assets/data/course_levels.json': 'test/course_levels_review_assets_test.dart',
    'assets/data/hangul_l00.json': 'test/course_levels_review_assets_test.dart',
  };

  late final String libSource;
  late final List<String> assetDirs;

  setUpAll(() {
    libSource = [
      ...Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .map((f) => f.readAsStringSync()),
      File('assets/spielprofil/layout.json').readAsStringSync(),
      File('assets/five_tabs/scenes.json').readAsStringSync(),
      File('assets/five_tabs/globe/atlas.json').readAsStringSync(),
      File(
        'assets/illustrations/concept_c/approved_20261018/figma-assets.json',
      ).readAsStringSync(),
    ].join('\n');

    // pubspec 의 `assets:` 항목. Flutter 는 디렉터리를 **비재귀**로 포함하므로
    // 여기 적힌 폴더의 직속 파일만이 번들 대상이다 — 같은 규칙으로 훑는다.
    assetDirs = RegExp(r'^\s+- (assets/\S+/)\s*$', multiLine: true)
        .allMatches(File('pubspec.yaml').readAsStringSync())
        .map((m) => m.group(1)!)
        .toList();
  });

  test(
    'approved profile images match both the runtime layers and the bundle',
    () {
      const manifest = 'assets/spielprofil/layout.json';
      expect(libSource, contains(manifest));
      final data = jsonDecode(File(manifest).readAsStringSync()) as Map;
      final referenced = <String>{
        for (final screen in data['screens'] as List)
          for (final layer in screen['layers'] as List)
            for (final key in ['asset', 'visualAsset'])
              if (layer[key] is String) layer[key] as String,
      };
      final files = Directory('assets/spielprofil')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.webp'))
          .map((f) => f.path.replaceAll('\\', '/'))
          .toSet();
      expect(referenced, files);
      final approved = jsonDecode(
        File('tool/spielprofil_approved_assets.json').readAsStringSync(),
      ) as Map;
      final artwork = approved['assets'] as Map;
      expect(
        artwork.keys
            .whereType<String>()
            .where((s) => s.startsWith('assets/spielprofil/'))
            .toSet(),
        files,
      );
      for (final entry in artwork.entries) {
        final image = File(entry.key as String);
        expect(
          sha256.convert(image.readAsBytesSync()).toString(),
          entry.value['sha256'],
          reason: image.path,
        );
        if (entry.value['source'] case final String source) {
          expect(
            sha256.convert(File(source).readAsBytesSync()).toString(),
            entry.value['sourceSha256'],
            reason: source,
          );
        }
      }
    },
  );

  test('pubspec 에 등록된 에셋 폴더를 실제로 찾았다', () {
    // 이 가드가 조용히 0 개를 훑고 통과하는 사고를 막는다.
    expect(assetDirs.length, greaterThan(15));
  });

  test('면제 폴더는 조립 근거가 lib/ 에 살아 있다', () {
    dynamicDirs.forEach((dir, evidence) {
      expect(
        libSource.contains(evidence),
        isTrue,
        reason:
            '$dir 를 동적 조립 폴더로 면제했는데 lib/ 에 "$evidence" 가 '
            '없습니다 — 렌더 코드가 사라졌다면 폴더째 고아입니다',
      );
    });
  });

  test('면제 파일도 조립 근거가 lib/ 에 살아 있다', () {
    dynamicAssets.forEach((path, evidence) {
      expect(
        File(path).existsSync(),
        isTrue,
        reason: '$path 를 면제 목록에 두었는데 파일이 없습니다 — 목록이 stale 합니다',
      );
      expect(
        libSource.contains(evidence),
        isTrue,
        reason:
            '$path 를 동적 조립으로 면제했는데 lib/ 에 "$evidence" 가 '
            '없습니다 — 읽는 코드가 사라졌다면 그 파일은 고아입니다',
      );
    });
  });

  test('번들에 들어가는 모든 에셋을 lib/ 가 부른다', () {
    final catalog = CourseStudyCatalog.fromJson(
      jsonDecode(File(CourseStudyCatalog.assetPath).readAsStringSync())
          as Map<String, dynamic>,
      (jsonDecode(File(CourseStudyCatalog.storyPath).readAsStringSync())
              as Map<String, dynamic>)['introduction']
          as Map<String, dynamic>,
    );
    final courseVisuals = {
      for (final level in catalog.levels)
        for (final item in [
          ...level.gate.items,
          for (final unit in level.units) ...[
            ...unit.items,
            ...unit.objectivePractice,
          ],
        ])
          ...[item.sourceImage, item.sourceAnimation].whereType<String>(),
    };
    expect(libSource, contains(CourseStudyCatalog.assetPath));
    for (final path in courseVisuals) {
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(assetDirs, contains(path.substring(0, path.lastIndexOf('/') + 1)));
    }

    final orphans = <String>[];

    for (final dir in assetDirs) {
      if (dynamicDirs.containsKey(dir)) continue;
      final d = Directory(dir);
      if (!d.existsSync()) continue;

      for (final f in d.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (name.startsWith('.')) continue; // .gitkeep 등
        if (testOnlyAssets.containsKey('$dir$name')) continue;
        if (dynamicAssets.containsKey('$dir$name')) continue;
        if (courseVisuals.contains('$dir$name')) continue;

        final stem = name.contains('.')
            ? name.substring(0, name.lastIndexOf('.'))
            : name;
        if (libSource.contains(name) || libSource.contains(stem)) continue;

        final kb = (f.lengthSync() / 1024).round();
        orphans.add('$dir$name (${kb}KB)');
      }
    }

    expect(
      orphans,
      isEmpty,
      reason:
          '이 파일들은 AAB 에 들어가는데 lib/ 어디서도 안 부릅니다.\n'
          '셋 중 하나를 하세요 — ① 실제로 배선한다, '
          '② assets_unused/pending_review/ 로 격리하고 README 에 사유·복원조건을 '
          '적는다, ③ 런타임 조립이면 dynamicDirs 에 조립 근거와 함께 등록한다.\n'
          '${orphans.join('\n')}',
    );
  });
}
