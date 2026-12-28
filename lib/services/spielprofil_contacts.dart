import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../features/spielprofil/spielprofil_draft.dart';
import 'age_gate_service.dart';
import 'local_data_lifetime.dart';

/// Consent belongs to a single operation, identity and local data lifetime.
/// Only a domain-separated lookup digest per number leaves the device. Match labels
/// come from the user's own address book and stay in process memory.
class SpielprofilContacts {
  static const _domain = 'hangul-sori/spielprofil/phone/v1:';
  static String? _resultOwner;
  static List<String> _resultNames = const [];
  static DateTime? _resultTime;
  static LocalDataLifetimeLease? _resultLease;

  int _epoch = 0;
  String? _consentingUid;
  LocalDataLifetimeLease? _consentLease;

  static User? get _user =>
      Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser;

  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static bool get hasVerifiedPhone {
    final user = _user;
    return user != null &&
        !user.isAnonymous &&
        user.phoneNumber != null &&
        user.phoneNumber!.isNotEmpty;
  }

  static bool ageEligible(String uid) {
    final draft = SpielprofilDraft.read();
    final age = draft?.accountUid == uid ? draft?.age : null;
    if (age != null) {
      return age >= AgeGateService.minGyeAge && !AgeGateService.isUnderMinAge;
    }
    return AgeGateService.isGyeAllowed;
  }

  static List<String> get matchedNames {
    final uid = _user?.uid;
    if (uid == null ||
        uid != _resultOwner ||
        _resultLease?.isCurrent != true ||
        _resultTime == null ||
        DateTime.now().difference(_resultTime!) > const Duration(minutes: 10) ||
        !ageEligible(uid)) {
      return const [];
    }
    return _resultNames;
  }

  static void _forgetResults() {
    _resultOwner = null;
    _resultNames = const [];
    _resultTime = null;
    _resultLease = null;
  }

  void clear() {
    _epoch++;
    _consentingUid = null;
    _consentLease = null;
    _forgetResults();
  }

  Future<bool> requestSync() async {
    clear();
    final uid = _user?.uid;
    if (!supported || uid == null || !ageEligible(uid)) {
      return false;
    }
    final epoch = _epoch;
    final lease = LocalDataLifetime.capture();
    try {
      final status = await FlutterContacts.permissions.request(
        PermissionType.read,
      );
      final allowed =
          status == PermissionStatus.granted ||
          status == PermissionStatus.limited;
      if (!allowed ||
          epoch != _epoch ||
          !lease.isCurrent ||
          _user?.uid != uid) {
        return false;
      }
      _consentingUid = uid;
      _consentLease = lease;
      return true;
    } on Exception {
      return false;
    }
  }

  static Future<Map<Object?, Object?>> _call(
    String uid,
    Map<String, Object> data,
  ) async {
    if (_user?.uid != uid) {
      throw StateError('Account changed');
    }
    final fn = FirebaseFunctions.instanceFor(region: 'europe-west3')
        .httpsCallable(
          'spielprofilContacts',
          options: HttpsCallableOptions(limitedUseAppCheckToken: true),
        );
    final response = await fn.call<Object?>({'owner': uid, ...data});
    if (_user?.uid != uid || response.data is! Map) {
      throw StateError('Contact discovery unavailable');
    }
    return Map<Object?, Object?>.from(response.data! as Map);
  }

  static Future<bool> visibility() async {
    final uid = _user?.uid;
    if (uid == null || !hasVerifiedPhone) {
      return false;
    }
    return (await _call(uid, {'operation': 'status'}))['enabled'] == true;
  }

  static Future<void> setVisibility(bool enabled) async {
    final uid = _user?.uid;
    if (uid == null || (enabled && (!hasVerifiedPhone || !ageEligible(uid)))) {
      throw StateError('Phone verification and age declaration required');
    }
    await _call(uid, {
      'operation': 'visibility',
      'enabled': enabled,
      'ageEligible': ageEligible(uid),
    });
  }

  @visibleForTesting
  static String? lookupDigest(String raw, IsoCode country) {
    try {
      final number = PhoneNumber.parse(raw, callerCountry: country);
      if (!number.isValid()) {
        return null;
      }
      return sha256
          .convert(utf8.encode('$_domain${number.international}'))
          .toString();
    } on Exception {
      return null;
    }
  }

  Future<void> finish() async {
    final uid = _consentingUid;
    final lease = _consentLease;
    _consentingUid = null;
    _consentLease = null;
    final epoch = _epoch;
    if (lease == null) {
      return;
    }
    bool active() =>
        uid != null &&
        epoch == _epoch &&
        lease.isCurrent &&
        _user?.uid == uid &&
        hasVerifiedPhone &&
        ageEligible(uid);
    if (!supported || uid == null || !active()) {
      return;
    }
    final user = _user!;
    await user.getIdToken(true);
    if (!active() ||
        !await FlutterContacts.permissions.has(PermissionType.read) ||
        !active()) {
      return;
    }
    final country = PhoneNumber.parse(user.phoneNumber!).isoCode;
    final entries = await FlutterContacts.getAll(
      properties: {ContactProperty.phone},
    );
    if (!active()) {
      return;
    }
    final labels = <String, String>{};
    for (final contact in entries) {
      for (final phone in contact.phones) {
        final value = phone.normalizedNumber;
        final digest = lookupDigest(
          value == null || value.isEmpty ? phone.number : value,
          country,
        );
        if (digest != null) {
          labels.putIfAbsent(digest, () {
            final name = contact.displayName?.trim();
            return name == null || name.isEmpty ? phone.number : name;
          });
        }
      }
    }
    final hashes = labels.keys.toList(growable: false);
    final matches = <String>{};
    for (var start = 0; start < hashes.length && active(); start += 300) {
      final batch = hashes.sublist(
        start,
        (start + 300).clamp(0, hashes.length),
      );
      final result = await _call(uid, {
        'operation': 'match',
        'ageEligible': true,
        'hashes': batch,
      });
      if (!active()) {
        return;
      }
      final indices = result['matches'];
      if (indices is! List) {
        throw StateError('Invalid contact discovery response');
      }
      for (final index in indices.whereType<int>()) {
        if (index >= 0 && index < batch.length) {
          matches.add(labels[batch[index]]!);
        }
      }
      // An interrupted or rate-limited later batch retains any completed matches.
      _resultOwner = uid;
      _resultNames = List.unmodifiable(matches);
      _resultTime = DateTime.now();
      _resultLease = lease;
    }
  }
}
