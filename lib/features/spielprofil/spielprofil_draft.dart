import 'dart:convert';

import '../../services/auth_service.dart';
import '../../services/local_data_lifetime.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';

enum SpielprofilStep { select, profile, account, contacts, phone, complete }

/// The entire local draft is replaced in a single preference write. An SMS
/// challenge, phone number, and address book never enter this record.
class SpielprofilDraft {
  const SpielprofilDraft({
    this.step = SpielprofilStep.select,
    this.character = 1,
    this.name = '',
    this.age,
    this.accountUid = '',
  });

  final SpielprofilStep step;
  final int character;
  final String name;
  final int? age;
  final String accountUid;

  static SpielprofilDraft? read() {
    final raw = Storage.spielprofilRecord;
    if (raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return const SpielprofilDraft();
      final character = json['character'];
      final age = json['age'];
      final name = json['name'];
      final accountUid = json['accountUid'];
      final stage = SpielprofilStep.values
          .where((step) => step.name == json['step'])
          .firstOrNull;
      final usableProfile =
          name is String &&
          name.trim().isNotEmpty &&
          age is int &&
          age >= 1 &&
          age <= 120;
      return SpielprofilDraft(
        step: switch (stage) {
          SpielprofilStep.complete => SpielprofilStep.complete,
          SpielprofilStep.select || null => SpielprofilStep.select,
          _ => usableProfile ? stage : SpielprofilStep.profile,
        },
        character: character is int && character >= 1 && character <= 12
            ? character
            : 1,
        name: name is String ? name : '',
        age: age is int && age >= 1 && age <= 120 ? age : null,
        accountUid: accountUid is String ? accountUid : '',
      );
    } on FormatException {
      return const SpielprofilDraft();
    }
  }

  /// Completed guest records may predate account ownership. Never use a
  /// previous account's engraved name for the current player.
  static String? completedNameFor(AuthAccountSnapshot account) {
    final draft = read();
    if (draft == null || draft.step != SpielprofilStep.complete) return null;
    final localGuest =
        !account.providers.isDurable &&
        (account.uid == null || account.isAnonymous);
    final sameOwner = draft.accountUid.isEmpty
        ? localGuest
        : draft.accountUid == account.uid;
    final name = draft.name.trim();
    return sameOwner && name.isNotEmpty ? name : null;
  }

  static Future<void> beginIfAbsent() async {
    if (Storage.spielprofilRecord.isEmpty) {
      await const SpielprofilDraft().save(LocalDataLifetime.capture());
    }
  }

  /// Older guest profiles and profiles created offline may have no Firebase UID.
  static String? completedNameFor(AuthAccountSnapshot account) {
    final draft = read();
    if (draft == null || draft.step != SpielprofilStep.complete) return null;
    final localGuest =
        !account.providers.isDurable &&
        (account.uid == null || account.isAnonymous);
    final sameOwner = draft.accountUid.isEmpty
        ? localGuest
        : draft.accountUid == account.uid;
    final name = draft.name.trim();
    return sameOwner && name.isNotEmpty ? name : null;
  }

  SpielprofilDraft copyWith({
    SpielprofilStep? step,
    int? character,
    String? name,
    int? age,
    String? accountUid,
  }) => SpielprofilDraft(
    step: step ?? this.step,
    character: character ?? this.character,
    name: name ?? this.name,
    age: age ?? this.age,
    accountUid: accountUid ?? this.accountUid,
  );

  Future<void> save(LocalDataLifetimeLease lease) =>
      Storage.setSpielprofilRecord(
        jsonEncode({
          'step': step.name,
          'character': character,
          'name': name,
          'age': age,
          'accountUid': accountUid,
        }),
        assertCurrentWrite: lease.assertCurrent,
      );
}
