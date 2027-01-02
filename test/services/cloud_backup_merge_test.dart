import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ko_lernen_app/models/custom_pack.dart';
import 'package:ko_lernen_app/models/book_page.dart';
import 'package:ko_lernen_app/models/yeopjeon_wallet.dart';
import 'package:ko_lernen_app/services/account/cloud_backup_merge.dart';
import 'package:ko_lernen_app/services/cloud_sync.dart';
import 'package:ko_lernen_app/services/custom_pack_service.dart';
import 'package:ko_lernen_app/services/storage_service.dart';

Map<String, Object> _card(int reviews, String due) => {
  'e': 2.5,
  'i': 3,
  'n': due,
  'r': reviews,
};

String _packs(Map<String, List<String>> packs) => jsonEncode({
  for (final entry in packs.entries)
    entry.key: CustomPack(
      id: entry.key,
      name: entry.key,
      sourcePageId: '',
      words: [
        for (final korean in entry.value)
          ExtractedWord.fromPortableJson({'korean': korean}),
      ],
      createdAtIso: '2026-12-01T00:00:00.000Z',
    ).toPortableJson(),
});

Map<String, List<String>> _words(String raw) => {
  for (final entry in (jsonDecode(raw) as Map<String, dynamic>).entries)
    entry.key: [
      for (final word in (entry.value as Map)['words'] as List)
        (word as Map)['korean'] as String,
    ],
};

String _wallet(String day, String source) => YeopjeonWallet(
  balance: 20,
  sarangchaeEligibleStage: 0,
  b2EligibleStage: 0,
  sarangchaeOwnedStage: 0,
  b2OwnedStage: 0,
  grandfatheredSarangchaeStage: 0,
  grandfatheredB2Stage: 0,
  claims: {'daily:$day:first': 20},
  completedSourceIds: {'lesson:$source'},
  reviewedSourceIds: const {},
).encode();

Future<void> _start(Map<String, Object> seed) async {
  Storage.resetForTesting();
  SharedPreferences.setMockInitialValues(seed);
  await Storage.init();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('two devices on one account', () {
    test('restore keeps the review cards of both devices', () async {
      await _start({
        'kl_srs_v1': jsonEncode({
          'phone': _card(4, '2027-01-05'),
          'shared': _card(2, '2027-01-03'),
          'ahead': _card(9, '2027-02-01'),
        }),
      });
      await CloudSync.applyRestorePayload({
        'srs_json': jsonEncode({
          'tablet': _card(1, '2027-01-02'),
          'shared': _card(5, '2027-01-20'),
          'ahead': _card(3, '2027-01-02'),
        }),
      });
      final deck = jsonDecode(Storage.srsRawJson) as Map<String, dynamic>;
      expect(deck.keys.toSet(), {'phone', 'tablet', 'shared', 'ahead'});
      expect((deck['shared'] as Map)['r'], 5);
      expect((deck['ahead'] as Map)['r'], 9);
    });

    test('a damaged local deck is not touched', () async {
      await _start({'kl_srs_v1': '{broken'});
      await CloudSync.applyRestorePayload({
        'srs_json': jsonEncode({'tablet': _card(1, '2027-01-02')}),
      });
      expect(Storage.srsRawJson, '{broken');
    });

    test('restore adds the other device words but not deleted ones', () async {
      await _start({});
      await CloudSync.applyRestorePayload({
        'custom_packs_json': _packs({
          'cp_quick_v1': ['물', '불'],
          'old': ['집'],
        }),
      });
      await CustomPackService.delete('old');
      final quick = CustomPackService.getById('cp_quick_v1')!;
      await CustomPackService.deleteWord(
        quick.id,
        1,
        expectedOriginal: quick.words[1],
      );

      await CloudSync.applyRestorePayload({
        'custom_packs_json': _packs({
          'cp_quick_v1': ['물', '불', '달'],
          'old': ['집'],
          'tablet': ['책'],
        }),
      });
      expect(_words(Storage.customPacksRawJson), {
        'cp_quick_v1': ['물', '달'],
        'tablet': ['책'],
      });
    });

    test('separate coin histories do not stop the rest of the sync', () async {
      final local = _wallet('2027-01-01', 'phone');
      await _start({'kl_yeopjeon_wallet_v1': local, 'kl_xp': 5});
      await CloudSync.applyRestorePayload({
        'yeopjeon_wallet_json': _wallet('2027-01-01', 'tablet'),
        'progress': {'xp': 70},
      });
      expect(Storage.xp, 70);
      expect(await Storage.readYeopjeonRawJsonStrict(), local);
    });

    test('backup keeps what only the cloud has', () {
      final merged = CloudBackupMerge.payload(
        {
          'srs_json': jsonEncode({'phone': _card(1, '2027-01-02')}),
          'custom_packs_json': _packs({
            'quick': ['물'],
          }),
          'yeopjeon_wallet_json': _wallet('2027-01-01', 'phone'),
          'wrong_count_json': '{}',
        },
        {
          'srs_json': jsonEncode({'tablet': _card(1, '2027-01-02')}),
          'custom_packs_json': _packs({
            'quick': ['물', '불', '달'],
          }),
          'yeopjeon_wallet_json': _wallet('2027-01-01', 'tablet'),
        },
        seenPacks: {
          'quick': {'물', '불'},
        },
      );
      expect((jsonDecode(merged['srs_json'] as String) as Map).keys, {
        'phone',
        'tablet',
      });
      expect(_words(merged['custom_packs_json'] as String), {
        'quick': ['물', '달'],
      });
      expect(merged.containsKey('yeopjeon_wallet_json'), isFalse);
      expect(merged['wrong_count_json'], '{}');
    });
  });

  test('a single device backup is written unchanged', () {
    final payload = {
      'srs_json': '{ "a": ${jsonEncode(_card(2, '2027-01-02'))} }',
      'custom_packs_json': _packs({
        'quick': ['물'],
      }),
      'yeopjeon_wallet_json': _wallet('2027-01-01', 'phone'),
    };
    expect(CloudBackupMerge.payload(payload, null), payload);
    expect(
      CloudBackupMerge.payload(payload, {
        'srs_json': jsonEncode({'a': _card(1, '2027-01-01')}),
        'custom_packs_json': '',
        'yeopjeon_wallet_json': '',
      }),
      payload,
    );
  });

  test('an empty device never erases the cloud deck or packs', () {
    final srs = jsonEncode({'a': _card(1, '2027-01-01')});
    final packs = _packs({
      'quick': ['물'],
    });
    final merged = CloudBackupMerge.payload(
      {'srs_json': '', 'custom_packs_json': ''},
      {'srs_json': srs, 'custom_packs_json': packs},
    );
    expect(merged['srs_json'], srs);
    expect(_words(merged['custom_packs_json'] as String), _words(packs));
  });

  test('a reinstall continues a streak that ran until yesterday', () async {
    await _start({'kl_last_open_date': '2027-01-02', 'kl_streak_days': 1});
    await CloudSync.applyRestorePayload({
      'app': {'last_open': '2027-01-01', 'streak_days': 30},
    });
    expect(Storage.lastOpenDate, '2027-01-02');
    expect(Storage.streakDays, 31);
    expect(Storage.bestStreak, 31);
    // The same backup again must not count the day twice.
    await CloudSync.applyRestorePayload({
      'app': {'last_open': '2027-01-01', 'streak_days': 30},
    });
    expect(Storage.streakDays, 31);
  });

  test('a streak is joined after a few days on the reinstalled app', () async {
    await _start({'kl_last_open_date': '2027-01-04', 'kl_streak_days': 3});
    await CloudSync.applyRestorePayload({
      'app': {'last_open': '2027-01-01', 'streak_days': 30},
    });
    expect(Storage.streakDays, 33);
  });

  test('a streak that ended earlier is not revived', () async {
    await _start({'kl_last_open_date': '2027-01-02', 'kl_streak_days': 1});
    await CloudSync.applyRestorePayload({
      'app': {'last_open': '2026-12-30', 'streak_days': 30},
    });
    expect(Storage.streakDays, 1);
  });
}
