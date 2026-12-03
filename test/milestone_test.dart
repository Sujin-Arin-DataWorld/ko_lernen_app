import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ko_lernen_app/data/milestone.dart';
import 'package:ko_lernen_app/services/decoration_reward_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';

void main() {
  test('Today awards activity milestones without XP level gifts', () {
    final reached = newlyReachedMilestones(streak: 7, vocab: 0, celebrated: {});
    expect(reached.any((m) => m.type == MilestoneType.streak), isTrue);
    expect(reached.any((m) => m.type == MilestoneType.level), isFalse);
  });

  group('newlyReachedMilestones (순수)', () {
    test('임계값 이상 + 미축하만 반환(값 오름차순)', () {
      final r = newlyReachedMilestones(
        streak: 7,
        level: 1,
        vocab: 0,
        celebrated: {},
      );
      expect(r.map((m) => m.id).toList(), ['streak_3', 'streak_7']);
    });

    test('이미 축하한 것 제외', () {
      final r = newlyReachedMilestones(
        streak: 7,
        level: 1,
        vocab: 0,
        celebrated: {'streak_3'},
      );
      expect(r.map((m) => m.id).toList(), ['streak_7']);
    });

    test('전부 미달성 → 빈 리스트', () {
      expect(
        newlyReachedMilestones(streak: 2, level: 4, vocab: 9, celebrated: {}),
        isEmpty,
      );
    });

    test('복합 — level 5 + vocab 100', () {
      final r = newlyReachedMilestones(
        streak: 0,
        level: 5,
        vocab: 100,
        celebrated: {},
      );
      expect(r.map((m) => m.id).toSet(), {'level_5', 'vocab_10', 'vocab_100'});
    });

    test('임계값 사이 값 — vocab 50 → vocab_10만(100 미달)', () {
      final r = newlyReachedMilestones(
        streak: 0,
        level: 0,
        vocab: 50,
        celebrated: {},
      );
      expect(r.map((m) => m.id).toList(), ['vocab_10']);
    });
  });

  group('Storage celebratedMilestones', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await Storage.init();
    });

    test('mark + dedup + 영속', () async {
      expect(Storage.celebratedMilestones, isEmpty);
      await Storage.markMilestonesCelebrated(['streak_3', 'streak_7']);
      expect(Storage.celebratedMilestones.toSet(), {'streak_3', 'streak_7'});
      // 중복 id는 재추가 안 함.
      await Storage.markMilestonesCelebrated(['streak_3', 'level_5']);
      expect(Storage.celebratedMilestones.toSet(), {
        'streak_3',
        'streak_7',
        'level_5',
      });
    });
  });

  // P2-c 배선 계약: 홈이 축하하는 모든 마일스톤은 유효한 `milestone:` 보상
  // 출처가 돼야 한다 — 홈은 `milestone:<id>` 로 보자기를 생산하고, 서비스는
  // 이를 수용·수령 가능해야 한다. id 형식·접두사가 어긋나면 여기서 잡힌다.
  group('milestone reward-source contract', () {
    test('every milestone threshold maps to a valid milestone: source', () {
      for (final entry in milestoneThresholds.entries) {
        for (final th in entry.value) {
          final id = Milestone(entry.key, th).id;
          final source = '${DecorationRewardService.kMilestoneSourcePrefix}$id';
          expect(
            DecorationRewardService.isRewardSource(source),
            isTrue,
            reason: '$source must be a claimable reward source',
          );
        }
      }
    });
  });
}
