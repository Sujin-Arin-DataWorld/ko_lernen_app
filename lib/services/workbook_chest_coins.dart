import '../models/yeopjeon_wallet.dart';
import 'course_study_progress.dart';
import 'local_data_lifetime.dart';
import 'storage_service.dart';

/// The chest displays daily credits that already exist in the wallet on days
/// with confirmed workbook completion. Acknowledging a receipt never pays it.
abstract final class WorkbookChestCoins {
  static Future<Map<String, int>> pending() async {
    final lifetime = LocalDataLifetime.capture();
    final store = CourseStudyProgressStore();
    return Storage.runYeopjeonMutation(() async {
      lifetime.assertCurrent();
      return _load(store, lifetime);
    });
  }

  static Future<void> acknowledge(Iterable<String> ids) async {
    final lifetime = LocalDataLifetime.capture();
    final store = CourseStudyProgressStore();
    await Storage.runYeopjeonMutation(() async {
      lifetime.assertCurrent();
      final pending = await _load(store, lifetime);
      final confirmed = ids.where(pending.containsKey).toList();
      if (confirmed.isEmpty) return;
      final seen = await Storage.readSeenWorkbookCoins();
      lifetime.assertCurrent();
      await Storage.writeSeenWorkbookCoins({...seen, ...confirmed}.toList());
    });
  }

  static Future<Map<String, int>> _load(
    CourseStudyProgressStore store,
    LocalDataLifetimeLease lifetime,
  ) async {
    final raw = await Storage.readYeopjeonRawJsonStrict();
    if (raw == null) return const {};
    final wallet = YeopjeonWallet.decode(raw);
    final sources = await store.confirmedRewardSources();
    final days = {
      for (final entry in sources.entries)
        if (wallet.completedSourceIds.contains(entry.key))
          Storage.todayIsoFor(entry.value.toLocal()),
    };
    final seen = (await Storage.readSeenWorkbookCoins()).toSet();
    lifetime.assertCurrent();
    if (!store.isCurrent) return const {};
    return {
      for (final day in days)
        for (final slot in ['first', 'second'])
          if (!seen.contains('daily:$day:$slot'))
            if (wallet.claims['daily:$day:$slot'] case final value?)
              'daily:$day:$slot': value,
    };
  }
}
