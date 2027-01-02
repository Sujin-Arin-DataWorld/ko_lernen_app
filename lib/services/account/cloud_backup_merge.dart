import 'dart:convert';

import '../../models/yeopjeon_wallet.dart';

/// Pure merge rules for one account that is used on more than one device.
///
/// The backup document holds the review deck, the word packs and the wallet as
/// whole JSON strings. Writing the local string over the remote one removes
/// whatever another device added since the last sync. These rules keep both
/// sides. With a single device the remote copy never has anything new, so the
/// local value is returned unchanged.
abstract final class CloudBackupMerge {
  /// Merges review cards by word. The card with more reviews has the longer
  /// history; on a tie the later due date wins, then the local card.
  static String srs(String local, String remote) {
    final right = _object(remote);
    if (right == null) return local;
    final left = local.trim().isEmpty ? <String, dynamic>{} : _object(local);
    if (left == null) return local;
    final merged = <String, dynamic>{...left};
    var changed = false;
    for (final entry in right.entries) {
      final incoming = entry.value;
      if (incoming is! Map) continue;
      final current = left[entry.key];
      if (current == null || (current is Map && _isAhead(incoming, current))) {
        merged[entry.key] = incoming;
        changed = true;
      }
    }
    return changed ? jsonEncode(merged) : local;
  }

  static bool _isAhead(Map<dynamic, dynamic> left, Map<dynamic, dynamic> right) {
    num count(Map<dynamic, dynamic> card) => switch (card['r']) {
      final num value => value,
      _ => 0,
    };
    String due(Map<dynamic, dynamic> card) => switch (card['n']) {
      final String value => value,
      _ => '',
    };
    final order = count(left).compareTo(count(right));
    return order != 0 ? order > 0 : due(left).compareTo(due(right)) > 0;
  }

  /// Adds packs and words that only the remote copy has.
  ///
  /// [seen] lists what this device already had, so something the learner
  /// deleted here does not come back from the cloud. Existing local packs and
  /// words are never edited or removed.
  static String customPacks(
    String local,
    String remote, {
    Map<String, Set<String>> seen = const {},
  }) {
    final right = _object(remote);
    if (right == null) return local;
    final left = local.trim().isEmpty ? <String, dynamic>{} : _object(local);
    if (left == null) return local;
    final merged = <String, dynamic>{...left};
    var changed = false;
    for (final entry in right.entries) {
      final incoming = entry.value;
      if (incoming is! Map || incoming['words'] is! List) continue;
      final known = seen[entry.key];
      final current = left[entry.key];
      if (current == null) {
        if (known != null) continue;
        merged[entry.key] = incoming;
        changed = true;
        continue;
      }
      if (current is! Map || current['words'] is! List) continue;
      final words = [...current['words'] as List];
      final keys = {...?known, ...words.map(_wordKey)};
      final before = words.length;
      for (final word in incoming['words'] as List) {
        final key = _wordKey(word);
        if (key.isNotEmpty && keys.add(key)) words.add(word);
      }
      if (words.length != before) {
        merged[entry.key] = {...current, 'words': words};
        changed = true;
      }
    }
    return changed ? jsonEncode(merged) : local;
  }

  /// The pack and word identities in [raw], for the `seen` record.
  static Map<String, Set<String>> packIdentities(String raw) => {
    for (final entry in (_object(raw) ?? const <String, dynamic>{}).entries)
      if (entry.value case {'words': final List<dynamic> words})
        entry.key: {
          for (final word in words)
            if (_wordKey(word) case final key when key.isNotEmpty) key,
        },
  };

  static String _wordKey(Object? word) {
    if (word is! Map || word['korean'] is! String) return '';
    final korean = (word['korean'] as String).trim();
    final unit = word['sourceUnitId'];
    return unit is String && unit.isNotEmpty ? '$korean\n$unit' : korean;
  }

  /// Whether [local] contains every transaction in [remote]. A wallet that
  /// does not must stay out of the backup, or it would erase the other
  /// device's coins. An unreadable remote wallet may come from a newer app.
  static bool mayReplaceWallet(String local, Object? remote) {
    if (remote == null || remote == '') return true;
    if (remote is! String) return false;
    try {
      return YeopjeonWallet.decode(local).dominates(
        YeopjeonWallet.decode(remote),
      );
    } on FormatException {
      return false;
    }
  }

  /// Merges the locally captured [payload] with the document it will replace.
  static Map<String, dynamic> payload(
    Map<String, dynamic> payload,
    Map<String, dynamic>? remote, {
    Map<String, Set<String>> seenPacks = const {},
  }) {
    if (remote == null) return payload;
    final result = Map<String, dynamic>.of(payload);
    if ((payload['srs_json'], remote['srs_json'])
        case (final String local, final String cloud)) {
      result['srs_json'] = srs(local, cloud);
    }
    if ((payload['custom_packs_json'], remote['custom_packs_json'])
        case (final String local, final String cloud)) {
      result['custom_packs_json'] = customPacks(local, cloud, seen: seenPacks);
    }
    if (payload['yeopjeon_wallet_json'] case final String wallet
        when !mayReplaceWallet(wallet, remote['yeopjeon_wallet_json'])) {
      result.remove('yeopjeon_wallet_json');
    }
    return result;
  }

  /// Joins two streaks whose days touch or overlap.
  ///
  /// The latest streak covers its last [latestStreak] days. If the other side
  /// was opened on one of those days or the day before them, the learner had
  /// no missed day in between, so both runs are one streak. A reinstalled app
  /// starts again at day 1 before sign-in, and keeping only the newer date
  /// would lose the learner's running streak.
  static int streakForLatest({
    required String latestDate,
    required int latestStreak,
    required String otherDate,
    required int otherStreak,
  }) {
    final latest = DateTime.tryParse('${latestDate}T00:00:00Z');
    final other = DateTime.tryParse('${otherDate}T00:00:00Z');
    if (latest == null || other == null) return latestStreak;
    final gap = latest.difference(other).inDays;
    final touches = otherStreak > 0 && gap >= 0 && gap <= latestStreak;
    final continued = touches ? otherStreak + gap : 0;
    return continued > latestStreak ? continued : latestStreak;
  }

  static Map<String, dynamic>? _object(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}
