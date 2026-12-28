import '../data/vocab_headword_aliases.dart';
import '../data/pack_progress_aliases.dart';
import '../models/learner_level.dart';
import '../models/pack_progress.dart';
import '../models/vocab_pack.dart';
import 'account/cloud_read_result.dart';
import 'account/cloud_restore_result.dart';
import 'account/cloud_write_session.dart';
import 'auth_service.dart';
import 'firestore_progress_service.dart';
import 'local_data_lifetime.dart';
import 'pack_sync_queue.dart';
import 'storage_service.dart';
import 'stamp_entitlement_reconciler.dart';
import 'vocab_pack_service.dart';

class PackCatalogEntry {
  const PackCatalogEntry({
    required this.packId,
    required this.level,
    required this.wordsTotal,
  });

  final String packId;
  final String level;
  final int wordsTotal;
}

class PackProgressMergeResult {
  const PackProgressMergeResult._({required this.invalidPackIds, this.merged});

  const PackProgressMergeResult.valid(Map<String, PackProgress> merged)
    : this._(invalidPackIds: const [], merged: merged);

  const PackProgressMergeResult.invalid(List<String> invalidPackIds)
    : this._(invalidPackIds: invalidPackIds);

  final List<String> invalidPackIds;
  final Map<String, PackProgress>? merged;

  bool get isValid => invalidPackIds.isEmpty && merged != null;
}

/// Orchestrator für Pack-Fortschritt — lokal als SoT, Firestore als Backup.
///
/// **Design**:
///  - Lese-Pfad: lokal (`Storage.packProgressJson`) → fast, offline-fähig.
///  - Schreib-Pfad: lokal sofort → Firestore best-effort (fire-and-forget).
///  - Migration: `pullFromCloud()` lädt Firestore-Snapshot ins lokale
///    Storage (initial bei Login / nach App-Reinstall).
///
/// **Access and progress**:
///  - Every vocabulary pack is directly available.
///  - Stored legacy `locked` values are normalized at the read boundary.
///  - Boss accuracy ≥ 0.70 records `cleared`; it does not gate another pack.
class PackProgressService {
  /// Boss-Genauigkeit ab der ein Pack als geklärt gilt.
  static const double bossClearThreshold = 0.70;

  /// Performs a commutative, idempotent monotonic merge after validating each
  /// record against the immutable catalog.
  ///
  /// Attempt counts use max rather than sum because the legacy record has no
  /// stable attempt IDs with which independent attempts could be deduplicated.
  static PackProgressMergeResult mergeForReconciliation({
    required Map<String, PackProgress> local,
    required Map<String, PackProgress> remote,
    required Map<String, PackCatalogEntry> catalog,
  }) {
    // Normalize both sides first (plan §4.4): either side may still hold an
    // old (pre-relevel) id, which the catalog no longer recognizes. Rewrite
    // those to the id that owns them now — same rules as [getAll] — before
    // validating, so a remote snapshot containing an old id can still be
    // judged against (and merged with) today's catalog.
    final normalizedLocal = _withVerifiedHistoricalTotals(
      _withAliasesResolved(local),
      catalog,
    );
    final normalizedRemote = _withVerifiedHistoricalTotals(
      _withAliasesResolved(remote),
      catalog,
    );

    final invalid = <String>{};
    for (final entry in [
      ...normalizedLocal.entries,
      ...normalizedRemote.entries,
    ]) {
      final catalogEntry = catalog[entry.key];
      if (catalogEntry == null ||
          !_validForCatalog(entry.value, catalogEntry)) {
        invalid.add(entry.key);
      }
    }
    if (invalid.isNotEmpty) {
      final sorted = invalid.toList()..sort();
      return PackProgressMergeResult.invalid(sorted);
    }

    final ids = {...normalizedLocal.keys, ...normalizedRemote.keys}.toList()
      ..sort();
    final merged = <String, PackProgress>{};
    for (final id in ids) {
      final left = normalizedLocal[id];
      final right = normalizedRemote[id];
      if (left == null) {
        merged[id] = right!;
        continue;
      }
      if (right == null) {
        merged[id] = left;
        continue;
      }
      merged[id] = PackProgress(
        packId: id,
        level: left.level,
        status: left.status.index >= right.status.index
            ? left.status
            : right.status,
        wordsLearned: left.wordsLearned >= right.wordsLearned
            ? left.wordsLearned
            : right.wordsLearned,
        wordsTotal: left.wordsTotal,
        bossAccuracy: left.bossAccuracy >= right.bossAccuracy
            ? left.bossAccuracy
            : right.bossAccuracy,
        attempts: left.attempts >= right.attempts
            ? left.attempts
            : right.attempts,
        clearedAtIso: _earliestClearedAt(left.clearedAtIso, right.clearedAtIso),
      );
    }
    return PackProgressMergeResult.valid(merged);
  }

  static Map<String, PackProgress> _withVerifiedHistoricalTotals(
    Map<String, PackProgress> source,
    Map<String, PackCatalogEntry> catalog,
  ) => source.map((id, progress) {
    final current = catalog[id];
    // This same A2 pack shipped with 8 words (55f5ef1f2), then 9
    // (55c1a29ee), then 12 (61f5c819d), retaining all earlier words. Match
    // recordWordLearned's cached-total update without inventing new learning,
    // attempts or a clear. Unverified catalog changes still fail validation.
    if (id != 'a2_daily_1' ||
        current == null ||
        current.level != 'A2' ||
        current.wordsTotal != 12 ||
        (progress.wordsTotal != 8 && progress.wordsTotal != 9) ||
        !_validForCatalog(
          progress,
          PackCatalogEntry(
            packId: current.packId,
            level: current.level,
            wordsTotal: progress.wordsTotal,
          ),
        )) {
      return MapEntry(id, progress);
    }
    return MapEntry(id, progress.copyWith(wordsTotal: 12));
  });

  static bool _validForCatalog(
    PackProgress progress,
    PackCatalogEntry catalog,
  ) {
    if (progress.packId != catalog.packId ||
        progress.level != catalog.level ||
        progress.wordsTotal != catalog.wordsTotal ||
        progress.wordsTotal < 0 ||
        progress.wordsLearned < 0 ||
        progress.wordsLearned > progress.wordsTotal ||
        progress.attempts < 0 ||
        !progress.bossAccuracy.isFinite ||
        progress.bossAccuracy < 0 ||
        progress.bossAccuracy > 1) {
      return false;
    }
    switch (progress.status) {
      case PackStatus.locked:
      case PackStatus.available:
        return progress.wordsLearned == 0 &&
            progress.attempts == 0 &&
            progress.bossAccuracy == 0 &&
            progress.clearedAtIso == null;
      case PackStatus.inProgress:
        return (progress.wordsLearned > 0 || progress.attempts > 0) &&
            progress.bossAccuracy < bossClearThreshold &&
            (progress.attempts > 0 || progress.bossAccuracy == 0) &&
            progress.clearedAtIso == null;
      case PackStatus.cleared:
        final clearedAt = progress.clearedAtIso == null
            ? null
            : DateTime.tryParse(progress.clearedAtIso!);
        return progress.attempts > 0 &&
            progress.bossAccuracy >= bossClearThreshold &&
            clearedAt != null &&
            clearedAt.isUtc;
    }
  }

  static String? _earliestClearedAt(String? left, String? right) {
    if (left == null) return right;
    if (right == null) return left;
    final leftTime = DateTime.parse(left);
    final rightTime = DateTime.parse(right);
    return leftTime.isBefore(rightTime) ? left : right;
  }

  // ── Alias migration (plan §4.4 / T2.6) ────────────────────────────────
  //
  // A relevel renames a vocab pack's id; `kPackProgressAliases` (new → old)
  // records that. Progress stored under the old id must still surface
  // under the new one, both for direct reads and for cloud reconciliation.
  // The alias file is auto-appended and may contain chains (an old id that
  // is itself some other pack's new id), so resolution below always walks
  // the chain rather than assuming a single hop, with a cycle guard.

  /// Reverse of [kPackProgressAliases]: old id → the id that superseded it.
  /// Built once — [kPackProgressAliases] is a fixed `const` at runtime.
  static final Map<String, String> _packProgressAliasSupersededBy = {
    for (final entry in kPackProgressAliases.entries) entry.value: entry.key,
  };

  /// Walks [id] forward through [edges], collecting every id reached, in
  /// order (nearest first). Stops before revisiting an id, so a cycle in
  /// [edges] cannot loop forever — the real [kPackProgressAliases] should
  /// never contain one, but this keeps that a guarantee rather than an
  /// assumption.
  ///
  /// Pass [kPackProgressAliases] itself (the default) to walk from a new id
  /// down to its ancestors ([get]'s direction); pass its reverse to walk a
  /// stored id up to whichever id currently owns its progress ([getAll] /
  /// [mergeForReconciliation]'s direction). Public so chain resolution is
  /// unit-testable against a synthetic table — [kPackProgressAliases]
  /// itself has no multi-hop chain today.
  static List<String> resolveAliasChain(
    String id, {
    Map<String, String> edges = kPackProgressAliases,
  }) {
    final chain = <String>[];
    final seen = <String>{id};
    var current = id;
    while (true) {
      final next = edges[current];
      if (next == null || !seen.add(next)) return chain;
      chain.add(next);
      current = next;
    }
  }

  /// The id that currently owns whatever progress was stored under
  /// [storedId] — itself, unless it has been superseded (possibly through a
  /// chain of relevels).
  static String _currentPackId(String storedId) {
    final chain = resolveAliasChain(
      storedId,
      edges: _packProgressAliasSupersededBy,
    );
    return chain.isEmpty ? storedId : chain.last;
  }

  /// Copies [old] under [newPackId], updating only the id and level; every
  /// other field (status, counts, boss accuracy, clearedAt) carries over
  /// unchanged, per plan §4.4.
  static PackProgress _migratedTo(PackProgress old, String newPackId) {
    return PackProgress(
      packId: newPackId,
      level: _levelForPackId(newPackId) ?? old.level,
      status: old.status,
      wordsLearned: old.wordsLearned,
      wordsTotal: old.wordsTotal,
      bossAccuracy: old.bossAccuracy,
      attempts: old.attempts,
      clearedAtIso: old.clearedAtIso,
    );
  }

  /// `a1_neighbors_hall_1` → `'A1'`, via the same CEFR parser the rest of
  /// the app uses ([LearnerLevel.fromCode]). Null if the id has no
  /// recognizable level prefix — shouldn't happen for a real pack id;
  /// callers fall back to the pre-migration level rather than guess.
  static String? _levelForPackId(String packId) {
    final prefix = packId.split('_').first;
    return LearnerLevel.fromCode(prefix)?.display;
  }

  /// Rewrites superseded ids to whichever id currently owns their progress.
  /// A directly-stored current id always wins over a stale alias; an old id
  /// with no current counterpart yet is migrated; an id that is neither a
  /// known old nor new alias id passes through untouched. An old id is
  /// never present in the result.
  static Map<String, PackProgress> _withAliasesResolved(
    Map<String, PackProgress> source,
  ) {
    final result = <String, PackProgress>{};
    source.forEach((id, progress) {
      if (!_packProgressAliasSupersededBy.containsKey(id)) {
        result[id] = progress;
      }
    });
    source.forEach((id, progress) {
      if (!_packProgressAliasSupersededBy.containsKey(id)) return;
      final currentId = _currentPackId(id);
      result.putIfAbsent(currentId, () => _migratedTo(progress, currentId));
    });
    return result;
  }

  // ── Reads ──────────────────────────────────────────────────────────

  /// Fortschritt eines Packs. Null = noch nie gespeichert.
  /// Aufrufer sollte ggf. mit `effectiveStatus()` initialisieren.
  ///
  /// Fällt auf einen Alias zurück, wenn der Pack relevelt wurde (plan
  /// §4.4): nichts unter [packId] gespeichert, aber Fortschritt unter einer
  /// älteren id in dessen Alias-Kette → migrierte Kopie (id + level
  /// aktualisiert, Rest unverändert) wird einmalig unter [packId]
  /// persistiert (write-through) und zurückgegeben. Der alte Datensatz
  /// bleibt unangetastet liegen; sobald der neue Key existiert, wird er
  /// nicht mehr gelesen (idempotent).
  static PackProgress? get(String packId) {
    final json = Storage.packProgressJson(packId);
    if (json != null) return PackProgress.fromJson(packId, json);
    for (final ancestorId in resolveAliasChain(packId)) {
      final ancestorJson = Storage.packProgressJson(ancestorId);
      if (ancestorJson == null) continue;
      final migrated = _migratedTo(
        PackProgress.fromJson(ancestorId, ancestorJson),
        packId,
      );
      // Write-through so future reads skip alias resolution entirely.
      // Fire-and-forget like the rest of this file's local writes: Storage
      // updates its in-memory cache synchronously, so this is visible to
      // the very next call even though the disk write itself is async.
      // ignore: discarded_futures, unawaited_futures
      if (!PackCompletionStorage.admissionClosed) {
        Storage.setPackProgressJson(migrated.packId, migrated.toJson());
      }
      return migrated;
    }
    return null;
  }

  /// Alle gespeicherten Pack-Fortschritte. Schlüssel = packId.
  /// Alte (relevelte) Keys werden auf ihre aktuelle id abgebildet — oder
  /// verworfen, falls die aktuelle id bereits einen eigenen Eintrag hat.
  /// Ein alter Key wird nie zurückgegeben.
  static Map<String, PackProgress> getAll() {
    final raw = Storage.allPackProgressJson();
    final decoded = raw.map((k, v) => MapEntry(k, PackProgress.fromJson(k, v)));
    return _withAliasesResolved(decoded);
  }

  /// Effektiver Status für die UI. Alle Packs sind direkt verfügbar; ein
  /// gespeicherter Legacy-Status `locked` wird beim Lesen auf `available`
  /// normalisiert, ohne den übrigen Lernfortschritt zu verlieren.
  static PackProgress effectiveStatus(
    VocabPack pack,
    List<VocabPack> allPacksInLevel,
    Map<String, PackProgress> existing,
  ) {
    final stored = existing[pack.id];
    if (stored != null) {
      return stored.status == PackStatus.locked
          ? stored.copyWith(status: PackStatus.available)
          : stored;
    }
    return PackProgress.fresh(
      packId: pack.id,
      level: pack.level,
      wordsTotal: pack.total,
      status: PackStatus.available,
    );
  }

  /// Berechnet `wordsLearned` für einen Pack aus `Storage.vokSeenIds`.
  /// Verzichtet auf eigenen Counter — leitet von vorhandener Quelle ab.
  static int wordsLearnedIn(VocabPack pack) {
    final seen = Storage.vokSeenIds.toSet();
    return pack.words
        .where((w) => seen.contains(VocabHeadwordAliases.storageKey(w.korean)))
        .length;
  }

  // ── Direct-access compatibility ────────────────────────────────────

  /// Public unlock helper — wenn `existing` bereits geladen ist.
  static bool isUnlocked(
    String packId,
    List<VocabPack> allPacksInLevel,
    Map<String, PackProgress> existing,
  ) {
    return allPacksInLevel.any((pack) => pack.id == packId);
  }

  /// Nächster Pack im Level (UI: "Weiter mit nächstem Pack").
  /// Null wenn letzter Pack.
  static VocabPack? nextPackInLevel(
    String packId,
    List<VocabPack> allPacksInLevel,
  ) {
    final idx = allPacksInLevel.indexWhere((p) => p.id == packId);
    if (idx < 0 || idx >= allPacksInLevel.length - 1) return null;
    return allPacksInLevel[idx + 1];
  }

  /// Vorheriger Pack im Level (navigation/order helper).
  static VocabPack? previousPackInLevel(
    String packId,
    List<VocabPack> allPacksInLevel,
  ) {
    final idx = allPacksInLevel.indexWhere((p) => p.id == packId);
    if (idx <= 0) return null;
    return allPacksInLevel[idx - 1];
  }

  // ── Writes ─────────────────────────────────────────────────────────

  /// `wordsLearned` aktualisieren (z.B. nach jeder Stage-1-Karte).
  ///
  /// Setzt Status auf `inProgress` wenn bisher `available`. Lockt nicht.
  static Future<void> recordWordLearned(
    VocabPack pack, {
    int? overrideCount,
  }) async {
    final current =
        get(pack.id) ??
        PackProgress.fresh(
          packId: pack.id,
          level: pack.level,
          wordsTotal: pack.total,
          status: PackStatus.available,
        );

    final newCount = overrideCount ?? wordsLearnedIn(pack);

    final updated = current.copyWith(
      status: current.status == PackStatus.cleared
          ? PackStatus.cleared
          : (newCount > 0 ? PackStatus.inProgress : current.status),
      wordsLearned: newCount,
      wordsTotal: pack.total,
    );
    await _persist(updated);
  }

  /// Boss-Versuch eintragen — entscheidet Cleared / inProgress.
  ///
  /// [bossAccuracy] 0.0..1.0
  /// [bossCorrect], [bossTotal] — werden NICHT separat gespeichert,
  ///   nur Accuracy + Attempt-Count.
  ///
  /// Returns: aktualisierter Pack + ob Cleared-Übergang erfolgte
  /// (für UI-Zelebration).
  static Future<
    ({PackProgress progress, bool justCleared, VocabPack? nextUnlocked})
  >
  recordBossAttempt(
    VocabPack pack,
    List<VocabPack> allPacksInLevel, {
    required double bossAccuracy,
  }) async {
    final plan = prepareBossAttempt(
      pack,
      allPacksInLevel,
      bossAccuracy: bossAccuracy,
      existing: getAll(),
      earnedAt: DateTime.now(),
    );
    await _persist(plan.progress);
    if (plan.nextProgress case final next?) {
      await _persist(next);
    }
    return (
      progress: plan.progress,
      justCleared: plan.justCleared,
      nextUnlocked: plan.nextUnlocked,
    );
  }

  /// Shared terminal policy; preparation never persists or starts cloud work.
  static ({
    PackProgress progress,
    PackProgress? nextProgress,
    bool justCleared,
    VocabPack? nextUnlocked,
  })
  prepareBossAttempt(
    VocabPack pack,
    List<VocabPack> allPacksInLevel, {
    required double bossAccuracy,
    required Map<String, PackProgress> existing,
    required DateTime earnedAt,
  }) {
    existing = _withAliasesResolved(existing);
    final current =
        existing[pack.id] ??
        PackProgress.fresh(
          packId: pack.id,
          level: pack.level,
          wordsTotal: pack.total,
          status: PackStatus.available,
        );

    final wasCleared = current.status == PackStatus.cleared;
    final nowCleared = bossAccuracy >= bossClearThreshold;
    final attempts = current.attempts + 1;
    // Best-attempt: speichere höchste Genauigkeit, nicht letzte.
    final bestAccuracy = bossAccuracy > current.bossAccuracy
        ? bossAccuracy
        : current.bossAccuracy;

    // **Status-Regel** (Plan §4.2 + handover spec):
    //   - Einmal cleared → immer cleared (auch wenn spätere Versuche
    //     unter 70 % liegen). Plays-store-vibes: ein verdientes 도장 wird
    //     nie aberkannt.
    //   - Sonst: nowCleared ? cleared : inProgress.
    final nextStatus = wasCleared || nowCleared
        ? PackStatus.cleared
        : PackStatus.inProgress;

    final updated = current.copyWith(
      status: nextStatus,
      attempts: attempts,
      bossAccuracy: bestAccuracy,
      clearedAtIso: wasCleared
          ? current.clearedAtIso
          : (nowCleared ? earnedAt.toUtc().toIso8601String() : null),
    );

    VocabPack? unlockedNext;
    PackProgress? nextProgress;
    if (!wasCleared && nowCleared) {
      // Keep the existing next-pack CTA and normalize any legacy stored lock.
      final next = nextPackInLevel(pack.id, allPacksInLevel);
      if (next != null) {
        final nextExisting = existing[next.id];
        if (nextExisting == null || nextExisting.status == PackStatus.locked) {
          nextProgress = PackProgress.fresh(
            packId: next.id,
            level: next.level,
            wordsTotal: next.total,
            status: PackStatus.available,
          );
          unlockedNext = next;
        }
      }
    }

    return (
      progress: updated,
      nextProgress: nextProgress,
      justCleared: !wasCleared && nowCleared,
      nextUnlocked: unlockedNext,
    );
  }

  static Future<void> _persist(PackProgress p) async {
    // §S3 (R2/R4 durability fix): captured *before* the write below so it's
    // the true pre-write status — PackSyncQueue.enqueue uses it to detect a
    // status transition even on the very first call of a fresh process
    // (Storage.packProgressJson(p.packId) would otherwise already reflect
    // `p` itself by the time the queue could read it).
    final previousStatus = _readPersistedStatus(p.packId);
    await Storage.setPackProgressJson(p.packId, p.toJson());
    if (PackCompletionStorage.admissionClosed) {
      return;
    }
    // Local write above is immediate/synchronous (progress-loss-0); the
    // Firestore backup mirror is debounced through PackSyncQueue instead of
    // a fire-and-forget savePack on every call (was ~90k ops/day @ 1k DAU).
    // See lib/services/pack_sync_queue.dart.
    PackSyncQueue.instance.enqueue(p, previousStatus: previousStatus);
  }

  static PackStatus? _readPersistedStatus(String packId) {
    final json = Storage.packProgressJson(packId);
    if (json == null) {
      return null;
    }
    return PackProgress.fromJson(packId, json).status;
  }

  // ── Cloud-Sync (Backup / Restore) ──────────────────────────────────

  /// Firestore → lokal. Aufrufen bei Login / nach Reinstall.
  /// Behält lokale Werte, wenn Firestore-Eintrag fehlt.
  static Future<void> pullFromCloud() async {
    await pullFromCloudWithResult();
  }

  static Future<CloudWriteResult> pullFromCloudWithResult() async {
    final uid = AuthService.cloudBackupUid;
    if (uid == null) {
      return CloudWriteResult.blocked;
    }
    final localLifetime = LocalDataLifetime.capture();
    final result = await pullTypedFromCloudWithSession(
      sessions: cloudWriteSessionController,
      uid: uid,
      localDataLifetime: localLifetime,
      loadRemote: () => FirestoreProgressService.loadAllTyped(uid: uid),
      loadLocal: getAll,
      persistLocal: Storage.setManyPackProgressJson,
    );
    if (result == CloudWriteResult.completed) {
      if (!localLifetime.isCurrent) {
        return CloudWriteResult.stale;
      }
      try {
        await StampEntitlementReconciler.reconcile(
          progress: getAll(),
          beforeWrite: localLifetime.assertCurrent,
        );
      } on StaleLocalDataLifetimeException {
        return CloudWriteResult.stale;
      }
    }
    return result;
  }

  static Future<CloudWriteResult> pullTypedFromCloudWithSession({
    required CloudWriteSessionController sessions,
    required String uid,
    required Future<CloudReadResult<FirestorePackSnapshot>> Function()
    loadRemote,
    required Map<String, PackProgress> Function() loadLocal,
    required Future<void> Function(Map<String, Map<String, dynamic>> progress)
    persistLocal,
    LocalDataLifetimeLease? localDataLifetime,
  }) async {
    final fence = CloudWriteFence(sessions);
    final expectedSession = fence.readySnapshot(uid);
    if (expectedSession == null) {
      return CloudWriteResult.blocked;
    }
    return (await pullTypedFromCloudWithSessionResult(
      sessions: sessions,
      uid: uid,
      expectedSession: expectedSession,
      localDataLifetime: localDataLifetime,
      loadRemote: loadRemote,
      loadLocal: loadLocal,
      persistLocal: persistLocal,
    )).status;
  }

  /// Restores pack progress with an exact session and reports whether Firestore
  /// contained remote progress rather than only an authoritative absence.
  static Future<CloudRestoreComponentResult>
  pullTypedFromCloudWithSessionResult({
    required CloudWriteSessionController sessions,
    required String uid,
    required CloudWriteSession expectedSession,
    required Future<CloudReadResult<FirestorePackSnapshot>> Function()
    loadRemote,
    required Map<String, PackProgress> Function() loadLocal,
    required Future<void> Function(Map<String, Map<String, dynamic>> progress)
    persistLocal,
    LocalDataLifetimeLease? localDataLifetime,
  }) async {
    final lifetime = localDataLifetime ?? LocalDataLifetime.capture();
    final fence = CloudWriteFence(sessions);
    CloudWriteResult verifyCurrent() {
      final sessionResult = fence.verify(expectedSession, uid: uid);
      if (sessionResult != CloudWriteResult.completed) {
        return sessionResult;
      }
      return lifetime.isCurrent
          ? CloudWriteResult.completed
          : CloudWriteResult.stale;
    }

    final initial = verifyCurrent();
    if (initial != CloudWriteResult.completed) {
      return CloudRestoreComponentResult(status: initial, hasRemoteData: false);
    }
    try {
      final result = await loadRemote();
      final afterRead = verifyCurrent();
      if (afterRead != CloudWriteResult.completed) {
        return CloudRestoreComponentResult(
          status: afterRead,
          hasRemoteData: false,
        );
      }
      if (result.state == CloudReadState.absent) {
        return const CloudRestoreComponentResult(
          status: CloudWriteResult.completed,
          hasRemoteData: false,
        );
      }
      if (!result.isPresent || result.value == null) {
        return const CloudRestoreComponentResult(
          status: CloudWriteResult.blocked,
          hasRemoteData: false,
        );
      }
      final remote = result.value!.progress;
      final localBefore = loadLocal();
      final merged = <String, Map<String, dynamic>>{
        for (final entry in remote.entries) entry.key: entry.value.toJson(),
        for (final entry in localBefore.entries)
          if (!remote.containsKey(entry.key)) entry.key: entry.value.toJson(),
      };
      final beforeWrite = verifyCurrent();
      if (beforeWrite != CloudWriteResult.completed) {
        return CloudRestoreComponentResult(
          status: beforeWrite,
          hasRemoteData: false,
        );
      }
      await persistLocal(merged);
      final completed = verifyCurrent();
      return CloudRestoreComponentResult(
        status: completed,
        hasRemoteData:
            completed == CloudWriteResult.completed && remote.isNotEmpty,
      );
    } catch (_) {
      final current = verifyCurrent();
      return CloudRestoreComponentResult(
        status: current == CloudWriteResult.completed
            ? CloudWriteResult.blocked
            : current,
        hasRemoteData: false,
      );
    }
  }

  static Future<CloudWriteResult> pullFromCloudWithSession({
    required CloudWriteSessionController sessions,
    required String uid,
    required Future<Map<String, PackProgress>> Function() loadRemote,
    required Map<String, PackProgress> Function() loadLocal,
    required Future<void> Function(Map<String, Map<String, dynamic>> progress)
    persistLocal,
  }) async {
    final localLifetime = LocalDataLifetime.capture();
    final fence = CloudWriteFence(sessions);
    final snapshot = fence.readySnapshot(uid);
    if (snapshot == null) {
      return CloudWriteResult.blocked;
    }
    final remote = await loadRemote();
    if (!localLifetime.isCurrent) {
      return CloudWriteResult.stale;
    }
    if (remote.isEmpty) {
      return fence.verify(snapshot, uid: uid);
    }
    final localBefore = loadLocal();
    final merged = <String, Map<String, dynamic>>{};
    for (final entry in remote.entries) {
      merged[entry.key] = entry.value.toJson();
    }
    // Lokale-only Einträge erhalten:
    for (final entry in localBefore.entries) {
      if (!merged.containsKey(entry.key)) {
        merged[entry.key] = entry.value.toJson();
      }
    }
    final result = fence.verify(snapshot, uid: uid);
    if (result != CloudWriteResult.completed) {
      return result;
    }
    if (!localLifetime.isCurrent) {
      return CloudWriteResult.stale;
    }
    await persistLocal(merged);
    final completed = fence.verify(snapshot, uid: uid);
    if (completed != CloudWriteResult.completed) {
      return completed;
    }
    return localLifetime.isCurrent
        ? CloudWriteResult.completed
        : CloudWriteResult.stale;
  }

  /// Lokal → Firestore (Batch). Idempotent.
  static Future<void> pushToCloud() async {
    await pushToCloudWithResult();
  }

  static Future<CloudWriteResult> pushToCloudWithResult() async {
    final local = getAll();
    if (local.isEmpty) {
      return CloudWriteResult.completed;
    }
    final uid = AuthService.cloudBackupUid;
    if (uid == null) {
      return CloudWriteResult.blocked;
    }
    final sessions = cloudWriteSessionController;
    return pushToCloudWithSession(
      sessions: sessions,
      uid: uid,
      loadLocal: () => local,
      writeRemote: (progresses) async {
        await FirestoreProgressService.saveManyWithSession(
          progresses,
          sessions: sessions,
          uid: uid,
        );
      },
    );
  }

  /// Uploads locally owned pack progress only for the exact session that
  /// completed a first anonymous-to-durable link. The target UID is derived
  /// from [session], so callers cannot redirect this source upload.
  static Future<CloudWriteResult> uploadLocalProgressForFirstDurableLink({
    required CloudWriteSession session,
    required CloudWriteSessionController sessions,
    Future<CloudWriteResult> Function(Iterable<PackProgress> progresses)?
    writeRemote,
  }) async {
    final fence = CloudWriteFence(sessions);
    final initial = fence.verify(session, uid: session.uid);
    if (initial != CloudWriteResult.completed) return initial;
    final local = getAll();
    if (local.isEmpty) return fence.verify(session, uid: session.uid);

    var remoteResult = CloudWriteResult.blocked;
    try {
      final fenced = await fence.runWithSnapshot(
        snapshot: session,
        uid: session.uid,
        action: () async {
          remoteResult =
              await (writeRemote ??
                  (progresses) => FirestoreProgressService.saveManyWithSession(
                    progresses,
                    sessions: sessions,
                    uid: session.uid,
                  ))(local.values);
        },
      );
      return fenced == CloudWriteResult.completed ? remoteResult : fenced;
    } catch (_) {
      final afterFailure = fence.verify(session, uid: session.uid);
      return afterFailure == CloudWriteResult.completed
          ? CloudWriteResult.blocked
          : afterFailure;
    }
  }

  static Future<CloudWriteResult> pushToCloudWithSession({
    required CloudWriteSessionController sessions,
    required String uid,
    required Map<String, PackProgress> Function() loadLocal,
    Future<void> Function()? prepareRemote,
    required Future<void> Function(Iterable<PackProgress> progresses)
    writeRemote,
  }) async {
    final local = loadLocal();
    if (local.isEmpty) {
      return CloudWriteResult.completed;
    }
    return CloudWriteFence(sessions).run(
      uid: uid,
      prepare: prepareRemote,
      action: () => writeRemote(local.values),
    );
  }

  // ── Komfort-Wrapper für VocabPackService-Konsumenten ──────────────

  /// Lädt alle Packs eines Levels + deren Fortschritt-Status.
  /// Liefert eine Liste in Pack-Reihenfolge; Legacy-Locks werden geöffnet.
  static Future<List<({VocabPack pack, PackProgress progress})>> loadLevelView(
    String level,
  ) async {
    final packs = await VocabPackService.packsForLevel(level);
    final existing = getAll();
    return packs
        .map((p) => (pack: p, progress: effectiveStatus(p, packs, existing)))
        .toList();
  }
}

// firstOrNull-Polyfill für ältere Dart-Targets ist nicht nötig:
// dart:core Iterable.firstOrNull existiert seit Dart 3.0.
