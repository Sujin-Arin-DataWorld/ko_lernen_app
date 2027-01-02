import '../models/practice_history.dart';
import 'practice_history_store.dart';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../models/learner_level.dart';
import '../features/content_learning/content_learning_service.dart';
import '../features/content_learning/content_learning_state.dart';
import 'account/cloud_backup_merge.dart';
import 'account/cloud_read_result.dart';
import 'account/cloud_restore_result.dart';
import 'account/cloud_write_session.dart';
import 'account/account_reconciliation_field_policy.dart';
import 'account/reconciliation_errors.dart';
import 'auth_service.dart';
import 'bookshelf_service.dart';
import 'cloud_sync_service.dart';
import 'course_progress_service.dart';
import 'custom_pack_service.dart';
import 'firestore_progress_service.dart';
import 'diagnostics_service.dart';
import 'ildu_world_state_service.dart';
import 'legacy_hanok_v1_importer.dart';
import 'local_data_lifetime.dart';
import 'net/sori_net.dart';
import 'pack_progress_service.dart';
import 'storage_service.dart';
import 'privacy_consent_service.dart';
import 'stamp_entitlement_reconciler.dart';
import 'yeopjeon_service.dart';
import '../models/yeopjeon_wallet.dart';

/// 1-Weg-Sync: Storage (lokal) ↔ Firestore (Cloud, `users/{uid}`).
///
/// - Local = source of truth während des Spielens.
/// - Backup: lokale Werte → Firestore.
/// - Restore: Firestore → lokale Werte — **additiv / max-merge, kein Clobber**.
///
/// Felder: Spiel-Statistik (vok/chosung/wordle/grammar/app) + **Fortschritt
/// (xp/level/stamps/quests) + SRS-Deck + Custom-Packs + Bücherregal**
/// (sonst Verlust bei Reinstall/Gerätewechsel). packs werden separat von
/// `firestore_progress_service` synchronisiert → hier nicht dupliziert.
/// Bookshelf data is canonical in immutable generations owned by
/// `BookshelfService`. `bookshelf_json` is accepted only as legacy restore
/// input and is never emitted by this root-document writer.
class CloudSync {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static const Set<String> _restorableAccountFields = <String>{
    'vok',
    'chosung',
    'wordle',
    'grammar',
    'app',
    'progress',
    'srs_json',
    'wrong_count_json',
    'custom_packs_json',
    'bookshelf_json',
    'course_mastery_json',
    'ildu_world_state_json',
    'hanok_state_json',
    'study_log_json',
    'gram_plan_json',
    'content_learning_json',
    'hanok_practice_json',
    'yeopjeon_wallet_json',
  };
  static Future<CloudWriteResult> Function()? _backupWithResultForTesting;
  static Future<CloudRestoreResult> Function()? _restoreWithResultForTesting;
  static Future<bool> Function()? _restoreForTesting;

  static DocumentReference<Map<String, dynamic>>? get _doc {
    final uid = AuthService.cloudBackupUid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid);
  }

  /// Reines Backup-Payload (ohne Firestore-I/O, ohne `updated_at`) — testbar.
  /// A course snapshot is included only after the serialized capture path has
  /// catalog-validated canonical v2 state (and completed any safe migration).
  static Future<Map<String, dynamic>> buildBackupPayload({
    CourseMasteryLocalCapture? courseMasteryCapture,
    IlDuWorldStateLocalCapture? ilduWorldStateCapture,
  }) async {
    PackCompletionStorage.assertSnapshotReady();
    Storage.assertSrsSnapshotReady();
    final payload = _captureCounterBackupFields();
    // ⚠️ 손상 격리 중인 SRS 덱은 **업로드하지 않는다.** 올리면 로컬 한 대의
    // 손상이 클라우드의 멀쩡한 백업을 덮어써서 모든 기기로 번진다.
    // 이 write 는 `SetOptions(merge: true)` 라 키를 빼면 서버의 기존 값이
    // 그대로 남는다 = 복구 경로가 살아 있다.
    if (!Storage.srsIsQuarantined) {
      payload['srs_json'] = Storage.srsRawJson;
    }
    // 오답 카운터 — SRS 만 복원되고 이게 빠지면 재설치 후 Extra-Lernset 이
    // 조용히 쪼그라든다. SRS 와 짝으로 백업.
    payload['wrong_count_json'] = Storage.wrongCountRawJson;
    final contentLearningJson = Storage.contentLearningRawJson;
    if (contentLearningJson.isNotEmpty) {
      ContentLearningState.decode(contentLearningJson);
      payload['content_learning_json'] = contentLearningJson;
    }
    final practiceJson = Storage.hanokPracticeRawJson;
    if (practiceJson.isNotEmpty) {
      PracticeHistory.decode(practiceJson);
      payload['hanok_practice_json'] = practiceJson;
    }
    final walletJson = await YeopjeonService.captureBackupJson();
    if (walletJson != null) {
      payload['yeopjeon_wallet_json'] = walletJson;
    }
    final studyLog = <String, List<String>>{
      for (final dateIso in Storage.studyLogDates())
        dateIso: Storage.studyLogIdsFor(dateIso),
    };
    if (studyLog.isNotEmpty) {
      payload['study_log_json'] = jsonEncode(studyLog);
    }
    final grammarPlanJson = _rawJsonObject(Storage.grammarPlanRawJson);
    if (grammarPlanJson != null) {
      payload['gram_plan_json'] = grammarPlanJson;
    }
    final customPacks = _portableStructuredJson(
      Storage.customPacksRawJson,
      stripBookshelfThumbnail: false,
    );
    if (customPacks != null) {
      payload['custom_packs_json'] = customPacks;
    }
    final courseCapture =
        courseMasteryCapture ?? await _captureCourseMasteryForBackup();
    if (courseCapture?.snapshot case final courseMastery?) {
      payload['course_mastery_json'] = jsonEncode(courseMastery.toJson());
    }
    final ilduCapture =
        ilduWorldStateCapture ??
        await const IlDuWorldStateService().captureForCloudReconciliation();
    if (ilduCapture.state case final state?) {
      payload['ildu_world_state_json'] = jsonEncode(state.toJson());
    }
    return payload;
  }

  static Map<String, dynamic> _captureCounterBackupFields() =>
      <String, dynamic>{
        'vok': {
          'correct': Storage.vokCorrect,
          'wrong': Storage.vokWrong,
          'skipped': Storage.vokSkipped,
          'last_idx': Storage.vokLastIdx,
          'seen_ids': Storage.vokSeenIds,
        },
        'chosung': {
          'correct': Storage.chosungCorrect,
          'wrong': Storage.chosungWrong,
        },
        'wordle': {
          'wins': Storage.wordleWins,
          'losses': Storage.wordleLosses,
          'streak': Storage.wordleStreak,
          'best_streak': Storage.wordleBestStreak,
        },
        'grammar': {
          'last_idx': Storage.grammarLastIdx,
          'seen': Storage.grammarSeen,
        },
        'app': {
          'last_open': Storage.lastOpenDate,
          'streak_days': Storage.streakDays,
          'best_streak': Storage.bestStreak,
        },
        // Phase 1~8 Fortschritt (Reinstall/Gerätewechsel-Schutz).
        'progress': {
          'xp': Storage.xp,
          'level': Storage.userLevelCode,
          'earned_stamps': Storage.earnedStamps,
          'quest_completions': Storage.questCompletions,
          // 사랑방 장식은 중복 없는 보유 컬렉션이라 기기 간 합집합 복원이
          // 가능하다. 미개봉 꾸러미/슬롯 배치는 고유 보상 id·충돌 정책이
          // 확정될 때까지 의도적으로 이 스냅샷에 넣지 않는다.
          'owned_decor': Storage.ownedDecor,
          // Free gate, book, yard and wall steps. Omitted while empty so older
          // backups and accounts that never opened the ruin keep their shape.
          if (Storage.hanokRuinSteps.isNotEmpty)
            'hanok_ruin_steps': Storage.hanokRuinSteps,
          if (Storage.travelerId case final traveler?) 'traveler': traveler,
        },
      };

  /// Synchronous, read-only fields used by the owned preview/native guards.
  /// Course, world, packs, SRS and wallet keep their existing separate owners.
  static Map<String, dynamic> captureReconciliationFields() {
    final fields = _captureCounterBackupFields();
    (fields['progress'] as Map<String, dynamic>)['level'] =
        Storage.captureLearnerGoalForReconciliation();
    fields['wrong_count_json'] = Storage.wrongCountRawJson;
    final content = Storage.contentLearningRawJson;
    if (content.isNotEmpty) {
      ContentLearningState.decode(content);
      fields['content_learning_json'] = content;
    }
    final practice = Storage.hanokPracticeRawJson;
    if (practice.isNotEmpty) {
      PracticeHistory.decode(practice);
      fields['hanok_practice_json'] = practice;
    }
    final study = Storage.captureStudyLogRawJsonForReconciliation();
    if ((jsonDecode(study) as Map).isNotEmpty) {
      fields['study_log_json'] = study;
    }
    final grammar = Storage.captureGrammarPlanRawJsonForReconciliation();
    if (grammar.isNotEmpty) {
      fields['gram_plan_json'] = grammar;
    }
    return fields;
  }

  /// Lokale Werte → Firestore. Idempotent.
  static Future<void> backup() async {
    await backupWithResult();
  }

  static Future<CloudWriteResult> backupWithResult({
    LocalDataLifetimeLease? localDataLifetime,
  }) {
    // Capture at public-operation admission, before the account gate can wait.
    // A reset during that wait must cancel the old lifetime's upload.
    final lifetime = localDataLifetime ?? LocalDataLifetime.capture();
    return AuthService.runCloudBackupDeletionAdmission(
      onAdmitted: () =>
          _backupWithResultAfterCloudBackupAdmission(localLifetime: lifetime),
      onBlocked: () async => lifetime.isCurrent
          ? CloudWriteResult.blocked
          : CloudWriteResult.stale,
    );
  }

  static Future<CloudWriteResult> _backupWithResultAfterCloudBackupAdmission({
    required LocalDataLifetimeLease localLifetime,
  }) async {
    if (!localLifetime.isCurrent) {
      return CloudWriteResult.stale;
    }
    final override = _backupWithResultForTesting;
    if (override != null) {
      final result = await override();
      return localLifetime.isCurrent ? result : CloudWriteResult.stale;
    }
    final uid = AuthService.cloudBackupUid;
    if (uid == null) {
      return CloudWriteResult.blocked;
    }
    DocumentReference<Map<String, dynamic>>? ref;
    Map<String, dynamic>? payload;
    var seenPacks = const <String, Set<String>>{};
    return backupWithSession(
      sessions: cloudWriteSessionController,
      uid: uid,
      prepare: () async {
        ref = _db.collection('users').doc(uid);
        payload = (await buildBackupPayload())
          ..['updated_at'] = FieldValue.serverTimestamp()
          ..['sync_revision'] = FieldValue.increment(1)
          ..['reconciliation_operation_id'] = FieldValue.delete()
          ..['reconciliation_payload_hash'] = FieldValue.delete();
        seenPacks = await _recordSeenPacks(payload!['custom_packs_json']);
      },
      // Read and write in one transaction: another device may have saved since
      // this one last restored, and its words must not be overwritten.
      write: () => withNetTimeout(
        _db.runTransaction((transaction) async {
          final snapshot = await transaction.get(ref!);
          localLifetime.assertCurrent();
          if (AuthService.cloudBackupUid != uid) {
            throw const StaleLocalDataLifetimeException();
          }
          transaction.set(
            ref!,
            CloudBackupMerge.payload(
              payload!,
              snapshot.data(),
              seenPacks: seenPacks,
            ),
            SetOptions(merge: true),
          );
        }),
        scope: 'cloud_sync.backup_write',
      ),
      localDataLifetime: localLifetime,
    );
  }

  static Future<Map<String, Set<String>>> _recordSeenPacks(Object? raw) async {
    // No stored collection means a fresh install: nothing was deleted here.
    if (raw is! String || raw.isEmpty) return const {};
    await Storage.addCustomPacksSeen(CloudBackupMerge.packIdentities(raw));
    return Storage.customPacksSeen;
  }

  @visibleForTesting
  static Future<CloudWriteResult> backupWithSession({
    required CloudWriteSessionController sessions,
    required String uid,
    required Future<void> Function() prepare,
    required Future<void> Function() write,
    LocalDataLifetimeLease? localDataLifetime,
  }) async {
    final lifetime = localDataLifetime ?? LocalDataLifetime.capture();
    try {
      final result = await CloudWriteFence(sessions).run(
        uid: uid,
        prepare: () async {
          lifetime.assertCurrent();
          await prepare();
          lifetime.assertCurrent();
        },
        action: () async {
          lifetime.assertCurrent();
          await write();
          lifetime.assertCurrent();
        },
      );
      return lifetime.isCurrent ? result : CloudWriteResult.stale;
    } on StaleLocalDataLifetimeException {
      return CloudWriteResult.stale;
    } on SoriNetTimeout catch (error, stackTrace) {
      // The write may still be queued locally by Firestore and flush later —
      // retrying it here would risk a double-write, so this only reports the
      // existing "did not complete" result. Never swallowed: recorded for
      // diagnostics before returning.
      await DiagnosticsService.reportSwallowed(
        'cloud_sync.backup_write',
        error,
        stackTrace,
      );
      return lifetime.isCurrent
          ? CloudWriteResult.blocked
          : CloudWriteResult.stale;
    }
  }

  /// Payload → lokale Werte (additiv / max-merge). Testbar ohne Firestore.
  static Future<void> applyRestorePayload(
    Map<String, dynamic> data, {
    void Function()? beforeWrite,
    String Function()? courseGenerationReader,
    String Function()? ilduWorldGenerationReader,
    Future<void> Function(
      String raw, {
      required String? expectedGeneration,
      void Function()? beforeRead,
      void Function()? beforeWrite,
    })?
    courseSnapshotMerger,
    Future<void> Function(
      String raw, {
      required String? expectedGeneration,
      void Function()? beforeRead,
      void Function()? beforeWrite,
    })?
    ilduWorldStateMerger,
  }) {
    PrivacyConsentService.retireForImport();
    final localLifetime = LocalDataLifetime.capture();
    void assertWritable() {
      localLifetime.assertCurrent();
      beforeWrite?.call();
      // Keep a reset triggered by an injected/session guard from slipping
      // between that guard and the actual local mutation.
      localLifetime.assertCurrent();
    }

    return _applyRestorePayload(
      data,
      beforeWrite: assertWritable,
      courseGenerationReader: courseGenerationReader,
      courseSnapshotMerger: courseSnapshotMerger,
      ilduWorldGenerationReader: ilduWorldGenerationReader,
      ilduWorldStateMerger: ilduWorldStateMerger,
    );
  }

  static Future<void> applyReconciledRestorePayload(
    Map<String, dynamic> data, {
    required String uid,
    required CloudWriteSession session,
    required CloudWriteSessionController sessions,
    void Function()? assertCurrentLocalSource,
  }) async {
    final localLifetime = LocalDataLifetime.capture();
    void assertWritable() {
      localLifetime.assertCurrent();
      sessions.assertCurrent(session);
      assertCurrentLocalSource?.call();
      localLifetime.assertCurrent();
      sessions.assertCurrent(session);
    }

    assertWritable();
    if (session.mode != CloudWriteMode.reconciling) {
      throw StateError(
        'Validated legacy restore requires a reconciling session.',
      );
    }
    if (session.uid != uid) {
      throw StateError('Validated bookshelf restore UID does not match.');
    }
    final candidate = _validatedReconciliationFields(data);
    if (candidate.containsKey('yeopjeon_wallet_json')) {
      final current = await YeopjeonService.captureBackupJson();
      assertWritable();
      final target = candidate['yeopjeon_wallet_json'] as String;
      if (AccountReconciliationFieldPolicy.mergeWallet(current, target) !=
          AccountReconciliationFieldPolicy.mergeWallet(null, target)) {
        throw const LocalReconciliationGenerationConflict();
      }
    }
    _assertReconciliationFieldsIncluded(candidate);
    assertWritable();
    PrivacyConsentService.retireForImport();
    await _applyRestorePayload(
      candidate,
      beforeWrite: assertWritable,
      reconciliationFields: true,
      validateLegacyBookshelfRestore: (restoredJson) {
        assertWritable();
        BookshelfService.validateParentOnlyLegacyRestore(restoredJson);
      },
      onValidatedLegacyBookshelfRestored: (restoredJson) async {
        assertWritable();
        await BookshelfService.recordValidatedParentOnlyLegacyRestore(
          uid: uid,
          restoredJson: restoredJson,
          session: session,
          sessions: sessions,
          localDataLifetime: localLifetime,
        );
        assertWritable();
      },
    );
  }

  static Map<String, dynamic> _validatedReconciliationFields(
    Map<String, dynamic> data,
  ) {
    final result = Map<String, dynamic>.from(data);
    if (data.containsKey('app')) {
      final app = data['app'];
      if (app is! Map<String, dynamic>) {
        throw const FormatException('Invalid reconciliation app state.');
      }
      if (app.containsKey('last_open') || app.containsKey('streak_days')) {
        final date = app['last_open'];
        final streak = app['streak_days'];
        if (streak is! int ||
            streak < 0 ||
            (_validIsoDate(date) == null && !(date == '' && streak == 0))) {
          throw const FormatException('Invalid committed app streak pair.');
        }
      }
    }
    if (data.containsKey('study_log_json')) {
      final raw = data['study_log_json'];
      final validated = AccountReconciliationFieldPolicy.mergeStudyLog(
        null,
        raw,
      );
      result['study_log_json'] = raw is String && raw.isNotEmpty
          ? raw
          : validated;
    }
    if (data.containsKey('gram_plan_json')) {
      final raw = data['gram_plan_json'];
      final validated = AccountReconciliationFieldPolicy.mergeGrammarPlan(
        null,
        raw,
      );
      result['gram_plan_json'] = raw is String && raw.isNotEmpty
          ? raw
          : validated;
    }
    if (data.containsKey('yeopjeon_wallet_json')) {
      AccountReconciliationFieldPolicy.mergeWallet(
        null,
        data['yeopjeon_wallet_json'],
      );
    }
    if (data.containsKey('progress')) {
      final progress = data['progress'];
      if (progress is! Map<String, dynamic>) {
        throw const FormatException('Invalid reconciliation progress.');
      }
      final normalized = Map<String, dynamic>.from(progress);
      if (progress.containsKey('level')) {
        normalized['level'] = AccountReconciliationFieldPolicy.mergeLearnerGoal(
          null,
          progress['level'],
        );
      }
      result['progress'] = normalized;
    }
    return result;
  }

  static void _assertReconciliationFieldsIncluded(
    Map<String, dynamic> candidate,
  ) {
    if (candidate.containsKey('study_log_json')) {
      final current = Storage.captureStudyLogRawJsonForReconciliation();
      final target = candidate['study_log_json'] as String;
      if (AccountReconciliationFieldPolicy.mergeStudyLog(current, target) !=
          AccountReconciliationFieldPolicy.mergeStudyLog(null, target)) {
        throw const LocalReconciliationGenerationConflict();
      }
    }
    if (candidate.containsKey('gram_plan_json')) {
      final current = Storage.captureGrammarPlanRawJsonForReconciliation();
      final target = candidate['gram_plan_json'] as String;
      if (AccountReconciliationFieldPolicy.mergeGrammarPlan(current, target) !=
          AccountReconciliationFieldPolicy.mergeGrammarPlan(null, target)) {
        throw const LocalReconciliationGenerationConflict();
      }
    }
    final progress = candidate['progress'];
    if (progress is Map<String, dynamic> && progress.containsKey('level')) {
      final target = progress['level'];
      if (AccountReconciliationFieldPolicy.mergeLearnerGoal(
            Storage.captureLearnerGoalForReconciliation(),
            target,
          ) !=
          target) {
        throw const LocalReconciliationGenerationConflict();
      }
    }
  }

  static Future<void> _applyRestorePayload(
    Map<String, dynamic> data, {
    void Function()? beforeWrite,
    bool reconciliationFields = false,
    void Function(String restoredJson)? validateLegacyBookshelfRestore,
    Future<void> Function(String restoredJson)?
    onValidatedLegacyBookshelfRestored,
    String Function()? courseGenerationReader,
    String Function()? ilduWorldGenerationReader,
    Future<void> Function(
      String raw, {
      required String? expectedGeneration,
      void Function()? beforeRead,
      void Function()? beforeWrite,
    })?
    courseSnapshotMerger,
    Future<void> Function(
      String raw, {
      required String? expectedGeneration,
      void Function()? beforeRead,
      void Function()? beforeWrite,
    })?
    ilduWorldStateMerger,
  }) async {
    final rawWallet = data['yeopjeon_wallet_json'];
    if (data.containsKey('hanok_practice_json')) {
      final raw = data['hanok_practice_json'];
      if (raw is! String || raw.isEmpty) {
        throw const FormatException('Invalid practice backup.');
      }
      // Validate both histories before applying unrelated restored progress.
      PracticeHistory.mergeJson(Storage.hanokPracticeRawJson, raw);
    }
    if (data.containsKey('yeopjeon_wallet_json')) {
      if (rawWallet is! String || rawWallet.isEmpty) {
        throw const FormatException('Invalid Yeopjeon wallet backup.');
      }
      YeopjeonWallet.decode(rawWallet);
      if (reconciliationFields) {
        await YeopjeonService.assertRestoreCompatible(rawWallet);
      }
    }
    await PackCompletionStorage.retire(beforeRetire: beforeWrite);
    PackCompletionStorage.assertSnapshotReady();
    Storage.assertSrsSnapshotReady();
    final vok = _map(data['vok']);
    final wrongCountJson = _structuredJson(
      data['wrong_count_json'],
      hasExpectedShape: (decoded) => decoded is Map,
    );
    final cloudVokCorrect = _nonNegativeInt(vok['correct']);
    final cloudVokWrong = _nonNegativeInt(vok['wrong']);
    final cloudVokSkipped = _nonNegativeInt(vok['skipped']);
    final cloudVokCursor = _nonNegativeInt(vok['last_idx']);
    final cloudVokSeen = _stringValues(vok['seen_ids']).toList();
    if (cloudVokCorrect != null ||
        cloudVokWrong != null ||
        cloudVokSkipped != null ||
        cloudVokCursor != null ||
        cloudVokSeen.isNotEmpty ||
        wrongCountJson != null) {
      await Storage.restoreVocabularyProgress(
        minimumCorrect: cloudVokCorrect,
        minimumWrong: cloudVokWrong,
        minimumSkipped: cloudVokSkipped,
        cursor: cloudVokCursor,
        seenIds: cloudVokSeen,
        wrongCountJson: wrongCountJson,
        assertCurrentWrite: beforeWrite,
      );
    }

    final ch = _map(data['chosung']);
    await _maxMergeInt(
      ch['correct'],
      Storage.chosungCorrect,
      Storage.setChosungCorrect,
      beforeWrite: beforeWrite,
    );
    await _maxMergeInt(
      ch['wrong'],
      Storage.chosungWrong,
      Storage.setChosungWrong,
      beforeWrite: beforeWrite,
    );

    final wordle = _map(data['wordle']);
    final wordleWasUninitialized =
        Storage.wordleWins == 0 &&
        Storage.wordleLosses == 0 &&
        Storage.wordleStreak == 0 &&
        Storage.wordleBestStreak == 0;
    await _maxMergeInt(
      wordle['wins'],
      Storage.wordleWins,
      Storage.setWordleWins,
      beforeWrite: beforeWrite,
    );
    await _maxMergeInt(
      wordle['losses'],
      Storage.wordleLosses,
      Storage.setWordleLosses,
      beforeWrite: beforeWrite,
    );
    await _maxMergeInt(
      wordle['best_streak'],
      Storage.wordleBestStreak,
      Storage.setWordleBestStreak,
      beforeWrite: beforeWrite,
    );
    final cloudWordleStreak = _nonNegativeInt(wordle['streak']);
    if (wordleWasUninitialized && cloudWordleStreak != null) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.setWordleStreak(cloudWordleStreak),
      );
      if (cloudWordleStreak > Storage.wordleBestStreak) {
        await _guardedWrite(
          beforeWrite,
          () => Storage.setWordleBestStreak(cloudWordleStreak),
        );
      }
    }

    final grammar = _map(data['grammar']);
    final grammarWasUninitialized =
        Storage.grammarLastIdx == 0 && Storage.grammarSeen.isEmpty;
    final cloudGrammarCursor = _nonNegativeInt(grammar['last_idx']);
    if (grammarWasUninitialized && cloudGrammarCursor != null) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.setGrammarLastIdx(cloudGrammarCursor),
      );
    }
    for (final pat in _stringValues(grammar['seen'])) {
      await _guardedWrite(beforeWrite, () => Storage.addGrammarSeen(pat));
    }

    final app = _map(data['app']);
    await _maxMergeInt(
      app['best_streak'],
      Storage.bestStreak,
      Storage.setBestStreak,
      beforeWrite: beforeWrite,
    );
    final cloudLastOpen = _validIsoDate(app['last_open']);
    final cloudCurrentStreak = _nonNegativeInt(app['streak_days']);
    if (reconciliationFields && app.containsKey('last_open')) {
      await Storage.applyAppStreakPairForReconciliation(
        app['last_open'] as String,
        app['streak_days'] as int,
        assertCurrentWrite: beforeWrite,
      );
      if (Storage.streakDays > Storage.bestStreak) {
        await _guardedWrite(
          beforeWrite,
          () => Storage.setBestStreak(Storage.streakDays),
        );
      }
    } else if (cloudLastOpen != null && cloudCurrentStreak != null) {
      final localLastOpen = _validIsoDate(Storage.lastOpenDate);
      final cloudIsLatest =
          localLastOpen == null ||
          cloudLastOpen.date.isAfter(localLastOpen.date);
      final localStreak = Storage.streakDays;
      final streak = CloudBackupMerge.streakForLatest(
        latestDate: cloudIsLatest ? cloudLastOpen.source : localLastOpen.source,
        latestStreak: cloudIsLatest ? cloudCurrentStreak : localStreak,
        otherDate: cloudIsLatest
            ? (localLastOpen?.source ?? '')
            : cloudLastOpen.source,
        otherStreak: cloudIsLatest ? localStreak : cloudCurrentStreak,
      );
      if (cloudIsLatest) {
        await _guardedWrite(
          beforeWrite,
          () => Storage.setLastOpenDate(cloudLastOpen.source),
        );
      }
      if (streak != localStreak) {
        await _guardedWrite(beforeWrite, () => Storage.setStreakDays(streak));
      }
      if (Storage.streakDays > Storage.bestStreak) {
        await _guardedWrite(
          beforeWrite,
          () => Storage.setBestStreak(Storage.streakDays),
        );
      }
    }

    // ── Fortschritt (additiv / max) ──
    final progress = _map(data['progress']);
    await _maxMergeInt(
      progress['xp'],
      Storage.xp,
      Storage.setXp,
      beforeWrite: beforeWrite,
    );
    final lvl = _supportedLevel(progress['level']);
    if (lvl != null && Storage.userLevelCode == null) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.setUserLevelCode(lvl),
      ); // aktives Level nicht überschreiben
    }
    for (final stamp in _stringValues(progress['earned_stamps'])) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.addEarnedStamp(stamp),
      ); // Union
    }
    for (final slug in _stringValues(progress['owned_decor'])) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.addOwnedDecor(slug),
      ); // Union — duplicate safe by Storage contract
    }
    final traveler = progress['traveler'];
    if (traveler is String &&
        traveler.isNotEmpty &&
        traveler.length <= 64 &&
        Storage.travelerId == null) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.setTravelerId(traveler),
      ); // Eine lokale Wahl nicht überschreiben
    }
    final ruinSteps = _stringValues(progress['hanok_ruin_steps']).toList();
    if (ruinSteps.isNotEmpty) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.addHanokRuinSteps(ruinSteps),
      ); // Union
    }
    final questCompletions = _map(progress['quest_completions']);
    for (final entry in questCompletions.entries) {
      final questId = entry.key;
      final completedAt = entry.value;
      if (questId is! String || completedAt is! String) {
        continue;
      }
      final parsedAt = _strictUtcTimestamp(completedAt);
      if (questId.isEmpty ||
          parsedAt == null ||
          Storage.hasQuestCompleted(questId)) {
        continue;
      }
      await _guardedWrite(
        beforeWrite,
        () => Storage.markQuestCompleted(questId, at: parsedAt),
      );
    }

    // ── SRS-Deck & Wort-Packs: je Karte/Wort zusammenführen ──
    final srsJson = _structuredJson(
      data['srs_json'],
      hasExpectedShape: (decoded) => decoded is Map,
    );
    if (srsJson != null) {
      final local = Storage.srsRawJson;
      if (local.isEmpty) {
        await _guardedWrite(beforeWrite, () => Storage.setSrsRawJson(srsJson));
      } else if (CloudBackupMerge.srs(local, srsJson) != local) {
        await _guardedWrite(
          beforeWrite,
          () => Storage.mergeSrsRawJson(
            (current) => CloudBackupMerge.srs(current, srsJson),
          ),
        );
      }
    }
    final customPacksJson = _portableRestoreJson(
      data['custom_packs_json'],
      stripBookshelfThumbnail: false,
    );
    if (customPacksJson != null && Storage.customPacksRawJson.isEmpty) {
      await _guardedWrite(
        beforeWrite,
        () => Storage.setCustomPacksRawJson(customPacksJson),
      );
      await _recordSeenPacks(customPacksJson);
    } else if (customPacksJson != null && !reconciliationFields) {
      await CustomPackService.mergeFromCloud(
        customPacksJson,
        beforeWrite: beforeWrite,
      );
    }
    final bookshelfJson = _portableRestoreJson(
      data['bookshelf_json'],
      stripBookshelfThumbnail: true,
    );
    if (bookshelfJson != null && Storage.bookshelfRawJson.isEmpty) {
      validateLegacyBookshelfRestore?.call(bookshelfJson);
      await _guardedWrite(
        beforeWrite,
        () => Storage.setBookshelfRawJson(bookshelfJson),
      );
      await onValidatedLegacyBookshelfRestored?.call(bookshelfJson);
    } else if (bookshelfJson != null &&
        onValidatedLegacyBookshelfRestored != null &&
        Storage.bookshelfRawJson == bookshelfJson) {
      // A prior strict local write may have succeeded while the durable
      // approval write failed. Revalidate and complete the approval on retry.
      validateLegacyBookshelfRestore?.call(bookshelfJson);
      await onValidatedLegacyBookshelfRestored(bookshelfJson);
    }

    final studyLogJson = _structuredJson(
      data['study_log_json'],
      hasExpectedShape: (decoded) => decoded is Map,
    );
    if (studyLogJson != null) {
      final decoded = jsonDecode(studyLogJson);
      if (decoded is Map) {
        for (final entry in decoded.entries) {
          if (reconciliationFields) {
            await _guardedWrite(
              beforeWrite,
              () => Storage.applyStudyLogDateForReconciliation(
                entry.key as String,
                (entry.value as List).cast<String>(),
                assertCurrentWrite: beforeWrite,
              ),
            );
            continue;
          }
          final dateIso = entry.key;
          if (dateIso is! String || !_isCanonicalStudyLogDate(dateIso)) {
            continue;
          }
          // Local wins by date. A wrong-typed local preference intentionally
          // reads as empty here; the strict Storage helper will preserve it.
          if (Storage.studyLogIdsFor(dateIso).isNotEmpty ||
              entry.value is! List) {
            continue;
          }
          final remoteIds = <String>[];
          final seenIds = <String>{};
          for (final value in entry.value as List) {
            if (value is! String ||
                value.trim().isEmpty ||
                !seenIds.add(value)) {
              continue;
            }
            remoteIds.add(value);
            if (remoteIds.length == 500) {
              break;
            }
          }
          if (remoteIds.isEmpty) {
            continue;
          }
          await _guardedWrite(beforeWrite, () async {
            switch (await Storage.restoreStudyLogDateForRestore(
              dateIso,
              remoteIds,
              assertCurrentWrite: beforeWrite,
            )) {
              case StudyLogDateRestoreResult.written:
              case StudyLogDateRestoreResult.skippedExisting:
              case StudyLogDateRestoreResult.skippedRecoveryValue:
                break;
            }
          });
        }
      }
    }
    final grammarPlanJson = _rawJsonObject(data['gram_plan_json']);
    if (data.containsKey('content_learning_json')) {
      final raw = data['content_learning_json'];
      if (raw is! String || raw.isEmpty) {
        throw const FormatException('Invalid content learning backup.');
      }
      await _guardedWrite(
        beforeWrite,
        () => ContentLearningService.mergeCloudJson(
          raw,
          beforeWrite: beforeWrite,
        ),
      );
    }
    if (data.containsKey('hanok_practice_json')) {
      final raw = data['hanok_practice_json'];
      if (raw is! String || raw.isEmpty) {
        throw const FormatException('Invalid practice backup.');
      }
      await _guardedWrite(
        beforeWrite,
        () =>
            PracticeHistoryStore.mergeCloudJson(raw, beforeWrite: beforeWrite),
      );
    }
    if (grammarPlanJson != null) {
      await _guardedWrite(beforeWrite, () async {
        if (reconciliationFields) {
          await Storage.applyGrammarPlanRawJsonForReconciliation(
            grammarPlanJson,
            assertCurrentWrite: beforeWrite,
          );
          return;
        }
        switch (await Storage.setGrammarPlanRawJsonForRestore(
          grammarPlanJson,
          assertCurrentWrite: beforeWrite,
        )) {
          case GrammarPlanRestoreResult.written:
          case GrammarPlanRestoreResult.skippedExisting:
          case GrammarPlanRestoreResult.skippedRecoveryValue:
            break;
        }
      });
    }

    if (data.containsKey('course_mastery_json')) {
      final rawCourseMastery = data['course_mastery_json'];
      if (rawCourseMastery is! String || rawCourseMastery.trim().isEmpty) {
        throw const FormatException(
          'Course mastery cloud data must be nonempty JSON.',
        );
      }
      beforeWrite?.call();
      final generation =
          (courseGenerationReader ??
          () => Storage.courseMasterySnapshotRawJson)();
      final merger = courseSnapshotMerger;
      if (merger != null) {
        await merger(
          rawCourseMastery,
          expectedGeneration: generation.isEmpty ? null : generation,
          beforeRead: beforeWrite,
          beforeWrite: beforeWrite,
        );
      } else {
        await CourseProgressService.shared.mergeCloudSnapshotJson(
          rawCourseMastery,
          expectedGeneration: generation.isEmpty ? null : generation,
          beforeRead: beforeWrite,
          beforeWrite: beforeWrite,
        );
      }
    }
    final rawV3 = data['ildu_world_state_json'];
    final rawLegacy = data['hanok_state_json'];
    final rawState = rawV3 ?? rawLegacy;
    if (rawState != null) {
      if (rawState is! String || rawState.trim().isEmpty) {
        throw const FormatException('IlDu cloud data must be nonempty JSON.');
      }
      final decoded = rawV3 != null
          ? const IlDuWorldStateService().decode(rawState)
          : LegacyHanokV1Importer.decode(rawState);
      final normalized = jsonEncode(decoded.toJson());
      beforeWrite?.call();
      final generation =
          (ilduWorldGenerationReader ?? () => Storage.ilduWorldStateRawJson)();
      final merger = ilduWorldStateMerger;
      if (merger != null) {
        await merger(
          normalized,
          expectedGeneration: generation,
          beforeRead: beforeWrite,
          beforeWrite: beforeWrite,
        );
      } else {
        await const IlDuWorldStateService().mergeCloudSnapshotJson(
          normalized,
          expectedGeneration: generation,
          beforeRead: beforeWrite,
          beforeWrite: beforeWrite,
        );
      }
    }
    if (rawWallet is String) {
      try {
        await _guardedWrite(
          beforeWrite,
          () => YeopjeonService.restoreFromCloudJson(
            rawWallet,
            beforeWrite: beforeWrite,
          ),
        );
      } on YeopjeonWalletConflict catch (error, stackTrace) {
        if (reconciliationFields) rethrow;
        // Both wallets stay as they are: this device keeps its own, and the
        // backup leaves the cloud one alone. Stopping here instead would end
        // all syncing for a learner who uses two devices.
        await DiagnosticsService.reportSwallowed(
          'cloud_sync.wallet_conflict',
          error,
          stackTrace,
        );
      }
    } else if (data.containsKey('course_mastery_json')) {
      await _guardedWrite(
        beforeWrite,
        () => YeopjeonService.grandfatherLegacyCloudProgress(
          beforeWrite: beforeWrite,
        ),
      );
    }
  }

  static Map<dynamic, dynamic> _map(Object? value) {
    return value is Map ? value : const {};
  }

  static int? _nonNegativeInt(Object? value) {
    if (value is int) {
      return value >= 0 ? value : null;
    }
    if (value is num && value.isFinite && value == value.truncate()) {
      final integer = value.toInt();
      return integer >= 0 ? integer : null;
    }
    return null;
  }

  static String? _nonEmptyString(Object? value) {
    if (value is! String) {
      return null;
    }
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String? _supportedLevel(Object? value) {
    return LearnerLevel.fromCode(_nonEmptyString(value))?.code;
  }

  static DateTime? _strictUtcTimestamp(String value) {
    if (!RegExp(
      r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}(?:\d{3})?Z$',
    ).hasMatch(value)) {
      return null;
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null || !parsed.isUtc || parsed.toIso8601String() != value) {
      return null;
    }
    return parsed;
  }

  static String? _structuredJson(
    Object? value, {
    required bool Function(Object? decoded) hasExpectedShape,
  }) {
    final json = _nonEmptyString(value);
    if (json == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(json);
      return hasExpectedShape(decoded) ? json : null;
    } on FormatException {
      return null;
    }
  }

  /// Validates a JSON object while retaining its original source bytes.
  static String? _rawJsonObject(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }
    try {
      return jsonDecode(value) is Map ? value : null;
    } on FormatException {
      return null;
    }
  }

  static bool _isCanonicalStudyLogDate(String dateIso) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateIso)) {
      return false;
    }
    final parsed = DateTime.tryParse(dateIso);
    return parsed != null &&
        '${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}' ==
            dateIso;
  }

  static Future<CourseMasteryLocalCapture?>
  _captureCourseMasteryForBackup() async {
    try {
      return await CourseProgressService.shared.captureForCloudReconciliation();
    } catch (_) {
      // Course data is optional in the root payload. A malformed, unsupported,
      // catalog-invalid, or unpersistable local course state must not be sent
      // and must not prevent non-course backup fields from remaining durable.
      return null;
    }
  }

  static String? _portableStructuredJson(
    String source, {
    required bool stripBookshelfThumbnail,
  }) {
    if (source.trim().isEmpty) {
      return source;
    }
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map) {
        return null;
      }
      return jsonEncode(
        _stripLocalMedia(
          decoded,
          stripBookshelfThumbnail: stripBookshelfThumbnail,
        ),
      );
    } on FormatException {
      return null;
    }
  }

  static String? _portableRestoreJson(
    Object? value, {
    required bool stripBookshelfThumbnail,
  }) {
    final source = _nonEmptyString(value);
    if (source == null) {
      return null;
    }
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map) {
        return null;
      }
      return jsonEncode(
        _stripLocalMedia(
          decoded,
          stripBookshelfThumbnail: stripBookshelfThumbnail,
        ),
      );
    } on FormatException {
      return null;
    }
  }

  static Map<String, dynamic> _stripLocalMedia(
    Map<dynamic, dynamic> source, {
    required bool stripBookshelfThumbnail,
  }) {
    final result = <String, dynamic>{};
    for (final entry in source.entries) {
      if (entry.key is! String || entry.value is! Map) {
        throw const FormatException('Malformed portable collection.');
      }
      final owner = <String, dynamic>{};
      for (final field in (entry.value as Map).entries) {
        if (field.key is! String) {
          throw const FormatException('Malformed portable entry.');
        }
        final key = field.key as String;
        if (stripBookshelfThumbnail && key == 'localThumbnailPath') {
          continue;
        }
        if (key == 'words') {
          if (field.value is! List) {
            throw const FormatException('Malformed portable words.');
          }
          owner[key] = (field.value as List).map((word) {
            if (word is! Map) {
              throw const FormatException('Malformed portable word.');
            }
            final portableWord = <String, dynamic>{};
            for (final wordField in word.entries) {
              if (wordField.key is! String) {
                throw const FormatException('Malformed portable word field.');
              }
              if (wordField.key != 'imagePath') {
                portableWord[wordField.key as String] = wordField.value;
              }
            }
            return portableWord;
          }).toList();
        } else {
          owner[key] = field.value;
        }
      }
      result[entry.key as String] = owner;
    }
    return result;
  }

  static Iterable<String> _stringValues(Object? value) sync* {
    if (value is! List) {
      return;
    }
    for (final item in value) {
      if (item is String && item.isNotEmpty) {
        yield item;
      }
    }
  }

  static Future<void> _maxMergeInt(
    Object? cloudValue,
    int localValue,
    Future<void> Function(int) write, {
    void Function()? beforeWrite,
  }) async {
    final cloudInt = _nonNegativeInt(cloudValue);
    if (cloudInt != null && cloudInt > localValue) {
      beforeWrite?.call();
      await write(cloudInt);
    }
  }

  static Future<void> _guardedWrite(
    void Function()? beforeWrite,
    Future<void> Function() write,
  ) async {
    beforeWrite?.call();
    await write();
  }

  static _IsoDate? _validIsoDate(Object? value) {
    if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
      return null;
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null ||
        '${parsed.year.toString().padLeft(4, '0')}-'
                '${parsed.month.toString().padLeft(2, '0')}-'
                '${parsed.day.toString().padLeft(2, '0')}' !=
            value) {
      return null;
    }
    return _IsoDate(source: value, date: parsed);
  }

  /// Firestore → lokale Werte (additiv).
  /// Kept for existing callers that only need a success boolean. New UI code
  /// must use [restoreWithResult] so an empty backup is never confused with a
  /// blocked or stale admission.
  static Future<bool> restore() async =>
      (await restoreWithResult()) == CloudRestoreResult.completed;

  static Future<CloudRestoreResult> restoreWithResult({
    LocalDataLifetimeLease? localDataLifetime,
  }) async {
    // Capture before the account-admission lane can wait. A reset during that
    // wait must not let the admitted restore join the new empty lifetime.
    final lifetime = localDataLifetime ?? LocalDataLifetime.capture();
    try {
      return await AuthService.runCloudBackupDeletionAdmission(
        onAdmitted: () => _restoreWithResultAfterCloudBackupAdmission(
          localDataLifetime: lifetime,
        ),
        onBlocked: () async => lifetime.isCurrent
            ? CloudRestoreResult.blocked
            : CloudRestoreResult.stale,
      );
    } catch (_) {
      return lifetime.isCurrent
          ? CloudRestoreResult.blocked
          : CloudRestoreResult.stale;
    }
  }

  static Future<CloudRestoreResult>
  _restoreWithResultAfterCloudBackupAdmission({
    required LocalDataLifetimeLease localDataLifetime,
  }) async {
    if (!localDataLifetime.isCurrent) {
      return CloudRestoreResult.stale;
    }
    final typedOverride = _restoreWithResultForTesting;
    if (typedOverride != null) {
      final result = await typedOverride();
      return localDataLifetime.isCurrent ? result : CloudRestoreResult.stale;
    }
    final legacyOverride = _restoreForTesting;
    if (legacyOverride != null) {
      // Compatibility for old boolean test callers: `false` historically
      // represented a non-restored backup, which maps to the old no-data UI.
      final result = (await legacyOverride())
          ? CloudRestoreResult.completed
          : CloudRestoreResult.empty;
      return localDataLifetime.isCurrent ? result : CloudRestoreResult.stale;
    }
    final uid = AuthService.cloudBackupUid;
    if (uid == null) return CloudRestoreResult.blocked;
    return restoreWithSessionResult(
      sessions: cloudWriteSessionController,
      uid: uid,
      readAccount: () => CloudSyncService.readAccountDocument(uid: uid),
      applyAccount: (data, beforeWrite) {
        final accountData = Map<String, dynamic>.from(data)
          ..remove('bookshelf_json');
        return applyRestorePayload(
          accountData,
          beforeWrite: () {
            localDataLifetime.assertCurrent();
            beforeWrite();
            localDataLifetime.assertCurrent();
          },
        );
      },
      restoreBookshelf: (expectedSession) {
        return BookshelfService.restoreRemoteForSessionWithResult(
          uid: uid,
          expectedSession: expectedSession,
          sessions: cloudWriteSessionController,
          localDataLifetime: localDataLifetime,
        );
      },
      restorePacks: (expectedSession) {
        return PackProgressService.pullTypedFromCloudWithSessionResult(
          sessions: cloudWriteSessionController,
          uid: uid,
          expectedSession: expectedSession,
          localDataLifetime: localDataLifetime,
          loadRemote: () => FirestoreProgressService.loadAllTyped(uid: uid),
          loadLocal: PackProgressService.getAll,
          persistLocal: (progress) async {
            localDataLifetime.assertCurrent();
            await Storage.setManyPackProgressJson(progress);
            localDataLifetime.assertCurrent();
            await StampEntitlementReconciler.reconcile(
              progress: PackProgressService.getAll(),
              beforeWrite: localDataLifetime.assertCurrent,
            );
            localDataLifetime.assertCurrent();
          },
        );
      },
      localDataLifetime: localDataLifetime,
    );
  }

  @visibleForTesting
  static void overrideOperationsForTesting({
    Future<CloudWriteResult> Function()? backupWithResult,
    Future<CloudRestoreResult> Function()? restoreWithResult,
    Future<bool> Function()? restore,
  }) {
    _backupWithResultForTesting = backupWithResult;
    _restoreWithResultForTesting = restoreWithResult;
    _restoreForTesting = restore;
  }

  @visibleForTesting
  static void resetOperationsForTesting() {
    _backupWithResultForTesting = null;
    _restoreWithResultForTesting = null;
    _restoreForTesting = null;
  }

  static Future<CloudWriteResult> restoreWithSession({
    required CloudWriteSessionController sessions,
    required String uid,
    required Future<CloudReadResult<Map<String, dynamic>>> Function()
    readAccount,
    required Future<void> Function(
      Map<String, dynamic> data,
      void Function() beforeWrite,
    )
    applyAccount,
    required Future<CloudWriteResult> Function(
      CloudWriteSession expectedSession,
    )
    restoreBookshelf,
  }) async {
    final result = await restoreWithSessionResult(
      sessions: sessions,
      uid: uid,
      readAccount: readAccount,
      applyAccount: applyAccount,
      restoreBookshelf: (expectedSession) async {
        final status = await restoreBookshelf(expectedSession);
        return CloudRestoreComponentResult(
          status: status,
          hasRemoteData: false,
        );
      },
      restorePacks: (_) async => const CloudRestoreComponentResult(
        status: CloudWriteResult.completed,
        hasRemoteData: false,
      ),
    );
    return switch (result) {
      CloudRestoreResult.completed => CloudWriteResult.completed,
      CloudRestoreResult.stale => CloudWriteResult.stale,
      CloudRestoreResult.empty ||
      CloudRestoreResult.blocked => CloudWriteResult.blocked,
    };
  }

  static Future<CloudRestoreResult> restoreWithSessionResult({
    required CloudWriteSessionController sessions,
    required String uid,
    required Future<CloudReadResult<Map<String, dynamic>>> Function()
    readAccount,
    required Future<void> Function(
      Map<String, dynamic> data,
      void Function() beforeWrite,
    )
    applyAccount,
    required Future<CloudRestoreComponentResult> Function(
      CloudWriteSession expectedSession,
    )
    restoreBookshelf,
    required Future<CloudRestoreComponentResult> Function(
      CloudWriteSession expectedSession,
    )
    restorePacks,
    LocalDataLifetimeLease? localDataLifetime,
  }) async {
    final localLifetime = localDataLifetime ?? LocalDataLifetime.capture();
    final fence = CloudWriteFence(sessions);
    final expectedSession = fence.readySnapshot(uid);
    if (expectedSession == null) return CloudRestoreResult.blocked;
    CloudWriteResult verifyCurrent() {
      final sessionResult = fence.verify(expectedSession, uid: uid);
      if (sessionResult != CloudWriteResult.completed) {
        return sessionResult;
      }
      return localLifetime.isCurrent
          ? CloudWriteResult.completed
          : CloudWriteResult.stale;
    }

    try {
      final initial = verifyCurrent();
      if (initial != CloudWriteResult.completed) {
        return _restoreResultForWrite(initial);
      }
      final remote = await readAccount();
      final afterRead = verifyCurrent();
      if (afterRead != CloudWriteResult.completed) {
        return _restoreResultForWrite(afterRead);
      }
      var hasRootBackup = false;
      if (remote.state == CloudReadState.present && remote.value != null) {
        await applyAccount(remote.value!, () {
          localLifetime.assertCurrent();
          sessions.assertCurrent(expectedSession);
          localLifetime.assertCurrent();
        });
        final afterAccount = verifyCurrent();
        if (afterAccount != CloudWriteResult.completed) {
          return _restoreResultForWrite(afterAccount);
        }
        hasRootBackup = remote.value!.keys.any(
          _restorableAccountFields.contains,
        );
      } else if (remote.state != CloudReadState.absent) {
        return CloudRestoreResult.blocked;
      }
      final beforeBookshelf = verifyCurrent();
      if (beforeBookshelf != CloudWriteResult.completed) {
        return _restoreResultForWrite(beforeBookshelf);
      }
      final bookshelf = await restoreBookshelf(expectedSession);
      if (bookshelf.status != CloudWriteResult.completed) {
        return _restoreResultForWrite(bookshelf.status);
      }
      final beforePacks = verifyCurrent();
      if (beforePacks != CloudWriteResult.completed) {
        return _restoreResultForWrite(beforePacks);
      }
      final packs = await restorePacks(expectedSession);
      if (packs.status != CloudWriteResult.completed) {
        return _restoreResultForWrite(packs.status);
      }
      final afterComponents = verifyCurrent();
      if (afterComponents != CloudWriteResult.completed) {
        return _restoreResultForWrite(afterComponents);
      }
      return hasRootBackup || bookshelf.hasRemoteData || packs.hasRemoteData
          ? CloudRestoreResult.completed
          : CloudRestoreResult.empty;
    } catch (_) {
      final current = verifyCurrent();
      return _restoreResultForWrite(
        current == CloudWriteResult.completed
            ? CloudWriteResult.blocked
            : current,
      );
    }
  }

  static CloudRestoreResult _restoreResultForWrite(CloudWriteResult result) {
    return switch (result) {
      CloudWriteResult.completed => CloudRestoreResult.completed,
      CloudWriteResult.blocked => CloudRestoreResult.blocked,
      CloudWriteResult.stale => CloudRestoreResult.stale,
    };
  }

  /// Zeitstempel des letzten Cloud-Backups (zur Anzeige in Settings).
  static Future<DateTime?> lastBackupAt() async {
    final ref = _doc;
    if (ref == null) return null;
    try {
      final snap = await withNetTimeout(
        ref.get(),
        scope: 'cloud_sync.last_backup_at',
      );
      final ts = snap.data()?['updated_at'] as Timestamp?;
      return ts?.toDate();
    } catch (_) {
      return null;
    }
  }
}

class _IsoDate {
  const _IsoDate({required this.source, required this.date});

  final String source;
  final DateTime date;
}
