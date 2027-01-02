import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../models/course_mastery.dart';
import 'account/account_failure_diagnostics.dart';
import 'account/account_failure_reason.dart';
import 'account/apple_oauth_request.dart';
import 'account/durable_provider_link.dart';
import 'account/account_deletion_status_receipt.dart';
import 'account/account_operation_client.dart';
import 'account/account_reconciliation.dart';
import 'account/account_switch_coordinator.dart';
import 'account/account_switch_resolution.dart';
import 'course_mastery_service.dart';
import 'curriculum_catalog.dart';
import 'vocab_pack_service.dart';
import 'cloud_sync.dart';
import 'local_data_lifetime.dart';
import 'account/account_transition_coordinator.dart';
import 'account/account_transition_journal.dart';
import 'account/cloud_backup_deletion.dart';
import 'account/cloud_write_session.dart';
import 'account/first_link_backfill.dart';
import 'account/first_link_backfill_journal.dart';
import 'account/google_oauth_client.dart';
import 'account/facebook_oauth_client.dart';
import 'app_startup_coordinator.dart';
import 'bookshelf_service.dart';
import 'pack_progress_service.dart';
import 'push_service.dart';
import 'storage_service.dart';

import 'dart:async' show unawaited;

import 'diagnostics_service.dart';

@immutable
class AuthProviderState {
  const AuthProviderState({
    required this.isGoogleLinked,
    required this.isAppleLinked,
    this.isFacebookLinked = false,
  });

  factory AuthProviderState.fromProviderIds(Iterable<String> providerIds) {
    final ids = providerIds.toSet();
    return AuthProviderState(
      isGoogleLinked: ids.contains('google.com'),
      isAppleLinked: ids.contains('apple.com'),
      isFacebookLinked: ids.contains('facebook.com'),
    );
  }

  final bool isGoogleLinked;
  final bool isAppleLinked;
  final bool isFacebookLinked;

  bool get isDurable => isGoogleLinked || isAppleLinked || isFacebookLinked;
}

/// Selects the Firebase UID that may own learning-data cloud backups.
///
/// Anonymous Firebase Auth remains available to optional authenticated
/// features, but it does not by itself authorize progress or bookshelf sync.
@immutable
class CloudBackupAccessPolicy {
  const CloudBackupAccessPolicy._();

  static String? uidFor({
    required String? uid,
    required Iterable<String> providerIds,
  }) {
    final normalizedUid = uid?.trim();
    if (normalizedUid == null || normalizedUid.isEmpty) {
      return null;
    }
    final providers = AuthProviderState.fromProviderIds(providerIds);
    return providers.isDurable ? normalizedUid : null;
  }
}

@immutable
class AuthAccountSnapshot {
  const AuthAccountSnapshot({
    required this.providers,
    this.uid,
    this.isAnonymous = false,
    this.displayName,
    this.photoUrl,
  });

  final AuthProviderState providers;
  final String? uid;
  final bool isAnonymous;
  final String? displayName;
  final String? photoUrl;
}

abstract interface class AccountDeletionOperations {
  String get userId;
  AuthProviderState get providerState;

  Future<void> reauthenticateWithGoogle();
  Future<String?> reauthenticateWithApple();
  Future<void> reauthenticateWithFacebook();
  Future<void> recoverDeletedIdentity();

  /// Deletes the current Firebase Auth user from this device's session.
  ///
  /// Never throws: `user-not-found`, `requires-recent-login`,
  /// `network-request-failed` and any other failure are logged via
  /// `AccountFailureDiagnostics.log('deletion.deleteUser', e)` and
  /// swallowed — the scheduled worker retries Auth removal independently,
  /// so a client-side failure here must never block local completion.
  Future<void> deleteFirebaseUser();
  String createRequestKey();
  Future<AccountDeletionJournal?> readDeletionJournal();
  Future<void> writeDeletionJournal(AccountDeletionJournal journal);

  /// Removes a durable journal that has no `operation` yet (the request
  /// never reached the server). No-op-safe: implementations only remove the
  /// key when the stored journal is still exactly that shape.
  Future<void> clearPendingDeletionJournal();
  Future<AccountDeletionStatusReceipt?> readDeletionStatusReceipt();
  Future<AccountDeletionStatusReceipt> createDeletionStatusReceipt({
    required String sourceUid,
    required String requestKey,
  });
  Future<AccountDeletionStatusReceipt> bindDeletionStatusReceipt({
    required AccountDeletionStatusReceipt expected,
    required String operationId,
  });
  Future<bool> clearDeletionStatusReceipt(
    AccountDeletionStatusReceipt expected,
  );
  Future<AccountOperationResult> requestAccountDeletion(
    AccountDeletionRequest request,
  );
  Future<AccountOperationResult> getAccountOperation(
    AccountOperationStatusRequest request,
  );
  Future<AccountOperationResult> getAccountDeletionStatusByReceipt(
    AccountDeletionStatusByReceiptRequest request,
  );
  Future<void> acknowledgeAccountDeletionStatusReceipt(
    AccountDeletionStatusByReceiptRequest request,
  );
  Future<AccountOperationResult> completeAppleRevocation(
    AppleRevocationCompletionRequest request,
  );
}

abstract interface class AccountDeletionJournalStore {
  Future<AccountDeletionJournal?> read();
  Future<void> write(AccountDeletionJournal journal);
  Future<void> clearCompleted(String operationId);

  /// Removes the durable journal only when it is still stored with no
  /// `operation` (the request never reached the server).
  Future<void> clearPending();
}

@immutable
class AccountDeletionJournal {
  const AccountDeletionJournal({
    required this.version,
    required this.session,
    required this.requestKey,
    this.sourceProviders = const <String>{},
    this.operation,
  });

  factory AccountDeletionJournal.pending({
    required CloudWriteSession session,
    required String requestKey,
    Set<String> sourceProviders = const <String>{},
  }) {
    return AccountDeletionJournal(
      version: currentVersion,
      session: session,
      requestKey: requestKey,
      sourceProviders: sourceProviders,
    );
  }

  factory AccountDeletionJournal.fromJson(Map<String, Object?> json) {
    try {
      if (!setEquals(json.keys.toSet(), const <String>{
        'version',
        'session',
        'requestKey',
        'sourceProviders',
        'operation',
      })) {
        throw const FormatException();
      }
      final version = json['version'];
      final requestKey = json['requestKey'];
      final rawSession = json['session'];
      final rawOperation = json['operation'];
      final rawSourceProviders = json['sourceProviders'];
      if (version is! int ||
          version != currentVersion ||
          requestKey is! String ||
          !_validCoordinationId(requestKey) ||
          rawSession is! Map ||
          rawSourceProviders is! List) {
        throw const FormatException();
      }
      if (!setEquals(
        rawSession.keys.map((key) => key.toString()).toSet(),
        const <String>{'version', 'uid', 'epoch', 'mode'},
      )) {
        throw const FormatException();
      }
      final sourceProviders = <String>{};
      for (final provider in rawSourceProviders) {
        if (provider is! String ||
            !AccountLinkProvider.values.any((p) => p.name == provider) ||
            !sourceProviders.add(provider)) {
          throw const FormatException();
        }
      }
      final session = AccountTransitionJournal.fromJson(
        rawSession.map((key, value) => MapEntry(key.toString(), value)),
      ).session;
      AccountOperationResult? operation;
      if (rawOperation != null) {
        if (rawOperation is! Map ||
            !setEquals(
              rawOperation.keys.map((key) => key.toString()).toSet(),
              const <String>{
                'operationId',
                'kind',
                'phase',
                'version',
                'attemptCount',
                'retryable',
                'blockedReason',
              },
            )) {
          throw const FormatException();
        }
        operation = AccountOperationResult.fromJson(
          rawOperation.map((key, value) => MapEntry(key.toString(), value)),
        );
      }
      if (operation != null &&
          (operation.kind != AccountOperationKind.deletion ||
              !_validCoordinationId(operation.operationId))) {
        throw const FormatException();
      }
      if (session.mode != CloudWriteMode.quiesced &&
          session.mode != CloudWriteMode.cleanupPending) {
        throw const FormatException();
      }
      if (operation?.phase == AccountOperationPhase.completed &&
          (session.mode != CloudWriteMode.cleanupPending ||
              operation!.retryable)) {
        throw const FormatException();
      }
      return AccountDeletionJournal(
        version: version,
        session: session,
        requestKey: requestKey,
        sourceProviders: Set<String>.unmodifiable(sourceProviders),
        operation: operation,
      );
    } catch (_) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.invalidResponse,
        retryable: false,
      );
    }
  }

  static const currentVersion = 1;

  static bool _validCoordinationId(String value) =>
      value.length <= 128 &&
      RegExp(r'^[A-Za-z0-9][A-Za-z0-9._:-]*$').hasMatch(value);

  static String canonicalizeCompleted(String encoded) {
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map) throw const FormatException();
      final checkpoint = AccountDeletionJournal.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
      if (checkpoint.operation?.phase != AccountOperationPhase.completed) {
        throw const FormatException();
      }
      return jsonEncode(checkpoint.toJson());
    } on AccountOperationFailure {
      rethrow;
    } catch (_) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.invalidResponse,
        retryable: false,
      );
    }
  }

  final int version;
  final CloudWriteSession session;
  final String requestKey;
  final Set<String> sourceProviders;
  final AccountOperationResult? operation;

  String? get operationId => operation?.operationId;

  AccountDeletionJournal copyWith({
    CloudWriteSession? session,
    AccountOperationResult? operation,
  }) {
    return AccountDeletionJournal(
      version: version,
      session: session ?? this.session,
      requestKey: requestKey,
      sourceProviders: sourceProviders,
      operation: operation ?? this.operation,
    );
  }

  Map<String, Object?> toJson() => {
    'version': version,
    'session': AccountTransitionJournal.fromSession(session).toJson(),
    'requestKey': requestKey,
    'sourceProviders': sourceProviders.toList()..sort(),
    'operation': operation?.toJson(),
  };
}

typedef CompletedDeletionCheckpointReader =
    Future<AccountDeletionJournal?> Function();
typedef CompletedDeletionRecovery =
    Future<void> Function(AccountDeletionJournal checkpoint);
typedef CompletedDeletionPreflight =
    void Function(AccountDeletionJournal checkpoint);
typedef AccountDeletionFeedbackCloser = Future<void> Function();

/// Re-binds the push token to the current user after a rejected deletion
/// request handed the cloud-write session back to the source account.
typedef AccountDeletionPushRebind = Future<void> Function();
typedef AccountDeletionFeedbackActivator =
    Future<bool> Function(String deletedUid);
typedef CompletedDeletionProviderCleanup = Future<void> Function();
typedef CompletedDeletionFirebaseRecovery = Future<void> Function();

bool _isStrictCompletedDeletionRecoveryCheckpoint(
  AccountDeletionJournal checkpoint,
) {
  final operation = checkpoint.operation;
  return operation?.kind == AccountOperationKind.deletion &&
      operation?.phase == AccountOperationPhase.completed &&
      operation?.retryable == false &&
      checkpoint.operationId != null &&
      checkpoint.session.mode == CloudWriteMode.cleanupPending;
}

void assertCompletedDeletionRecoveryIdentitySafe({
  required AccountDeletionJournal checkpoint,
  required String? currentUid,
  required bool currentIsAnonymous,
}) {
  final normalizedCurrent = currentUid?.trim();
  final isDifferentIdentity =
      normalizedCurrent != null &&
      normalizedCurrent.isNotEmpty &&
      normalizedCurrent != checkpoint.session.uid;
  if (isDifferentIdentity &&
      (!currentIsAnonymous ||
          !_isStrictCompletedDeletionRecoveryCheckpoint(checkpoint))) {
    throw const AccountOperationFailure(
      AccountOperationFailureCode.blocked,
      retryable: false,
    );
  }
}

void assertCompletedDeletionFeedbackActivationIdentitySafe({
  required AccountDeletionJournal checkpoint,
  required String? currentUid,
  required bool currentIsAnonymous,
}) {
  if (!_isStrictCompletedDeletionRecoveryCheckpoint(checkpoint) ||
      !isCompletedDeletionAlreadyRecovered(
        deletedUid: checkpoint.session.uid,
        currentUid: currentUid,
        currentIsAnonymous: currentIsAnonymous,
      )) {
    throw const AccountOperationFailure(
      AccountOperationFailureCode.blocked,
      retryable: false,
    );
  }
}

bool isCompletedDeletionAlreadyRecovered({
  required String deletedUid,
  required String? currentUid,
  required bool currentIsAnonymous,
}) {
  final deleted = deletedUid.trim();
  final current = currentUid?.trim();
  return deleted.isNotEmpty &&
      current != null &&
      current.isNotEmpty &&
      current != deleted &&
      currentIsAnonymous;
}

Future<void> recoverCompletedDeletionIdentity({
  required AccountDeletionJournal checkpoint,
  required String? currentUid,
  required bool currentIsAnonymous,
  CompletedDeletionProviderCleanup? cleanupGoogleProvider,
  CompletedDeletionProviderCleanup? cleanupFacebookProvider,
  required CompletedDeletionFirebaseRecovery recoverFirebaseIdentity,
}) async {
  assertCompletedDeletionRecoveryIdentitySafe(
    checkpoint: checkpoint,
    currentUid: currentUid,
    currentIsAnonymous: currentIsAnonymous,
  );
  final normalizedCurrent = currentUid?.trim();

  final failures = <Object>[];
  for (final entry in {
    'google': cleanupGoogleProvider,
    'facebook': cleanupFacebookProvider,
  }.entries) {
    if (!checkpoint.sourceProviders.contains(entry.key)) continue;
    try {
      final cleanup = entry.value;
      if (cleanup == null) {
        throw const AccountOperationFailure(
          AccountOperationFailureCode.unavailable,
          retryable: true,
        );
      }
      await cleanup();
    } catch (error) {
      failures.add(error);
    }
  }

  final alreadyRecovered = isCompletedDeletionAlreadyRecovered(
    deletedUid: checkpoint.session.uid,
    currentUid: currentUid,
    currentIsAnonymous: currentIsAnonymous,
  );
  if (!alreadyRecovered) {
    if (normalizedCurrent == null ||
        normalizedCurrent.isEmpty ||
        normalizedCurrent == checkpoint.session.uid) {
      try {
        await recoverFirebaseIdentity();
      } catch (error) {
        failures.add(error);
      }
    } else {
      failures.add(
        const AccountOperationFailure(
          AccountOperationFailureCode.blocked,
          retryable: false,
        ),
      );
    }
  }

  if (failures.isNotEmpty) {
    throw AccountDeletionRecoveryException(List<Object>.unmodifiable(failures));
  }
}

class CompletedDeletionFeedbackActivationCoordinator {
  const CompletedDeletionFeedbackActivationCoordinator({
    required this.completedStore,
    required this.activationStore,
    required this.activateFeedback,
  });

  final AccountDeletionJournalStore completedStore;
  final AccountDeletionJournalStore activationStore;
  final AccountDeletionFeedbackActivator activateFeedback;

  Future<void> run() async {
    final completed = await _read(completedStore);
    final activation = await _read(activationStore);
    final checkpoint = completed ?? activation;
    if (checkpoint?.operation?.phase != AccountOperationPhase.completed ||
        checkpoint?.operationId == null ||
        (completed != null &&
            activation != null &&
            jsonEncode(completed.toJson()) !=
                jsonEncode(activation.toJson()))) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    final durableCheckpoint = checkpoint!;

    if (activation == null) {
      await _write(activationStore, durableCheckpoint);
    }
    if (completed != null) {
      await _clear(completedStore, durableCheckpoint.operationId!);
    }

    bool activated;
    try {
      activated = await activateFeedback(durableCheckpoint.session.uid);
    } catch (_) {
      throw _retryableFailure();
    }
    if (!activated) {
      throw _retryableFailure();
    }

    await _clear(activationStore, durableCheckpoint.operationId!);
  }

  Future<AccountDeletionJournal?> _read(
    AccountDeletionJournalStore store,
  ) async {
    try {
      return await store.read();
    } on AccountOperationFailure {
      rethrow;
    } catch (_) {
      throw _retryableFailure();
    }
  }

  Future<void> _write(
    AccountDeletionJournalStore store,
    AccountDeletionJournal checkpoint,
  ) async {
    try {
      await store.write(checkpoint);
    } catch (_) {
      throw _retryableFailure();
    }
  }

  Future<void> _clear(
    AccountDeletionJournalStore store,
    String operationId,
  ) async {
    try {
      await store.clearCompleted(operationId);
    } catch (_) {
      throw _retryableFailure();
    }
  }

  static AccountOperationFailure _retryableFailure() =>
      const AccountOperationFailure(
        AccountOperationFailureCode.unavailable,
        retryable: true,
      );
}

typedef CompletedDeletionFeedbackPreparation = Future<bool> Function();
typedef CompletedDeletionFeedbackFinalization = Future<void> Function();

class CompletedDeletionFeedbackSerialGate {
  Future<void> _tail = Future<void>.value();

  Future<T> run<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    _tail = result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }
}

/// Keeps the durable admission scope separate from feedback activation.
///
/// The preparation callback may hold the shared account-auth gate. It must
/// finish before [closeAfterAdmission] and [finalizeAfterAdmission], because
/// both feedback lifecycle operations serialize with activation, whose
/// authoritative journal reads acquire that same gate.
class CompletedDeletionFeedbackFinalizer {
  const CompletedDeletionFeedbackFinalizer({
    required this.prepareWithinAdmission,
    required this.closeAfterAdmission,
    required this.finalizeAfterAdmission,
  });

  final CompletedDeletionFeedbackPreparation prepareWithinAdmission;
  final CompletedDeletionFeedbackFinalization closeAfterAdmission;
  final CompletedDeletionFeedbackFinalization finalizeAfterAdmission;

  Future<bool> run() async {
    if (!await prepareWithinAdmission()) {
      return false;
    }
    await closeAfterAdmission();
    await finalizeAfterAdmission();
    return true;
  }
}

Future<void> _noopAccountDeletionFeedbackCloser() async {}

Future<void> _noopAccountDeletionPushRebind() async {}

class AccountDeletionRemoteGate {
  const AccountDeletionRemoteGate({
    required this.readCheckpoint,
    required this.startOrResumeRemote,
    required this.recoverCompleted,
    required this.preflight,
    this.closeFeedback = _noopAccountDeletionFeedbackCloser,
  });

  final CompletedDeletionCheckpointReader readCheckpoint;
  final Future<void> Function() startOrResumeRemote;
  final CompletedDeletionRecovery recoverCompleted;
  final CompletedDeletionPreflight preflight;
  final AccountDeletionFeedbackCloser closeFeedback;

  Future<void> run() async {
    final checkpoint = await readCheckpoint();
    if (checkpoint?.operation?.phase == AccountOperationPhase.completed) {
      preflight(checkpoint!);
      await closeFeedback();
      await recoverCompleted(checkpoint);
      return;
    }
    await startOrResumeRemote();
  }
}

/// Recovers only an already-completed account deletion.
///
/// Unlike [AccountDeletionRemoteGate], absence or mutation of the completed
/// checkpoint is a hard block and can never fall through to a new request.
class CompletedAccountDeletionRecoveryGate {
  const CompletedAccountDeletionRecoveryGate({
    required this.readCheckpoint,
    required this.recoverCompleted,
    required this.closeFeedback,
    required this.preflight,
  });

  final CompletedDeletionCheckpointReader readCheckpoint;
  final CompletedDeletionRecovery recoverCompleted;
  final AccountDeletionFeedbackCloser closeFeedback;
  final CompletedDeletionPreflight preflight;

  Future<void> run() async {
    final checkpoint = await readCheckpoint();
    if (checkpoint?.operation?.phase != AccountOperationPhase.completed ||
        checkpoint?.operationId == null) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    preflight(checkpoint!);
    await closeFeedback();
    await recoverCompleted(checkpoint);
  }
}

/// Retained for the local cleanup workflow's existing recovery contract.
class AccountDeletionRecoveryException implements Exception {
  const AccountDeletionRecoveryException(this.causes);

  final List<Object> causes;

  @override
  String toString() =>
      'The account was deleted, but identity recovery failed '
      '(${causes.length} failure(s)).';
}

/// Orders sensitive remote account deletion operations around Task 2's strict
/// push-ownership transition.
class AccountDeletionCoordinator {
  const AccountDeletionCoordinator({
    required this.operations,
    required this.ownershipTransitions,
    required this.sessions,
    this.closeFeedback = _noopAccountDeletionFeedbackCloser,
    this.rebindPush = _noopAccountDeletionPushRebind,
  });

  final AccountDeletionOperations operations;
  final PushOwnershipTransitionCoordinator ownershipTransitions;
  final CloudWriteSessionController sessions;
  final AccountDeletionFeedbackCloser closeFeedback;
  final AccountDeletionPushRebind rebindPush;

  Future<void> deleteAccount() async {
    try {
      await _deleteAccount();
    } on AccountOperationFailure {
      rethrow;
    } on AccountDeletionRecoveryException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_safeAccountDeletionFailure(error), stackTrace);
    }
  }

  Future<void> _deleteAccount() async {
    final existing = await operations.readDeletionJournal();
    if (existing != null) {
      await resumePendingDeletion(journal: existing);
      return;
    }

    // A secure receipt can outlive the first non-secret journal write. Reuse
    // that exact capability/request key so the next explicit deletion remains
    // idempotent. A receipt owned by any other source fails closed.
    final orphanReceipt = await operations.readDeletionStatusReceipt();
    if (orphanReceipt != null && orphanReceipt.sourceUid != operations.userId) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }

    final providers = operations.providerState;
    String? appleAuthorizationCode;
    if (providers.isAppleLinked) {
      final code = (await operations.reauthenticateWithApple())?.trim();
      appleAuthorizationCode = code == null || code.isEmpty ? null : code;
    } else if (providers.isGoogleLinked) {
      await operations.reauthenticateWithGoogle();
    } else if (providers.isFacebookLinked) {
      await operations.reauthenticateWithFacebook();
    }

    AccountDeletionJournal? journal;
    // Set once the server has durably accepted the request. A failure before
    // that leaves nothing to resume server-side, so the source session is
    // handed back (_reacquireSourceSessionAfterRejectedRequest) instead of
    // staying `blocked` until the next app start.
    var serverAccepted = false;
    try {
      final transitionResult = await ownershipTransitions.run(
        oldUid: operations.userId,
        transition: () async {
          final quiesced = sessions.current;
          if (quiesced == null ||
              quiesced.uid != operations.userId ||
              quiesced.mode != CloudWriteMode.quiesced) {
            throw const AccountOperationFailure(
              AccountOperationFailureCode.blocked,
              retryable: false,
            );
          }
          final requestKey =
              orphanReceipt?.requestKey ?? operations.createRequestKey();
          var receipt = await operations.createDeletionStatusReceipt(
            sourceUid: operations.userId,
            requestKey: requestKey,
          );
          journal = AccountDeletionJournal.pending(
            session: quiesced,
            requestKey: requestKey,
            sourceProviders: {
              if (operations.providerState.isGoogleLinked) 'google',
              if (operations.providerState.isAppleLinked) 'apple',
              if (operations.providerState.isFacebookLinked) 'facebook',
            },
          );
          await operations.writeDeletionJournal(journal!);
          final requested = orphanReceipt == null
              ? await operations.requestAccountDeletion(
                  AccountDeletionRequest(
                    requestKey: journal!.requestKey,
                    terminalStatusReceipt: receipt.terminalStatusReceipt,
                  ),
                )
              : await _readReceiptStatusOrRequest(journal!, receipt);
          _requireDeletionOperation(requested);
          serverAccepted = true;
          receipt = await operations.bindDeletionStatusReceipt(
            expected: receipt,
            operationId: requested.operationId,
          );
          journal = journal!.copyWith(operation: requested);
          await operations.writeDeletionJournal(journal!);
          await closeFeedback();
          // The accepted result is finished synchronously here (no polling):
          // journal keeps carrying the stale `quiesced` session throughout
          // this closure — only the caller's _persistCurrentOwnedSession
          // (below, once the ownership transition has advanced the session
          // to `cleanupPending`) may durably persist a `completed` operation,
          // since AccountDeletionJournal.fromJson requires a completed
          // journal's session to already be `cleanupPending`.
          journal = await _acceptAndFinishDeletion(
            journal!,
            requested,
            appleAuthorizationCode: appleAuthorizationCode,
          );
        },
      );
      if (transitionResult != CloudWriteResult.completed) {
        throw const AccountOperationFailure(
          AccountOperationFailureCode.blocked,
          retryable: false,
        );
      }
    } catch (_) {
      if (!serverAccepted) {
        await _reacquireSourceSessionAfterRejectedRequest();
      }
      await _persistCurrentOwnedSession(journal);
      rethrow;
    }
    await _persistCurrentOwnedSession(journal);
    await _recoverDeletedIdentity();
  }

  /// Hands the cloud-write session back to the source account after a
  /// deletion request that never reached durable server acceptance.
  ///
  /// `PushOwnershipTransitionCoordinator.run` parks the session in `blocked`
  /// whenever its transition throws. That is right once the server owns a
  /// deletion, but a request lost to a network error (or refused outright)
  /// leaves the account intact, and a blocked session would then reject
  /// every retry until the app restarts. Mirrors the recovery in
  /// `AccountSwitchCoordinator.switchToExisting`.
  Future<void> _reacquireSourceSessionAfterRejectedRequest() async {
    final current = sessions.current;
    if (current == null ||
        current.uid != operations.userId ||
        current.mode != CloudWriteMode.blocked) {
      return;
    }
    sessions.acquire(operations.userId);
    try {
      await rebindPush();
    } catch (error) {
      AccountFailureDiagnostics.log('deletion.rebindPush.failed', error);
    }
  }

  /// Accepts an in-flight deletion request and finishes it on this device
  /// without waiting on the server's multi-tick worker.
  ///
  /// [requested] is the direct result of `requestAccountDeletion` (or, for an
  /// orphan receipt, `_readReceiptStatusOrRequest`) — it is trusted as-is,
  /// never re-polled. Only `blocked`/`cancelled` reject the deletion; every
  /// other phase (`deletionRequested`, `userTreeDeleting`,
  /// `appleRevocationPending`, or an already-`completed` fast path) means the
  /// server has durably accepted the request, so this device may finish
  /// immediately: attempt Apple revocation with the transient code, delete
  /// the local Firebase Auth user best-effort, and mark the journal completed.
  /// The worker retries account-data deletion independently; without revocation
  /// input it records that the Apple connection needs manual removal.
  Future<AccountDeletionJournal> _acceptAndFinishDeletion(
    AccountDeletionJournal journal,
    AccountOperationResult requested, {
    String? appleAuthorizationCode,
  }) async {
    if (requested.phase == AccountOperationPhase.blocked ||
        requested.phase == AccountOperationPhase.cancelled) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    if (appleAuthorizationCode != null &&
        requested.phase != AccountOperationPhase.completed) {
      try {
        await operations.completeAppleRevocation(
          AppleRevocationCompletionRequest(
            operationId: requested.operationId,
            expectedVersion: requested.version,
            authorizationCode: appleAuthorizationCode,
          ),
        );
      } catch (error) {
        AccountFailureDiagnostics.log(
          'deletion.appleRevocation.deferred',
          error,
        );
      }
    }
    await operations.deleteFirebaseUser();
    // "completed" here means: irreversibly accepted by the server AND the
    // Auth identity removed from this device. Server-side data cleanup keeps
    // running in the background and is verified silently through the
    // existing status receipt (AccountDeletionReceiptRecoveryCoordinator).
    // This keeps the existing local-cleanup -> feedback-activation contract
    // unchanged: CompletedDeletionFeedbackActivationCoordinator still expects
    // a journal whose operation.phase == completed once local cleanup runs.
    return journal.copyWith(
      operation: AccountOperationResult(
        operationId: requested.operationId,
        kind: AccountOperationKind.deletion,
        phase: AccountOperationPhase.completed,
        version: requested.version,
        attemptCount: requested.attemptCount,
        retryable: false,
      ),
    );
  }

  Future<void> resumePendingDeletion({AccountDeletionJournal? journal}) async {
    try {
      final pending = journal ?? await operations.readDeletionJournal();
      if (pending == null) {
        return;
      }
      if (pending.session.uid != operations.userId) {
        throw const AccountOperationFailure(
          AccountOperationFailureCode.permissionDenied,
          retryable: false,
        );
      }
      final operation = pending.operation;
      if (operation == null) {
        // The request never reached the server — nothing durable to resume.
        // Discard the stale journal and run the normal flow fresh.
        await operations.clearPendingDeletionJournal();
        await _deleteAccount();
        return;
      }
      if (operation.phase == AccountOperationPhase.completed) {
        // Already irreversibly accepted and the Auth identity already
        // removed from this device. Local cleanup owns the rest — never
        // touch the journal here.
        await _recoverDeletedIdentity();
        return;
      }
      // A legacy journal (from a build before this workflow existed, or a
      // crash between the initial journal write and its completion). No
      // fresh Apple authorization code is available without an interactive
      // prompt, so revocation is skipped. The worker continues account-data
      // deletion and records that the Apple connection needs manual removal.
      _requireExactSession(pending.session);
      await operations.deleteFirebaseUser();
      var expectedSession = pending.session;
      _requireExactSession(expectedSession);
      if (expectedSession.mode != CloudWriteMode.cleanupPending) {
        expectedSession = sessions.transition(CloudWriteMode.cleanupPending);
      }
      await operations.writeDeletionJournal(
        pending.copyWith(
          session: expectedSession,
          operation: AccountOperationResult(
            operationId: operation.operationId,
            kind: AccountOperationKind.deletion,
            phase: AccountOperationPhase.completed,
            version: operation.version,
            attemptCount: operation.attemptCount,
            retryable: false,
          ),
        ),
      );
      await _recoverDeletedIdentity();
    } on AccountOperationFailure {
      rethrow;
    } on AccountDeletionRecoveryException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(_safeAccountDeletionFailure(error), stackTrace);
    }
  }

  AccountOperationFailure _safeAccountDeletionFailure(Object error) {
    if (error is AccountDeletionStatusReceiptFailure) {
      return switch (error.code) {
        AccountDeletionStatusReceiptFailureCode.unavailable ||
        AccountDeletionStatusReceiptFailureCode.verificationFailed =>
          const AccountOperationFailure(
            AccountOperationFailureCode.unavailable,
            retryable: true,
          ),
        AccountDeletionStatusReceiptFailureCode.invalidRecord ||
        AccountDeletionStatusReceiptFailureCode.conflict =>
          const AccountOperationFailure(
            AccountOperationFailureCode.blocked,
            retryable: false,
          ),
      };
    }
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'requires-recent-login' => const AccountOperationFailure(
          AccountOperationFailureCode.recentAuthenticationRequired,
          retryable: false,
        ),
        'user-token-expired' ||
        'invalid-user-token' => const AccountOperationFailure(
          AccountOperationFailureCode.authenticationRequired,
          retryable: false,
        ),
        'network-request-failed' => const AccountOperationFailure(
          AccountOperationFailureCode.unavailable,
          retryable: true,
        ),
        _ => const AccountOperationFailure(
          AccountOperationFailureCode.unknown,
          retryable: false,
        ),
      };
    }
    if (error is FirebaseException) {
      return switch (error.code) {
        'permission-denied' => const AccountOperationFailure(
          AccountOperationFailureCode.permissionDenied,
          retryable: false,
        ),
        'unavailable' => const AccountOperationFailure(
          AccountOperationFailureCode.unavailable,
          retryable: true,
        ),
        _ => const AccountOperationFailure(
          AccountOperationFailureCode.unknown,
          retryable: false,
        ),
      };
    }
    return const AccountOperationFailure(
      AccountOperationFailureCode.unknown,
      retryable: false,
    );
  }

  Future<void> _persistCurrentOwnedSession(
    AccountDeletionJournal? journal,
  ) async {
    final current = sessions.current;
    if (journal != null &&
        current != null &&
        current.uid == operations.userId) {
      await operations.writeDeletionJournal(journal.copyWith(session: current));
    }
  }

  Future<void> _recoverDeletedIdentity() async {
    try {
      await operations.recoverDeletedIdentity();
    } on AccountDeletionRecoveryException {
      rethrow;
    } catch (error) {
      throw AccountDeletionRecoveryException(<Object>[error]);
    }
  }

  Future<AccountOperationResult> _readReceiptStatusOrRequest(
    AccountDeletionJournal journal,
    AccountDeletionStatusReceipt receipt,
  ) async {
    try {
      return await operations.getAccountDeletionStatusByReceipt(
        AccountDeletionStatusByReceiptRequest(
          terminalStatusReceipt: receipt.terminalStatusReceipt,
        ),
      );
    } on AccountOperationFailure catch (failure) {
      if (failure.code != AccountOperationFailureCode.operationNotFound) {
        rethrow;
      }
      return operations.requestAccountDeletion(
        AccountDeletionRequest(
          requestKey: journal.requestKey,
          terminalStatusReceipt: receipt.terminalStatusReceipt,
        ),
      );
    }
  }

  void _requireExactSession(CloudWriteSession expected) {
    if (sessions.current != expected) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
  }

  void _requireDeletionOperation(
    AccountOperationResult result, {
    String? expectedOperationId,
  }) {
    if (result.kind != AccountOperationKind.deletion ||
        (expectedOperationId != null &&
            result.operationId != expectedOperationId)) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.invalidResponse,
        retryable: false,
      );
    }
  }
}

typedef AccountDeletionReceiptStatusReader =
    Future<AccountOperationResult> Function(
      AccountDeletionStatusByReceiptRequest request,
    );
typedef AccountDeletionReceiptAcknowledger =
    Future<void> Function(AccountDeletionStatusByReceiptRequest request);
typedef AccountDeletionReceiptIdentityReader =
    ({String? uid, bool isAnonymous}) Function();

enum AccountDeletionReceiptRecoveryStatus { pending, completed, unavailable }

/// Recovers only an already-requested deletion through its device-held status
/// capability. This path never creates or advances a remote operation and can
/// run after the worker has deleted the source Firebase Auth identity.
class AccountDeletionReceiptRecoveryCoordinator {
  const AccountDeletionReceiptRecoveryCoordinator({
    required this.journalStore,
    required this.receiptStore,
    required this.sessions,
    required this.currentIdentity,
    required this.readStatus,
    required this.acknowledge,
    required this.closeFeedback,
    required this.recoverCompleted,
  });

  final AccountDeletionJournalStore journalStore;
  final AccountDeletionStatusReceiptStore receiptStore;
  final CloudWriteSessionController sessions;
  final AccountDeletionReceiptIdentityReader currentIdentity;
  final AccountDeletionReceiptStatusReader readStatus;
  final AccountDeletionReceiptAcknowledger acknowledge;
  final AccountDeletionFeedbackCloser closeFeedback;
  final CompletedDeletionRecovery recoverCompleted;

  Future<AccountDeletionReceiptRecoveryStatus> resume() async {
    try {
      return await _resume();
    } on AccountOperationFailure catch (failure) {
      if (failure.retryable ||
          failure.code == AccountOperationFailureCode.operationNotFound) {
        return AccountDeletionReceiptRecoveryStatus.unavailable;
      }
      rethrow;
    } on AccountDeletionStatusReceiptFailure catch (failure) {
      if (failure.code == AccountDeletionStatusReceiptFailureCode.unavailable ||
          failure.code ==
              AccountDeletionStatusReceiptFailureCode.verificationFailed) {
        return AccountDeletionReceiptRecoveryStatus.unavailable;
      }
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    } on AccountDeletionRecoveryException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        const AccountOperationFailure(
          AccountOperationFailureCode.unknown,
          retryable: false,
        ),
        stackTrace,
      );
    }
  }

  /// Silent, best-effort background verification.
  ///
  /// A journal that is ALREADY a locally-completed checkpoint on entry means
  /// `AccountDeletionCoordinator._acceptAndFinishDeletion`/
  /// `resumePendingDeletion` already ran identity recovery synchronously
  /// before this ever runs — so for that shape this never touches the
  /// journal (local cleanup owns it) and never re-runs [recoverCompleted].
  /// A journal that is NOT yet completed on entry is this coordinator's own
  /// responsibility to finish (legacy pre-T5 in-flight deletions): it still
  /// upgrades the journal to completed and runs [recoverCompleted] itself,
  /// exactly as before T5.
  Future<AccountDeletionReceiptRecoveryStatus> _resume() async {
    final identitySnapshot = _identitySnapshot();
    final storedJournal = await _guardIdentity(
      identitySnapshot,
      journalStore.read,
    );
    final liveUid = identitySnapshot.uid;

    AccountDeletionJournal? activeJournal;
    var wasAlreadyCompleted = false;
    if (storedJournal != null) {
      wasAlreadyCompleted =
          storedJournal.operation?.phase == AccountOperationPhase.completed;
      final movedToFreshAnonymousIdentity =
          !wasAlreadyCompleted &&
          liveUid != null &&
          liveUid != storedJournal.session.uid &&
          identitySnapshot.isAnonymous;
      if (movedToFreshAnonymousIdentity) {
        // A legacy (pre-completion) journal this device already moved on
        // from to a fresh anonymous identity — the startup resolver durably
        // discards exactly this shape. Treat it as absent here too rather
        // than depending on that write having already landed.
        activeJournal = null;
      } else {
        activeJournal = storedJournal;
        _requireSafeStartingIdentity(activeJournal, identitySnapshot);
      }
    }

    final receipt = await _guardIdentity(identitySnapshot, receiptStore.read);
    if (receipt == null) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    if (activeJournal != null) {
      _requireMatchingReceipt(activeJournal, receipt);
    }

    AccountOperationResult status;
    try {
      status = await _guardIdentity(
        identitySnapshot,
        () => readStatus(
          AccountDeletionStatusByReceiptRequest(
            terminalStatusReceipt: receipt.terminalStatusReceipt,
          ),
        ),
      );
    } on AccountOperationFailure catch (failure) {
      if (failure.code != AccountOperationFailureCode.operationNotFound ||
          !(activeJournal == null || wasAlreadyCompleted)) {
        rethrow;
      }
      // The server no longer recognizes this operation, and either there is
      // no local journal to protect, or it is already the locally-completed
      // checkpoint (recovered elsewhere): a previous ACK may have committed
      // server-side while its response was lost. Acknowledge (idempotent)
      // and retire the capability; never re-run recovery here.
      await _guardIdentity(identitySnapshot, closeFeedback);
      await _guardIdentity(
        identitySnapshot,
        () => acknowledge(
          AccountDeletionStatusByReceiptRequest(
            terminalStatusReceipt: receipt.terminalStatusReceipt,
          ),
        ),
      );
      await _clearReceipt(identitySnapshot, receipt);
      return AccountDeletionReceiptRecoveryStatus.completed;
    }

    if (activeJournal != null) {
      _requireCompatibleStatus(activeJournal, receipt, status);
    }
    if (status.phase == AccountOperationPhase.blocked ||
        status.phase == AccountOperationPhase.cancelled) {
      // Give up silently rather than throw: a locally-completed deletion has
      // nothing left to undo, and a not-yet-completed legacy journal has no
      // interactive user watching this background verification either.
      await _guardIdentity(identitySnapshot, closeFeedback);
      await _clearReceipt(identitySnapshot, receipt);
      AccountFailureDiagnostics.log('deletion.receipt.serverRejected', null);
      return AccountDeletionReceiptRecoveryStatus.completed;
    }

    final boundReceipt = await _guardIdentity(
      identitySnapshot,
      () => receiptStore.bindOperation(
        expected: receipt,
        operationId: status.operationId,
      ),
    );
    final stillPending = status.phase != AccountOperationPhase.completed;
    if (stillPending) {
      await _guardIdentity(identitySnapshot, closeFeedback);
      // A journal that is already the locally-completed checkpoint must
      // never be downgraded back to a non-terminal phase.
      if (activeJournal != null && !wasAlreadyCompleted) {
        await _guardIdentity(
          identitySnapshot,
          () => journalStore.write(activeJournal!.copyWith(operation: status)),
        );
      }
      return AccountDeletionReceiptRecoveryStatus.pending;
    }
    if (status.retryable) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.invalidResponse,
        retryable: false,
      );
    }

    await _guardIdentity(identitySnapshot, closeFeedback);
    if (activeJournal != null && !wasAlreadyCompleted) {
      _requireIdentityUnchanged(identitySnapshot);
      final completed = activeJournal.copyWith(
        operation: status,
        session: _cleanupSession(activeJournal),
      );
      _requireIdentityUnchanged(identitySnapshot);
      // The non-secret completed checkpoint is the durable proof boundary.
      // ACK and secure-capability removal may be retried after any later
      // failure.
      await _guardIdentity(
        identitySnapshot,
        () => journalStore.write(completed),
      );
      await _guardIdentity(
        identitySnapshot,
        () => acknowledge(
          AccountDeletionStatusByReceiptRequest(
            terminalStatusReceipt: boundReceipt.terminalStatusReceipt,
          ),
        ),
      );
      await _clearReceipt(identitySnapshot, boundReceipt);
      _requireIdentityUnchanged(identitySnapshot);
      await recoverCompleted(completed);
      return AccountDeletionReceiptRecoveryStatus.completed;
    }

    // The journal is already the locally-completed checkpoint (or absent):
    // nothing left to write, and identity recovery already happened
    // elsewhere — never touch the journal or re-run recovery here.
    await _guardIdentity(
      identitySnapshot,
      () => acknowledge(
        AccountDeletionStatusByReceiptRequest(
          terminalStatusReceipt: boundReceipt.terminalStatusReceipt,
        ),
      ),
    );
    await _clearReceipt(identitySnapshot, boundReceipt);
    return AccountDeletionReceiptRecoveryStatus.completed;
  }

  CloudWriteSession _cleanupSession(AccountDeletionJournal journal) {
    if (journal.session.mode == CloudWriteMode.cleanupPending) {
      return journal.session;
    }
    final current = sessions.current;
    if (current == journal.session) {
      return sessions.transition(CloudWriteMode.cleanupPending);
    }
    // A prior attempt can transition the in-memory fence and then fail while
    // durably writing the completed journal. Accept only that exact one-step
    // successor so the same receipt/status operation remains retryable.
    if (current != null &&
        current.uid == journal.session.uid &&
        current.mode == CloudWriteMode.cleanupPending &&
        current.epoch == journal.session.epoch + 1) {
      return current;
    }
    if (current == null) {
      return journal.session.copyWith(mode: CloudWriteMode.cleanupPending);
    }
    final identity = currentIdentity();
    if (identity.isAnonymous &&
        identity.uid == current.uid &&
        current.uid != journal.session.uid) {
      return journal.session.copyWith(mode: CloudWriteMode.cleanupPending);
    }
    throw const AccountOperationFailure(
      AccountOperationFailureCode.blocked,
      retryable: false,
    );
  }

  Future<void> _clearReceipt(
    ({String? uid, bool isAnonymous}) identitySnapshot,
    AccountDeletionStatusReceipt receipt,
  ) async {
    final cleared = await _guardIdentity(
      identitySnapshot,
      () => receiptStore.clearIfCurrent(receipt),
    );
    if (!cleared) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
  }

  void _requireMatchingReceipt(
    AccountDeletionJournal journal,
    AccountDeletionStatusReceipt receipt,
  ) {
    final operationMatches =
        receipt.operationId == null ||
        journal.operationId == null ||
        receipt.operationId == journal.operationId;
    if (!receipt.matchesWorkflow(
          sourceUid: journal.session.uid,
          requestKey: journal.requestKey,
        ) ||
        !operationMatches) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
  }

  void _requireSafeStartingIdentity(
    AccountDeletionJournal journal,
    ({String? uid, bool isAnonymous}) identity,
  ) {
    final uid = identity.uid;
    final isCompletedAfterRecovery =
        journal.operation?.phase == AccountOperationPhase.completed &&
        journal.operation?.retryable == false &&
        journal.session.mode == CloudWriteMode.cleanupPending;
    final safe = switch (uid) {
      null => !identity.isAnonymous,
      final value when value == journal.session.uid => true,
      _ => identity.isAnonymous && isCompletedAfterRecovery,
    };
    if (!safe) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
  }

  void _requireCompatibleStatus(
    AccountDeletionJournal journal,
    AccountDeletionStatusReceipt receipt,
    AccountOperationResult status,
  ) {
    final prior = journal.operation;
    final expectedOperationId = prior?.operationId ?? receipt.operationId;
    if (status.kind != AccountOperationKind.deletion ||
        (expectedOperationId != null &&
            status.operationId != expectedOperationId) ||
        (prior != null && status.version < prior.version)) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.invalidResponse,
        retryable: false,
      );
    }
  }

  ({String? uid, bool isAnonymous}) _identitySnapshot() {
    final identity = currentIdentity();
    final normalized = identity.uid?.trim();
    return (
      uid: normalized == null || normalized.isEmpty ? null : normalized,
      isAnonymous: identity.isAnonymous,
    );
  }

  void _requireIdentityUnchanged(({String? uid, bool isAnonymous}) expected) {
    if (_identitySnapshot() != expected) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
  }

  Future<T> _guardIdentity<T>(
    ({String? uid, bool isAnonymous}) expected,
    Future<T> Function() action,
  ) async {
    _requireIdentityUnchanged(expected);
    try {
      final result = await action();
      _requireIdentityUnchanged(expected);
      return result;
    } catch (error, stackTrace) {
      _requireIdentityUnchanged(expected);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}

class _FirebaseAccountDeletionOperations implements AccountDeletionOperations {
  const _FirebaseAccountDeletionOperations({
    required this.user,
    required this.client,
    required this.anonymousSource,
    required this.sessions,
    required this.journalStore,
    required this.receiptStore,
  });

  final User user;
  final AccountOperationGateway client;
  final FreshAnonymousAccountOperationGateway anonymousSource;
  final CloudWriteSessionController sessions;
  final AccountDeletionJournalStore journalStore;
  final AccountDeletionStatusReceiptStore receiptStore;

  @override
  String get userId => user.uid;

  @override
  AuthProviderState get providerState => AuthProviderState.fromProviderIds(
    user.providerData.map((provider) => provider.providerId),
  );

  @override
  Future<void> recoverDeletedIdentity() async {
    final failures = <Object>[];
    if (providerState.isFacebookLinked) {
      try {
        await FacebookOAuthClient.signOut();
      } catch (error) {
        failures.add(error);
      }
    }
    if (providerState.isGoogleLinked) {
      try {
        await GoogleOAuthClient.signOut();
      } catch (error) {
        failures.add(error);
      }
    }
    final auth = AuthService._auth;
    if (auth == null) {
      failures.add(
        const AccountOperationFailure(
          AccountOperationFailureCode.authenticationRequired,
          retryable: false,
        ),
      );
    } else {
      try {
        await auth.signOut();
      } catch (error) {
        failures.add(error);
      }
      Object? lastAnonymousFailure;
      for (var attempt = 0; attempt < 2; attempt += 1) {
        try {
          await AuthService.ensureSignedIn();
          lastAnonymousFailure = null;
          break;
        } catch (error) {
          lastAnonymousFailure = error;
        }
      }
      if (lastAnonymousFailure != null) {
        failures.add(lastAnonymousFailure);
      }
    }
    if (failures.isNotEmpty) {
      throw AccountDeletionRecoveryException(
        List<Object>.unmodifiable(failures),
      );
    }
  }

  @override
  Future<AccountOperationResult> completeAppleRevocation(
    AppleRevocationCompletionRequest request,
  ) {
    return client.completeAppleRevocation(
      AppleRevocationCompletionRequest(
        operationId: request.operationId,
        expectedVersion: request.expectedVersion,
        authorizationCode: request.authorizationCode,
        clientKind: !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? AppleAuthorizationClientKind.web
            : AppleAuthorizationClientKind.native,
      ),
    );
  }

  @override
  String createRequestKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  @override
  Future<AccountOperationResult> getAccountOperation(
    AccountOperationStatusRequest request,
  ) {
    return client.getAccountOperation(request);
  }

  @override
  Future<AccountOperationResult> getAccountDeletionStatusByReceipt(
    AccountDeletionStatusByReceiptRequest request,
  ) {
    return client.getAccountDeletionStatusByReceipt(request);
  }

  @override
  Future<void> acknowledgeAccountDeletionStatusReceipt(
    AccountDeletionStatusByReceiptRequest request,
  ) {
    return client.acknowledgeAccountDeletionStatusReceipt(request);
  }

  @override
  Future<AccountDeletionJournal?> readDeletionJournal() {
    return journalStore.read();
  }

  @override
  Future<AccountDeletionStatusReceipt?> readDeletionStatusReceipt() {
    return receiptStore.read();
  }

  @override
  Future<AccountDeletionStatusReceipt> createDeletionStatusReceipt({
    required String sourceUid,
    required String requestKey,
  }) {
    return receiptStore.create(sourceUid: sourceUid, requestKey: requestKey);
  }

  @override
  Future<AccountDeletionStatusReceipt> bindDeletionStatusReceipt({
    required AccountDeletionStatusReceipt expected,
    required String operationId,
  }) {
    return receiptStore.bindOperation(
      expected: expected,
      operationId: operationId,
    );
  }

  @override
  Future<bool> clearDeletionStatusReceipt(
    AccountDeletionStatusReceipt expected,
  ) {
    return receiptStore.clearIfCurrent(expected);
  }

  @override
  Future<String?> reauthenticateWithApple() {
    return AuthService._reauthenticateWithApple(user);
  }

  @override
  Future<void> reauthenticateWithGoogle() {
    return AuthService._reauthenticateWithGoogle(user);
  }

  @override
  Future<void> reauthenticateWithFacebook() =>
      AuthService._reauthenticateWithFacebook(user);

  @override
  Future<AccountOperationResult> requestAccountDeletion(
    AccountDeletionRequest request,
  ) {
    if (user.isAnonymous) {
      final expectedSession = sessions.current;
      if (expectedSession == null || expectedSession.uid != user.uid) {
        throw const AccountOperationFailure(
          AccountOperationFailureCode.blocked,
          retryable: false,
        );
      }
      return anonymousSource.requestAnonymousAccountDeletion(
        expectedSession: expectedSession,
        request: request,
      );
    }
    return client.requestAccountDeletion(request);
  }

  @override
  Future<void> writeDeletionJournal(AccountDeletionJournal journal) {
    return journalStore.write(journal);
  }

  @override
  Future<void> clearPendingDeletionJournal() {
    return journalStore.clearPending();
  }

  @override
  Future<void> deleteFirebaseUser() async {
    try {
      await user.delete();
    } catch (error) {
      AccountFailureDiagnostics.log('deletion.deleteUser', error);
    }
  }
}

class _SharedPreferencesAccountDeletionJournalStore
    implements AccountDeletionJournalStore {
  const _SharedPreferencesAccountDeletionJournalStore([
    this.key = AuthService.accountDeletionCheckpointPreferenceKey,
  ]);

  final String key;

  @override
  Future<void> clearCompleted(String operationId) async {
    final current = await read();
    if (current?.operation?.phase != AccountOperationPhase.completed ||
        current?.operationId != operationId) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    final preferences = await SharedPreferences.getInstance();
    final removed = await preferences.remove(key);
    if (!removed && preferences.containsKey(key)) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.unavailable,
        retryable: true,
      );
    }
  }

  @override
  Future<void> clearPending() async {
    final current = await read();
    if (current?.operation != null) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    final preferences = await SharedPreferences.getInstance();
    final removed = await preferences.remove(key);
    if (!removed && preferences.containsKey(key)) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.unavailable,
        retryable: true,
      );
    }
  }

  @override
  Future<AccountDeletionJournal?> read() async {
    final encoded = (await SharedPreferences.getInstance()).getString(key);
    if (encoded == null || encoded.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! Map) {
        throw const FormatException();
      }
      return AccountDeletionJournal.fromJson(
        decoded.map((key, value) => MapEntry(key.toString(), value)),
      );
    } catch (_) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.invalidResponse,
        retryable: false,
      );
    }
  }

  @override
  Future<void> write(AccountDeletionJournal journal) async {
    final preferences = await SharedPreferences.getInstance();
    final wrote = await preferences.setString(
      key,
      jsonEncode(journal.toJson()),
    );
    if (!wrote) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.unavailable,
        retryable: true,
      );
    }
  }
}

abstract interface class UserDataDeletionStore {
  Future<void> deleteSubcollection(String name);
  Future<void> removeUserFields(Set<String> fields);
}

class UserDataDeletionCoordinator {
  const UserDataDeletionCoordinator(this.store);

  final UserDataDeletionStore store;

  static const Set<String> operationalFields = {
    'gyeIds',
    'blockedUids',
    'fcmTokens',
  };

  static const Set<String> backupFields = {
    'vok',
    'chosung',
    'wordle',
    'grammar',
    'app',
    'progress',
    'srs_json',
    'custom_packs_json',
    'bookshelf_json',
    'updated_at',
  };

  static const List<String> backupSubcollections = [
    'packs',
    'quests',
    'bookshelf',
    'custom_packs',
    'custom_words',
    'sync_generations',
    'sync_metadata',
  ];

  Future<void> deleteCloudBackup() async {
    for (final collectionName in backupSubcollections) {
      await store.deleteSubcollection(collectionName);
    }
    await store.removeUserFields(backupFields);
  }
}

/// Production [AccountSwitchIdentity]: the ONE primary `FirebaseAuth`
/// instance, never an isolated/secondary app.
class _FirebaseAccountSwitchIdentity implements AccountSwitchIdentity {
  const _FirebaseAccountSwitchIdentity();

  @override
  String? get currentUid => AuthService.current?.uid;

  @override
  bool get currentIsAnonymous => AuthService.current?.isAnonymous ?? false;

  @override
  Future<String> signInWithCredential(AuthCredential credential) async {
    final auth = AuthService._auth;
    if (auth == null) {
      throw const AccountLinkUnavailable();
    }
    final user = (await auth.signInWithCredential(credential)).user;
    if (user == null) {
      throw const AccountLinkUnavailable();
    }
    return user.uid;
  }
}

typedef LegacyReplacementJournalPresence = Future<bool> Function();
typedef LegacyReplacementJournalDiscard = Future<void> Function();
typedef AccountSwitchJournalReader = Future<AccountSwitchJournal?> Function();
typedef DeletionJournalReader = Future<AccountDeletionJournal?> Function();
typedef DeletionStatusReceiptReader =
    Future<AccountDeletionStatusReceipt?> Function();
typedef DeletionJournalDiscard = Future<void> Function();
typedef CloudBackupDeletionJournalReader =
    Future<CloudBackupDeletionJournal?> Function();

class AccountStartupJournalResolver {
  const AccountStartupJournalResolver({
    required this.sessions,
    required this.hasLegacyReplacementJournal,
    required this.discardLegacyReplacement,
    required this.readSwitch,
    required this.readDeletion,
    this.readDeletionStatusReceipt,
    this.discardDeletion,
    this.readFeedbackActivation,
    this.readCloudBackupDeletion,
  });

  final CloudWriteSessionController sessions;
  final LegacyReplacementJournalPresence hasLegacyReplacementJournal;
  final LegacyReplacementJournalDiscard discardLegacyReplacement;
  final AccountSwitchJournalReader readSwitch;
  final DeletionJournalReader readDeletion;
  final DeletionStatusReceiptReader? readDeletionStatusReceipt;

  /// Unconditionally removes the deletion journal key, regardless of its
  /// content. Used only for shapes this resolver has already decided must
  /// never lock account actions again: a request that never reached the
  /// server, or a legacy (pre-completion) journal this device moved on from.
  final DeletionJournalDiscard? discardDeletion;
  final DeletionJournalReader? readFeedbackActivation;
  final CloudBackupDeletionJournalReader? readCloudBackupDeletion;

  Future<AccountStartupRestoration> restore(String? liveUid) async {
    final normalizedUid = liveUid?.trim();
    try {
      // A legacy server-replacement journal (pre-T4b) can never lock linking
      // or deletion again: any content at that key — even unparseable — is
      // discarded immediately and startup continues as if it were absent.
      if (await hasLegacyReplacementJournal()) {
        await discardLegacyReplacement();
        AccountFailureDiagnostics.log(
          'startup.legacyReplacementJournalDiscarded',
          null,
        );
      }
      final switchJournal = await readSwitch();
      final deletion = await readDeletion();
      final deletionReceipt = deletion == null
          ? null
          : await readDeletionStatusReceipt?.call();
      final feedbackActivation = await readFeedbackActivation?.call();
      final cloudBackupDeletion = await readCloudBackupDeletion?.call();
      deletion?.toJson();
      feedbackActivation?.toJson();
      cloudBackupDeletion?.toJson();
      final journalCount = <Object?>[
        switchJournal,
        deletion ?? feedbackActivation,
        cloudBackupDeletion,
      ].where((journal) => journal != null).length;
      if (journalCount > 1) {
        return const AccountStartupRestoration.blocked();
      }
      if (switchJournal != null) {
        return const AccountStartupRestoration.switchPending();
      }
      if (feedbackActivation != null) {
        if (feedbackActivation.operation?.phase !=
                AccountOperationPhase.completed ||
            feedbackActivation.operationId == null ||
            (deletion != null &&
                jsonEncode(deletion.toJson()) !=
                    jsonEncode(feedbackActivation.toJson()))) {
          return const AccountStartupRestoration.blocked();
        }
        return const AccountStartupRestoration.feedbackActivationPending();
      }
      if (deletion != null) {
        return await _restoreDeletion(deletion, normalizedUid, deletionReceipt);
      }
      if (cloudBackupDeletion != null) {
        return _restoreCloudBackupDeletion(cloudBackupDeletion, normalizedUid);
      }
      return const AccountStartupRestoration.none();
    } catch (_) {
      return const AccountStartupRestoration.blocked();
    }
  }

  /// No deletion journal shape returned here fences startup forever — a
  /// journal with no server-confirmed operation, or one this device has
  /// already moved past, is discarded outright rather than blocking.
  Future<AccountStartupRestoration> _restoreDeletion(
    AccountDeletionJournal journal,
    String? liveUid,
    AccountDeletionStatusReceipt? receipt,
  ) async {
    if (journal.operation == null) {
      // The request never reached the server — nothing durable to resume.
      await _discardDeletion();
      return const AccountStartupRestoration.none();
    }
    if (journal.operation?.phase == AccountOperationPhase.completed) {
      // Irreversibly accepted and the Auth identity already removed from
      // this device. A receipt still pending means only silent background
      // verification is left to do; without one, local cleanup owns the
      // rest and startup stays fenced for an explicit retry.
      return receipt == null
          ? const AccountStartupRestoration.localCleanupPending()
          : const AccountStartupRestoration.deletionReceiptPending();
    }
    if (liveUid == journal.session.uid) {
      if (!_resumeExact(journal.session, liveUid!)) {
        return const AccountStartupRestoration.blocked();
      }
      return AccountStartupRestoration.deletion(journal.session);
    }
    // This device already moved on from a legacy (pre-completion) journal.
    // Discard it — keeping the receipt, if any, for silent verification —
    // rather than letting a stale record lock account actions.
    await _discardDeletion();
    return receipt == null
        ? const AccountStartupRestoration.none()
        : const AccountStartupRestoration.deletionReceiptPending();
  }

  Future<void> _discardDeletion() async {
    try {
      await discardDeletion?.call();
    } catch (error, stackTrace) {
      // Best-effort — a failed discard must never fence a deletion journal.
      unawaited(
        DiagnosticsService.reportSwallowed(
          'auth_service.discard_deletion',
          error,
          stackTrace,
        ),
      );
    }
  }

  AccountStartupRestoration _restoreCloudBackupDeletion(
    CloudBackupDeletionJournal journal,
    String? liveUid,
  ) {
    if (liveUid == null ||
        liveUid != journal.session.uid ||
        !_resumeExact(journal.session, liveUid)) {
      return const AccountStartupRestoration.blocked();
    }
    return AccountStartupRestoration.cloudBackupDeletion(journal.session);
  }

  bool _resumeExact(CloudWriteSession session, String expectedUid) {
    final current = sessions.current;
    if (current == session) return true;
    if (current != null) return false;
    try {
      sessions.resume(session, expectedUid: expectedUid);
      return true;
    } on StateError {
      return false;
    }
  }
}

/// Hybrid-Auth — **immer** anonym eingeloggt. Optional kann der
/// User mit Google verlinken, um Cloud-Backup zu aktivieren.
///
/// **Web-Sicherheit**: Firebase ist auf Web fragil (JS-Interop) — wenn keine
/// Firebase-Config vorliegt, wirft `FirebaseAuth.instance` eine
/// `FirebaseException`, die als JS-`TypeError` durchschlägt und z.B. die
/// Settings-Seite rot crashen lässt. Daher fangen **alle Lese-Getter**
/// Ausnahmen ab und liefern sichere Defaults; Aktions-Methoden brechen
/// sauber ab, wenn Firebase nicht verfügbar ist. Auf Android (mit
/// google-services.json) greifen die Guards nie — normales Verhalten.
class AuthService {
  static const accountDeletionCheckpointPreferenceKey =
      Storage.accountDeletionCheckpointPreferenceKey;
  static const accountDeletionFeedbackActivationCheckpointPreferenceKey =
      Storage.accountDeletionFeedbackActivationCheckpointPreferenceKey;
  static const AccountDeletionJournalStore _accountDeletionJournalStore =
      _SharedPreferencesAccountDeletionJournalStore();
  static final AccountDeletionStatusReceiptStore
  _accountDeletionStatusReceiptStore = AccountDeletionStatusReceiptStore();
  static const AccountDeletionJournalStore
  _accountDeletionFeedbackActivationJournalStore =
      _SharedPreferencesAccountDeletionJournalStore(
        accountDeletionFeedbackActivationCheckpointPreferenceKey,
      );
  static const CloudBackupDeletionJournalStore
  _cloudBackupDeletionJournalStore =
      SharedPreferencesCloudBackupDeletionJournalStore();

  static String canonicalizeCompletedDeletionCheckpoint(String encoded) =>
      AccountDeletionJournal.canonicalizeCompleted(encoded);

  static final PushOwnershipTransitionCoordinator _pushOwnershipTransitions =
      PushOwnershipTransitionCoordinator(
        push: pushService,
        notificationsEnabled: () => Storage.notificationsEnabled,
        sessions: cloudWriteSessionController,
      );

  /// Firebase-Auth-Instanz — `null`, wenn Firebase nicht initialisiert
  /// (z.B. Web ohne Config). Wirft nie.
  static FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  static FirebaseAnonymousSourceAuthFreshness _anonymousSourceAuthFreshness() {
    return FirebaseAnonymousSourceAuthFreshness(
      sessions: cloudWriteSessionController,
      currentIdentity: () {
        final user = current;
        return (uid: user?.uid, isAnonymous: user?.isAnonymous ?? false);
      },
      refreshIdToken:
          ({required String expectedUid, required bool forceRefresh}) async {
            final user = current;
            if (user == null || user.uid != expectedUid || !user.isAnonymous) {
              throw const AccountOperationFailure(
                AccountOperationFailureCode.authenticationRequired,
                retryable: false,
              );
            }
            if ((await user.getIdToken(forceRefresh))?.isEmpty ?? true) {
              throw const AccountOperationFailure(
                AccountOperationFailureCode.authenticationRequired,
                retryable: false,
              );
            }
          },
    );
  }

  static FreshAnonymousAccountOperationGateway _anonymousSourceOperationGateway(
    AccountOperationGateway gateway,
  ) {
    return FreshAnonymousAccountOperationGateway(
      gateway: gateway,
      freshness: _anonymousSourceAuthFreshness(),
    );
  }

  /// Aktueller User — null-safe, wirft nie (Web-Crash-Schutz).
  static User? get current {
    try {
      return _auth?.currentUser;
    } catch (_) {
      return null;
    }
  }

  static bool get isSignedIn => current != null;
  static bool get isAnonymous => current?.isAnonymous ?? true;

  static AuthProviderState get providerState {
    try {
      return AuthProviderState.fromProviderIds(
        current?.providerData.map((provider) => provider.providerId) ??
            const <String>[],
      );
    } catch (_) {
      return const AuthProviderState(
        isGoogleLinked: false,
        isAppleLinked: false,
      );
    }
  }

  static bool get isGoogleLinked => providerState.isGoogleLinked;
  static bool get isAppleLinked => providerState.isAppleLinked;
  static bool get isFacebookLinked => providerState.isFacebookLinked;
  static bool get isDurableLinked => providerState.isDurable;

  /// UID eligible for learning-progress backup, or `null` for anonymous-only
  /// and unavailable identities.
  static String? get cloudBackupUid {
    try {
      final user = current;
      return CloudBackupAccessPolicy.uidFor(
        uid: user?.uid,
        providerIds:
            user?.providerData.map((provider) => provider.providerId) ??
            const <String>[],
      );
    } catch (_) {
      return null;
    }
  }

  /// Android opens Apple's browser consent flow. Missing release metadata is
  /// reported on selection, rather than hiding the user's only sign-in method.
  static bool get appleSignInAvailable {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  static String? get displayName => current?.displayName ?? current?.email;
  static String? get photoUrl => current?.photoURL;
  static AuthAccountSnapshot get accountSnapshot => AuthAccountSnapshot(
    providers: providerState,
    uid: current?.uid,
    isAnonymous: isAnonymous,
    displayName: displayName,
    photoUrl: photoUrl,
  );

  /// In `main()` aufrufen — sorgt dafür, dass IMMER ein User existiert.
  /// Bricht still ab, wenn Firebase nicht verfügbar ist (Web ohne Config).
  static Future<void> ensureSignedIn() async {
    final auth = _auth;
    if (auth == null) {
      return;
    }
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
  }

  /// Linking is only valid on the current anonymous Firebase session.
  ///
  /// A missing user used to fall through to
  /// [DurableAccountTransitionNotSupported] ("blocked"), so a cold start
  /// without `ensureSignedIn` looked like a dead button.
  @visibleForTesting
  static void ensureAnonymousLinkSession({
    required bool hasUser,
    required bool isAnonymous,
  }) {
    if (!hasUser) {
      throw const AccountLinkUnavailable();
    }
    if (!isAnonymous) {
      throw const DurableAccountTransitionNotSupported();
    }
  }

  static void synchronizeReadyCloudWriteSession(String uid) {
    CloudWriteSessionSynchronizer(
      cloudWriteSessionController,
    ).synchronizeReady(uid);
  }

  static const FirstDurableLinkBackfillJournalStore
  _firstDurableLinkBackfillJournalStore =
      SharedPreferencesFirstDurableLinkBackfillJournalStore();

  static final FirstDurableLinkBackfill _firstDurableLinkBackfill =
      FirstDurableLinkBackfill(
        sessions: cloudWriteSessionController,
        currentUid: () => cloudBackupUid,
        hasBlockingAccountJournal: _hasAnyOtherDurableAccountJournal,
        journalStore: _firstDurableLinkBackfillJournalStore,
        uploadBookshelf: (session, {required operationId}) =>
            BookshelfService.uploadLocalGenerationForFirstDurableLink(
              session: session,
              sessions: cloudWriteSessionController,
              operationId: operationId,
            ),
        uploadPackProgress: (session, {required operationId}) =>
            PackProgressService.uploadLocalProgressForFirstDurableLink(
              session: session,
              sessions: cloudWriteSessionController,
            ),
      );

  static final FirstDurableLinkActivation _firstDurableLinkActivation =
      FirstDurableLinkActivation(
        sessions: cloudWriteSessionController,
        backfill: _firstDurableLinkBackfill,
      );

  // The first-durable-link backfill runs inside the already-admitted link
  // lane, so it must not re-block on the cloud-backup-deletion journal that
  // lane now tolerates — that journal only cleans up server data and never
  // locks the account UI as a whole.
  static Future<bool> _hasAnyOtherDurableAccountJournal() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      return preferences.containsKey(AccountSwitchJournal.storageKey) ||
          preferences.containsKey(accountDeletionCheckpointPreferenceKey) ||
          preferences.containsKey(
            accountDeletionFeedbackActivationCheckpointPreferenceKey,
          );
    } catch (error, stackTrace) {
      // Fail-closed on purpose: an unreadable check must not let a second
      // durable journal go unblocked.
      unawaited(
        DiagnosticsService.reportSwallowed(
          'auth_service.has_other_durable_account_journal',
          error,
          stackTrace,
        ),
      );
      return true;
    }
  }

  static Future<User?> _activateSignedInUser(
    User? user, {
    required String sourceUid,
  }) async {
    final uid = user?.uid;
    if (uid != null) {
      synchronizeReadyCloudWriteSession(uid);
      await _firstDurableLinkActivation.activate(
        sourceUid: sourceUid,
        linkedUid: uid,
        linkedIsAnonymous: user!.isAnonymous,
      );
    }
    return user;
  }

  /// Resumes only a receipt owned by the current durable Firebase account.
  ///
  /// Startup enters the shared account admission lane before calling this.
  /// The initial link path already owns that lane, so it calls the backfill
  /// core directly through [_firstDurableLinkActivation] instead.
  static Future<void> resumePendingFirstDurableLinkBackfill() async {
    final expectedUid = cloudBackupUid;
    if (expectedUid == null) return;
    await runDurableAccountAdmission<CloudWriteResult>(
      onAdmitted: () async {
        if (cloudBackupUid != expectedUid) return CloudWriteResult.stale;
        return _firstDurableLinkBackfill.resume(expectedUid: expectedUid);
      },
      onBlocked: () async => CloudWriteResult.blocked,
    );
  }

  /// Restores durable fencing only after [expectedUid] has been obtained from
  /// the live Firebase Auth user. Journal metadata never supplies that value.
  static Future<CloudWriteSession?> restoreCloudWriteSession(
    String expectedUid,
  ) async {
    final liveUid = current?.uid;
    if (liveUid == null || liveUid != expectedUid) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.permissionDenied,
        retryable: false,
      );
    }
    final journal = await _accountDeletionJournalStore.read();
    if (journal == null) {
      return null;
    }
    final currentSession = cloudWriteSessionController.current;
    if (currentSession == journal.session) {
      return currentSession;
    }
    if (currentSession != null) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    return cloudWriteSessionController.resume(
      journal.session,
      expectedUid: expectedUid,
    );
  }

  static Future<AccountStartupRestoration> restorePendingAccountState(
    String? liveUid,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    return AccountStartupJournalResolver(
      sessions: cloudWriteSessionController,
      hasLegacyReplacementJournal: () async {
        await preferences.reload();
        return preferences.containsKey(AccountTransitionJournal.storageKey);
      },
      discardLegacyReplacement: () async {
        await preferences.remove(AccountTransitionJournal.storageKey);
      },
      readSwitch: SharedPreferencesAccountSwitchJournalStore(preferences).read,
      readDeletion: _accountDeletionJournalStore.read,
      readDeletionStatusReceipt: _accountDeletionStatusReceiptStore.read,
      discardDeletion: () async {
        await preferences.remove(accountDeletionCheckpointPreferenceKey);
      },
      readFeedbackActivation:
          _accountDeletionFeedbackActivationJournalStore.read,
      readCloudBackupDeletion: _cloudBackupDeletionJournalStore.read,
    ).restore(liveUid);
  }

  /// Anonymen User mit Google-Account verlinken.
  /// Existing-account collisions preserve the primary anonymous session and
  /// require explicit confirmation through [switchToExistingAccount].
  static Future<User?> linkWithGoogle() {
    if (isDurableLinked) {
      return _linkAdditionalProvider(AccountLinkProvider.google);
    }
    return _runDurableIdentityMutation(() async {
      final auth = _auth;
      // ⚠️ Firebase 미초기화는 **사용자 취소가 아니다**. 예전에는 둘 다 null 을
      // 반환해 UI 가 조용히 취소로 처리했고, 사용자에겐 반응 없는 버튼만 남았다.
      if (auth == null) {
        throw const AccountLinkUnavailable();
      }

      await ensureSignedIn();
      final user = auth.currentUser;
      ensureAnonymousLinkSession(
        hasUser: user != null,
        isAnonymous: user?.isAnonymous ?? false,
      );
      if (user == null) {
        throw const AccountLinkUnavailable();
      }

      final googleUser = await GoogleOAuthClient.signIn();
      // 여기 null 은 진짜 사용자 취소다 (계정 선택 시트를 닫음).
      if (googleUser == null) return null;
      final credential = GoogleOAuthClient.credentialFromAuthentication(
        await googleUser.authentication,
      );

      final sourceUid = user.uid;
      final attempt = await attemptAnonymousCredentialLink<User?>(
        provider: AccountLinkProvider.google,
        sourceUid: sourceUid,
        currentUid: () => auth.currentUser?.uid,
        linkCredential: () async {
          final result = await user.linkWithCredential(credential);
          return result.user;
        },
        credential: credential,
      );
      if (attempt is ExistingAccountLinkConflict) {
        throw attempt;
      }
      return _activateSignedInUser(
        (attempt as AnonymousCredentialLinked<User?>).value,
        sourceUid: sourceUid,
      );
    });
  }

  /// Anonymen User mit Apple-Account verlinken (iOS — App-Store-Pflicht 4.8).
  /// Existing-account collisions never activate the target implicitly.
  static Future<User?> linkWithApple() {
    if (isDurableLinked) {
      return _linkAdditionalProvider(AccountLinkProvider.apple);
    }
    return _runDurableIdentityMutation(() async {
      final auth = _auth;
      // Google 과 같은 이유 — 시스템 불가와 사용자 취소를 구분한다.
      if (auth == null) {
        throw const AccountLinkUnavailable();
      }

      await ensureSignedIn();
      final user = auth.currentUser;
      ensureAnonymousLinkSession(
        hasUser: user != null,
        isAnonymous: user?.isAnonymous ?? false,
      );
      if (user == null) {
        throw const AccountLinkUnavailable();
      }

      final rawNonce = _generateNonce();
      final appleCredential = await _requestAppleIdCredential(
        nonce: _sha256(rawNonce),
        includeFullName: true,
        cancelReturnsNull: true,
      );
      if (appleCredential == null) {
        return null;
      }
      final credential = OAuthProvider(
        'apple.com',
      ).credential(idToken: appleCredential.identityToken, rawNonce: rawNonce);

      final sourceUid = user.uid;
      final attempt = await attemptAnonymousCredentialLink<User?>(
        provider: AccountLinkProvider.apple,
        sourceUid: sourceUid,
        currentUid: () => auth.currentUser?.uid,
        linkCredential: () async {
          final result = await user.linkWithCredential(credential);
          return result.user;
        },
        credential: credential,
      );
      if (attempt is ExistingAccountLinkConflict) {
        throw attempt;
      }
      final linked = (attempt as AnonymousCredentialLinked<User?>).value;
      await _maybeSetAppleName(linked, appleCredential);
      return _activateSignedInUser(linked, sourceUid: sourceUid);
    });
  }

  static Future<User?> linkWithFacebook() async {
    try {
      if (isDurableLinked) {
        return await _linkAdditionalProvider(AccountLinkProvider.facebook);
      }
      return await _runDurableIdentityMutation(() async {
        final auth = _auth;
        if (auth == null) throw const AccountLinkUnavailable();
        await ensureSignedIn();
        final user = auth.currentUser;
        ensureAnonymousLinkSession(
          hasUser: user != null,
          isAnonymous: user?.isAnonymous ?? false,
        );
        if (user == null) throw const AccountLinkUnavailable();
        final sourceUid = user.uid;
        final credential = kIsWeb ? null : await _facebookNativeCredential(fresh: true);
        if (!kIsWeb && credential == null) return null;
        final attempt = await attemptAnonymousCredentialLink<User?>(
          provider: AccountLinkProvider.facebook,
          sourceUid: sourceUid,
          currentUid: () => auth.currentUser?.uid,
          credential: credential,
          linkCredential: () async {
            final result = kIsWeb
                ? await user.linkWithPopup(FacebookAuthProvider())
                : await user.linkWithCredential(credential!);
            if (result.user?.uid != sourceUid) {
              throw const AccountLinkSafetyFailure();
            }
            return result.user;
          },
        );
        if (attempt is ExistingAccountLinkConflict) throw attempt;
        return _activateSignedInUser(
          (attempt as AnonymousCredentialLinked<User?>).value,
          sourceUid: sourceUid,
        );
      });
    } on FirebaseAuthException catch (error) {
      if (const {
        'popup-closed-by-user',
        'cancelled-popup-request',
        'target-verification-cancelled',
      }.contains(error.code)) {
        return null;
      }
      rethrow;
    }
  }

  static Future<AuthCredential?> _facebookNativeCredential({
    bool fresh = false,
  }) {
    final nonce = _generateNonce();
    return FacebookOAuthClient.nativeCredential(
      rawNonce: nonce,
      nonceHash: _sha256(nonce),
      fresh: fresh,
    );
  }

  static Future<void> _reauthenticateWithFacebook(User user) async {
    if (kIsWeb) {
      await user.reauthenticateWithPopup(FacebookOAuthClient.webProvider);
      return;
    }
    final credential = await _facebookNativeCredential(fresh: true);
    if (credential == null) {
      throw FirebaseAuthException(code: 'reauth-cancelled');
    }
    await user.reauthenticateWithCredential(credential);
  }

  static Future<User?> _linkAdditionalProvider(AccountLinkProvider provider) {
    final user = current;
    final session = cloudWriteSessionController.current;
    if (user == null) {
      throw const AccountLinkUnavailable();
    }
    return _runDurableIdentityMutation(() async {
      if (current?.uid != user.uid ||
          user.isAnonymous ||
          session == null ||
          cloudWriteSessionController.current != session) {
        throw const AccountLinkSafetyFailure();
      }
      final outcome = await linkAdditionalDurableProvider<AuthCredential>(
        provider: provider,
        sourceUid: user.uid,
        sessions: cloudWriteSessionController,
        currentUid: () => current?.uid,
        currentProviderIds: () =>
            current?.providerData.map((p) => p.providerId) ?? const [],
        acquireCredential: (provider, assertCurrent) =>
            _acquireFreshProviderCredential(
              provider,
              assertCurrent: assertCurrent,
            ),
        reauthenticate: (credential) async {
          await user.reauthenticateWithCredential(credential);
        },
        linkCredential: (credential) async =>
            (await user.linkWithCredential(credential)).user?.uid,
        reauthenticateFacebookPopup: kIsWeb
            ? () => _reauthenticateWithFacebook(user)
            : null,
        linkFacebookPopup: kIsWeb
            ? () async =>
                  (await user.linkWithPopup(FacebookAuthProvider())).user?.uid
            : null,
        reload: user.reload,
      );
      if (current?.uid != user.uid ||
          cloudWriteSessionController.current != session) {
        throw const AccountLinkSafetyFailure();
      }
      if (outcome == DurableProviderLinkOutcome.collision) {
        throw const DurableProviderLinkCollision();
      }
      return current;
    });
  }

  /// Signs the primary Firebase Auth instance into the existing durable
  /// account [conflict] collided with, then merges this device's local
  /// progress into that account. Replaces the old server-owned "replacement"
  /// flow: the standard Firebase `signInWithCredential` pattern, run entirely
  /// client-side inside the durable admission lane.
  static Future<AccountSwitchResult> switchToExistingAccount(
    ExistingAccountLinkConflict conflict, {
    required Map<String, PackCatalogEntry> catalog,
    required CourseMasteryReconciliationMerger courseMasteryMerger,
  }) {
    return _runDurableIdentityMutation(() async {
      final credential = conflict.credential;
      if (credential == null) {
        throw const AccountLinkSafetyFailure();
      }
      final preferences = await SharedPreferences.getInstance();
      return _accountSwitchCoordinator(
        preferences,
        courseMasteryMerger: courseMasteryMerger,
      ).switchToExisting(
        provider: conflict.provider,
        credential: credential,
        sourceUid: current?.uid ?? '',
        catalog: catalog,
      );
    });
  }

  /// Resumes a durable account-switch journal left by a crash between the
  /// primary sign-in and the reconciliation merge.
  static Future<AccountSwitchResult> resumePendingAccountSwitch({
    required Map<String, PackCatalogEntry> catalog,
    required CourseMasteryReconciliationMerger courseMasteryMerger,
  }) {
    return runDurableAccountAdmission<AccountSwitchResult>(
      allowAccountSwitchJournal: true,
      allowCloudBackupDeletionJournal: true,
      onAdmitted: () async {
        final preferences = await SharedPreferences.getInstance();
        await preferences.reload();
        if (preferences.containsKey(AccountSwitchJournal.storageKey)) {
          await PackCompletionStorage.retire();
        }
        return _accountSwitchCoordinator(
          preferences,
          courseMasteryMerger: courseMasteryMerger,
        ).resume(liveUid: current?.uid, catalog: catalog);
      },
      onBlocked: () async =>
          const AccountSwitchResult(AccountSwitchStatus.failed),
    );
  }

  static AccountSwitchCoordinator _accountSwitchCoordinator(
    SharedPreferences preferences, {
    required CourseMasteryReconciliationMerger courseMasteryMerger,
    ({
      Map<String, PackCatalogEntry> catalog,
      CourseMasteryService course,
      String fingerprint,
    })?
    resolution,
  }) {
    final switchMarkers = SharedPreferencesAccountSwitchJournalStore(
      preferences,
      preserveMalformed: resolution != null,
    );
    return AccountSwitchCoordinator(
      sessions: cloudWriteSessionController,
      identity: const _FirebaseAccountSwitchIdentity(),
      journalStore: switchMarkers,
      isSwitchMarkerCurrent: switchMarkers.isCurrent,
      resolutionCatalog: resolution?.catalog ?? const {},
      readCommitEvidence: resolution == null
          ? null
          : ({required operationId}) async {
              final session = cloudWriteSessionController.current;
              final uid = current?.uid;
              if (session == null ||
                  uid == null ||
                  session.uid != uid ||
                  current?.isAnonymous != false) {
                return AccountSwitchCommitEvidence.unavailable;
              }
              return FirebaseAccountReconciliationAdapter(
                uid: uid,
                session: session,
                sessions: cloudWriteSessionController,
                remote: FirebaseAccountReconciliationRemote.firestore(
                  firestore: FirebaseFirestore.instance,
                  fenceUid: uid,
                ),
              ).readResolutionCommitEvidence(operationId: operationId);
            },
      readResolutionInputs: resolution == null
          ? null
          : () async {
              final session = cloudWriteSessionController.current;
              final uid = current?.uid;
              if (session == null || uid == null || session.uid != uid) {
                throw const AccountLinkSafetyFailure();
              }
              final fresh = await _loadSwitchResolutionComposition();
              final local = await LocalAccountReconciliationStore.load(
                readOnlyCourse: fresh.course,
              );
              final remote = await FirebaseAccountReconciliationAdapter(
                uid: uid,
                session: session,
                sessions: cloudWriteSessionController,
                remote: FirebaseAccountReconciliationRemote.firestore(
                  firestore: FirebaseFirestore.instance,
                  fenceUid: uid,
                ),
              ).readRemote();
              if (!remote.isPresent || remote.value == null) {
                throw const FormatException(
                  'Resolution requires valid cloud history.',
                );
              }
              final after = await LocalAccountReconciliationStore.load(
                readOnlyCourse: fresh.course,
              );
              if (local != after ||
                  local.localCourseMasteryGeneration !=
                      after.localCourseMasteryGeneration ||
                  local.localCustomPackGeneration !=
                      after.localCustomPackGeneration ||
                  local.localSrsGeneration != after.localSrsGeneration ||
                  local.localIlDuWorldGeneration !=
                      after.localIlDuWorldGeneration) {
                throw const AccountLinkSafetyFailure();
              }
              return AccountSwitchResolutionInputs(
                device: after,
                cloud: remote.value!,
                catalogFingerprint: fresh.fingerprint,
                remoteRevision: remote.revision,
              );
            },
      buildResolutionCandidate: resolution == null
          ? null
          : ({required inputs, required side}) {
              final selected = side == AccountSwitchResolutionSide.device
                  ? inputs.device.courseMastery?.placementLevel
                  : inputs.cloud.courseMastery?.placementLevel;
              if (selected == null) {
                return null;
              }
              return AccountReconciliationMerger.merge(
                local: inputs.device,
                remote: inputs.cloud,
                catalog: resolution.catalog,
                courseMasteryMerger: ({required local, required remote}) =>
                    resolution.course.mergeForConfirmedPlacement(
                      local: local ?? const CourseMasterySnapshot.empty(),
                      remote: remote ?? const CourseMasterySnapshot.empty(),
                      selectedPlacementLevel: selected,
                    ),
              ).merged;
            },
      reconciliationJournalStore:
          SharedPreferencesAccountTransitionJournalStore(
            preferences,
            storageKey: AccountSwitchJournal.reconciliationStorageKey,
          ),
      localPreflight: () async {
        await PackCompletionStorage.retire();
        await LocalAccountReconciliationStore.load();
      },
      ownershipTransition: ({required oldUid, required transition}) =>
          _pushOwnershipTransitions.run(oldUid: oldUid, transition: transition),
      rebindPush: () async {
        if (Storage.notificationsEnabled) {
          await pushService.bindCurrentUser();
        }
      },
      reconcile:
          ({
            required targetUid,
            required session,
            required operationId,
            required catalog,
          }) async {
            final lifetime = LocalDataLifetime.capture();
            final identityEpoch = cloudWriteSessionController.identityEpoch;
            final store = SharedPreferencesAccountTransitionJournalStore(
              preferences,
              storageKey: AccountSwitchJournal.reconciliationStorageKey,
            );
            final consent = (await store.read())?.switchResolutionConsent;
            if (consent != null &&
                preferences.containsKey(
                  CloudBackupDeletionJournal.storageKey,
                )) {
              return const AccountReconciliationResult(
                AccountReconciliationStatus.blocked,
              );
            }
            final composition = consent == null
                ? null
                : await _loadSwitchResolutionComposition();
            final adapter = FirebaseAccountReconciliationAdapter(
              uid: targetUid,
              fenceUid: targetUid,
              session: session,
              sessions: cloudWriteSessionController,
              remote: FirebaseAccountReconciliationRemote.firestore(
                firestore: FirebaseFirestore.instance,
                fenceUid: targetUid,
              ),
            );
            return adapter
                .coordinator(
                  journalStore: store,
                  courseMasteryMerger: consent == null
                      ? courseMasteryMerger
                      : ({
                          required local,
                          required remote,
                        }) => composition!.course.mergeForConfirmedPlacement(
                          local: local ?? const CourseMasterySnapshot.empty(),
                          remote: remote ?? const CourseMasterySnapshot.empty(),
                          selectedPlacementLevel:
                              consent.selectedPlacementLevel,
                        ),
                  resolutionCatalogFingerprint: composition?.fingerprint,
                  validateResolutionRemote: adapter.validateResolutionReceipt,
                  loadLocal: composition == null
                      ? null
                      : () => LocalAccountReconciliationStore.load(
                          readOnlyCourse: composition.course,
                        ),
                  writeLocal: consent == null
                      ? null
                      : (
                          snapshot, {
                          required session,
                          required sessions,
                        }) => LocalAccountReconciliationStore.write(
                          snapshot,
                          session: session,
                          sessions: sessions,
                          assertCurrentLocalSource: () {
                            lifetime.assertCurrent();
                            if (current?.uid != targetUid ||
                                current?.isAnonymous != false ||
                                cloudWriteSessionController.identityEpoch !=
                                    identityEpoch) {
                              throw const LocalReconciliationSessionConflict();
                            }
                            final fields =
                                CloudSync.captureReconciliationFields();
                            final wallet = preferences.getString(
                              Storage.yeopjeonWalletPreferenceKey,
                            );
                            if (wallet != null) {
                              fields['yeopjeon_wallet_json'] = wallet;
                            }
                            if (!consent.acceptsLocalFields(fields)) {
                              throw const LocalReconciliationGenerationConflict();
                            }
                          },
                        ),
                )
                .reconcile(
                  session: session,
                  operationId: operationId,
                  catalog: catalog,
                );
          },
      activateBackfill: (uid) async {
        await _firstDurableLinkActivation.activate(
          sourceUid: uid,
          linkedUid: uid,
          linkedIsAnonymous: false,
        );
      },
      clearReconciliationJournal: () async {
        await preferences.remove(AccountSwitchJournal.reconciliationStorageKey);
      },
    );
  }

  static AccountSwitchCoordinator? _switchResolutionOwner;

  static Future<
    ({
      Map<String, PackCatalogEntry> catalog,
      CourseMasteryService course,
      String fingerprint,
    })
  >
  _loadSwitchResolutionComposition() async {
    final curriculum = await CurriculumCatalog.load();
    final packs = await VocabPackService.loadAll();
    final catalog = <String, PackCatalogEntry>{
      for (final pack in packs)
        pack.id: PackCatalogEntry(
          packId: pack.id,
          level: pack.level,
          wordsTotal: pack.total,
        ),
    };
    final fingerprint = AccountSwitchResolutionFingerprint.hash({
      'generation': curriculum.scenarioCorpusGeneration,
      'units': curriculum.courseUnits.map((e) => e.toJson()).toList(),
      'concepts': curriculum.concepts.map((e) => e.toJson()).toList(),
      'forms': curriculum.surfaceForms.map((e) => e.toJson()).toList(),
      'families': curriculum.formFamilies.map((e) => e.toJson()).toList(),
      'contexts': curriculum.scenarioContexts.map((e) => e.toJson()).toList(),
      'links': curriculum.contentLinks.map((e) => e.toJson()).toList(),
      'packs': {
        for (final pack in packs) pack.id: [pack.level, pack.total],
      },
    });
    return (
      catalog: catalog,
      course: CourseMasteryService(curriculum),
      fingerprint: fingerprint,
    );
  }

  /// Null means an unresolved marker belongs to unknown or different authority.
  static Future<bool?> pendingSwitchResolutionNeeded() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    if (!preferences.containsKey(AccountSwitchJournal.storageKey)) {
      return false;
    }
    return runDurableAccountAdmission<bool?>(
      allowAccountSwitchJournal: true,
      onBlocked: () async => null,
      onAdmitted: () async {
        try {
          final marker = await SharedPreferencesAccountSwitchJournalStore(
            preferences,
            preserveMalformed: true,
          ).read();
          final user = current;
          final session = cloudWriteSessionController.current;
          return marker != null &&
                  user != null &&
                  !user.isAnonymous &&
                  marker.targetUid == user.uid &&
                  session?.uid == user.uid &&
                  session?.mode == CloudWriteMode.reconciling
              ? true
              : null;
        } catch (_) {
          return null;
        }
      },
    );
  }

  static Future<AccountSwitchResolutionPreviewResult>
  previewPendingSwitchResolution() async {
    _switchResolutionOwner = null;
    return runDurableAccountAdmission<AccountSwitchResolutionPreviewResult>(
      allowAccountSwitchJournal: true,
      onBlocked: () async => const AccountSwitchResolutionPreviewResult(
        AccountSwitchResolutionPreviewStatus.blocked,
      ),
      onAdmitted: () async {
        try {
          final composition = await _loadSwitchResolutionComposition();
          final owner = _accountSwitchCoordinator(
            await SharedPreferences.getInstance(),
            courseMasteryMerger: composition.course.mergeForReconciliation,
            resolution: composition,
          );
          final result = await owner.previewPendingSwitchResolution();
          if (result.status == AccountSwitchResolutionPreviewStatus.ready) {
            _switchResolutionOwner = owner;
          }
          return result;
        } catch (_) {
          return const AccountSwitchResolutionPreviewResult(
            AccountSwitchResolutionPreviewStatus.unavailable,
          );
        }
      },
    );
  }

  static Future<AccountSwitchResolutionOutcome> confirmPendingSwitchResolution({
    required AccountSwitchResolutionPreview preview,
    required AccountSwitchResolutionSide side,
  }) {
    final owner = _switchResolutionOwner;
    return runDurableAccountAdmission<AccountSwitchResolutionOutcome>(
      allowAccountSwitchJournal: true,
      onBlocked: () async => AccountSwitchResolutionOutcome.blocked,
      onAdmitted: () async => owner == null
          ? AccountSwitchResolutionOutcome.stale
          : owner.confirmPendingSwitchResolution(preview: preview, side: side),
    );
  }

  static Future<AccountSwitchResolutionOutcome>
  resumePendingSwitchResolution() async {
    try {
      final composition = await _loadSwitchResolutionComposition();
      return await runDurableAccountAdmission<AccountSwitchResolutionOutcome>(
        allowAccountSwitchJournal: true,
        onBlocked: () async => AccountSwitchResolutionOutcome.blocked,
        onAdmitted: () async {
          final preferences = await SharedPreferences.getInstance();
          final store = SharedPreferencesAccountTransitionJournalStore(
            preferences,
            storageKey: AccountSwitchJournal.reconciliationStorageKey,
          );
          final journal = await store.read();
          if (journal?.switchResolutionConsent == null) {
            return AccountSwitchResolutionOutcome.blocked;
          }
          return _accountSwitchCoordinator(
            preferences,
            courseMasteryMerger: composition.course.mergeForReconciliation,
            resolution: composition,
          ).resumePendingSwitchResolution();
        },
      );
    } catch (_) {
      return AccountSwitchResolutionOutcome.unavailable;
    }
  }

  /// Apple liefert den Namen nur beim allerersten Login — übernehmen, wenn
  /// vorhanden und noch kein displayName gesetzt ist.
  static Future<void> _maybeSetAppleName(
    User? user,
    AuthorizationCredentialAppleID c,
  ) async {
    if (user == null) return;
    if (user.displayName != null && user.displayName!.isNotEmpty) return;
    final name = [
      c.givenName,
      c.familyName,
    ].where((e) => e != null && e.isNotEmpty).join(' ').trim();
    if (name.isEmpty) return;
    try {
      await user.updateDisplayName(name);
    } catch (error, stackTrace) {
      // best-effort — Name ist optional.
      unawaited(
        DiagnosticsService.reportSwallowed(
          'auth_service.maybe_set_apple_name',
          error,
          stackTrace,
        ),
      );
    }
  }

  static CloudBackupDeletionCoordinator? _cloudBackupDeletion;
  static Future<void> Function()? _deleteAccountForTesting;
  static final CompletedDeletionFeedbackSerialGate
  _completedFeedbackFinalizationGate = CompletedDeletionFeedbackSerialGate();

  static CloudBackupDeletionCoordinator get _cloudBackupDeletionCoordinator =>
      _cloudBackupDeletion ??= CloudBackupDeletionCoordinator(
        sessions: cloudWriteSessionController,
        currentUid: () => cloudBackupUid,
        journalStore: _cloudBackupDeletionJournalStore,
        firstLinkJournalStore: _firstDurableLinkBackfillJournalStore,
        gateway: FirebaseCloudBackupDeletionGateway.production(
          currentUid: () => cloudBackupUid,
        ),
      );

  static ValueListenable<CloudBackupDeletionJournalState>
  get cloudBackupDeletionJournalState =>
      _cloudBackupDeletionCoordinator.journalState;

  // Kept as a binary projection for internal callers that only need an
  // action lock. Both loading and an unresolved journal project to `true`.
  static ValueListenable<bool> get cloudBackupDeletionPending =>
      _cloudBackupDeletionCoordinator.pending;

  /// Why the last remote cloud-deletion attempt failed (code-derived only).
  static ValueListenable<AccountFailureReason?>
  get cloudBackupDeletionLastFailureReason =>
      _cloudBackupDeletionCoordinator.lastFailureReason;

  static Future<CloudBackupDeletionJournalState>
  refreshCloudBackupDeletionJournalState() =>
      _cloudBackupDeletionCoordinator.refreshJournalState();

  static Future<bool> refreshCloudBackupDeletionPending() =>
      _cloudBackupDeletionCoordinator.refreshPending();

  /// Admits a cloud-data service operation only after a fresh durable read of
  /// the backup-deletion journal. The operation remains in the same serial
  /// lane as deletion recovery and identity changes.
  static Future<T> runCloudBackupDeletionAdmission<T>({
    required Future<T> Function() onAdmitted,
    required Future<T> Function() onBlocked,
    bool allowPendingJournal = false,
  }) {
    return _cloudBackupDeletionCoordinator.runWithClearJournalAdmission(
      onAdmitted: onAdmitted,
      onBlocked: onBlocked,
      allowPendingJournal: allowPendingJournal,
    );
  }

  /// Admits a new account-affecting operation only when every durable account
  /// journal is absent. The cloud backup deletion check and this fresh
  /// replacement/deletion check run in the cloud coordinator's shared serial
  /// lane, so public identity mutations cannot begin beside a retry journal.
  ///
  /// Account-deletion recovery is the one exception: its own durable
  /// checkpoint must stay admissible so [AccountDeletionRemoteGate] can
  /// resume or recover that exact operation. Replacement resume/cancel has
  /// the equivalent exception for its own transition journal.
  ///
  /// [allowCloudBackupDeletionJournal] admits link/switch/delete lanes even
  /// while a cloud-backup-deletion journal exists: that journal only cleans
  /// up server data and the Settings panel already shows its own resume card
  /// (`cloudDeletionState`) — it must never lock the account UI as a whole.
  static Future<T> runDurableAccountAdmission<T>({
    required Future<T> Function() onAdmitted,
    required Future<T> Function() onBlocked,
    bool allowAccountDeletionCheckpoint = false,
    bool allowAccountSwitchJournal = false,
    bool allowFeedbackActivationCheckpoint = false,
    bool allowCloudBackupDeletionJournal = false,
  }) {
    return runCloudBackupDeletionAdmission<T>(
      allowPendingJournal: allowCloudBackupDeletionJournal,
      onAdmitted: () async {
        final clear = await _otherDurableAccountJournalsAreClear(
          allowAccountDeletionCheckpoint: allowAccountDeletionCheckpoint,
          allowAccountSwitchJournal: allowAccountSwitchJournal,
          allowFeedbackActivationCheckpoint: allowFeedbackActivationCheckpoint,
        );
        return clear ? onAdmitted() : onBlocked();
      },
      onBlocked: onBlocked,
    );
  }

  /// Admits the feedback handoff only after the primary deletion,
  /// replacement, and cloud-deletion journals are gone. The dedicated
  /// activation marker remains durable during this narrow handoff.
  static Future<T> runCompletedDeletionFeedbackActivationAdmission<T>({
    required String deletedUid,
    required Future<T> Function() onAdmitted,
    required Future<T> Function() onBlocked,
  }) {
    return runCloudBackupDeletionAdmission<T>(
      onAdmitted: () async {
        try {
          final normalizedDeletedUid = deletedUid.trim();
          if (normalizedDeletedUid.isEmpty) return onBlocked();
          final completed = await _accountDeletionJournalStore.read();
          final activation =
              await _accountDeletionFeedbackActivationJournalStore.read();
          if (completed != null ||
              activation?.operation?.phase != AccountOperationPhase.completed ||
              activation?.operationId == null ||
              activation?.session.uid != normalizedDeletedUid) {
            return onBlocked();
          }
          final clear = await _otherDurableAccountJournalsAreClear(
            allowAccountDeletionCheckpoint: false,
            allowAccountSwitchJournal: false,
            allowFeedbackActivationCheckpoint: true,
          );
          return clear ? onAdmitted() : onBlocked();
        } catch (_) {
          return onBlocked();
        }
      },
      onBlocked: onBlocked,
    );
  }

  static Future<bool> _otherDurableAccountJournalsAreClear({
    required bool allowAccountDeletionCheckpoint,
    required bool allowAccountSwitchJournal,
    bool allowFeedbackActivationCheckpoint = false,
  }) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      if (!allowAccountSwitchJournal &&
          preferences.containsKey(AccountSwitchJournal.storageKey)) {
        return false;
      }
      return (allowAccountDeletionCheckpoint ||
              !preferences.containsKey(
                accountDeletionCheckpointPreferenceKey,
              )) &&
          (allowFeedbackActivationCheckpoint ||
              !preferences.containsKey(
                accountDeletionFeedbackActivationCheckpointPreferenceKey,
              ));
    } catch (_) {
      return false;
    }
  }

  static Future<T> _runDurableIdentityMutation<T>(
    Future<T> Function() mutation,
  ) {
    return runDurableAccountAdmission<T>(
      allowCloudBackupDeletionJournal: true,
      onAdmitted: mutation,
      onBlocked: () => Future<T>.error(
        const CloudBackupDeletionIdentityChangeBlockedException(),
      ),
    );
  }

  @visibleForTesting
  static void overrideCloudBackupDeletionCoordinatorForTesting(
    CloudBackupDeletionCoordinator coordinator,
  ) {
    _cloudBackupDeletion = coordinator;
  }

  @visibleForTesting
  static void overrideDeleteAccountForTesting(
    Future<void> Function()? operation,
  ) {
    _deleteAccountForTesting = operation;
  }

  @visibleForTesting
  static void resetCloudBackupDeletionForTesting() {
    _cloudBackupDeletion = null;
    _deleteAccountForTesting = null;
  }

  /// Requests bounded server-owned backup removal. Local data stays untouched.
  ///
  /// A persisted cloud-deletion journal is still allowed to resume, but a new
  /// deletion cannot begin while replacement or account-deletion recovery has
  /// an outstanding durable checkpoint.
  static Future<CloudWriteResult> deleteCloudData() =>
      _cloudBackupDeletionCoordinator.run(
        canStart: () => _otherDurableAccountJournalsAreClear(
          allowAccountDeletionCheckpoint: false,
          allowAccountSwitchJournal: false,
        ),
      );

  /// Resumes a persisted cloud-backup deletion journal without ever being
  /// able to start a new deletion (canStart fails closed when no journal
  /// exists). Safe as an automatic startup step.
  static Future<CloudWriteResult> resumePendingCloudBackupDeletion() =>
      _cloudBackupDeletionCoordinator.run(canStart: () async => false);

  /// Requests server-owned account deletion and polls its authoritative state.
  ///
  /// Caller clears local device data only after this completes.
  static Future<void> deleteAccount({
    required AccountDeletionFeedbackCloser closeFeedback,
  }) {
    return runDurableAccountAdmission<void>(
      allowAccountDeletionCheckpoint: true,
      allowFeedbackActivationCheckpoint: true,
      allowCloudBackupDeletionJournal: true,
      onAdmitted: () =>
          _deleteAccountAfterCloudBackupAdmission(closeFeedback: closeFeedback),
      onBlocked: () => Future<void>.error(
        const AccountOperationFailure(
          AccountOperationFailureCode.blocked,
          retryable: false,
        ),
      ),
    );
  }

  static Future<void> _deleteAccountAfterCloudBackupAdmission({
    required AccountDeletionFeedbackCloser closeFeedback,
  }) {
    final override = _deleteAccountForTesting;
    if (override != null) return override();
    return AccountDeletionRemoteGate(
      readCheckpoint: _readPrimaryDeletionCheckpointForRemoteGate,
      startOrResumeRemote: () =>
          _startOrResumeRemoteAccountDeletion(closeFeedback: closeFeedback),
      recoverCompleted: (checkpoint) =>
          _recoverCompletedAccountDeletionAndReceipt(
            checkpoint,
            closeFeedback: closeFeedback,
          ),
      preflight: _preflightCompletedAccountDeletionRecovery,
      // Receipt-aware recovery owns its identity snapshot across feedback,
      // status verification, ACK, and secure capability removal.
      closeFeedback: _noopAccountDeletionFeedbackCloser,
    ).run();
  }

  static Future<void> _startOrResumeRemoteAccountDeletion({
    required AccountDeletionFeedbackCloser closeFeedback,
  }) async {
    final user = current;
    if (user == null) {
      throw StateError('The Firebase account is unavailable.');
    }

    final client = AccountOperationClient.firebase();
    await AccountDeletionCoordinator(
      operations: _FirebaseAccountDeletionOperations(
        user: user,
        client: client,
        anonymousSource: _anonymousSourceOperationGateway(client),
        sessions: cloudWriteSessionController,
        journalStore: _accountDeletionJournalStore,
        receiptStore: _accountDeletionStatusReceiptStore,
      ),
      ownershipTransitions: _pushOwnershipTransitions,
      sessions: cloudWriteSessionController,
      closeFeedback: closeFeedback,
      rebindPush: () async {
        if (Storage.notificationsEnabled) {
          await pushService.bindCurrentUser();
        }
      },
    ).deleteAccount();
  }

  static Future<void> _recoverCompletedAccountDeletion(
    AccountDeletionJournal checkpoint,
  ) async {
    final auth = _auth;
    final live = current;
    await recoverCompletedDeletionIdentity(
      checkpoint: checkpoint,
      currentUid: live?.uid,
      currentIsAnonymous: live?.isAnonymous ?? false,
      cleanupGoogleProvider: () async {
        await GoogleOAuthClient.signOut();
      },
      cleanupFacebookProvider: FacebookOAuthClient.signOut,
      recoverFirebaseIdentity: () async {
        if (auth == null) {
          throw const AccountOperationFailure(
            AccountOperationFailureCode.authenticationRequired,
            retryable: false,
          );
        }
        await auth.signOut();
        await ensureSignedIn();
      },
    );
  }

  /// Recovers identity synchronously (idempotent — safe to repeat on every
  /// retry-tap of an already-completed checkpoint), then, only if a receipt
  /// still exists, runs best-effort background verification through it. The
  /// receipt's outcome never gates identity recovery or throws back to the
  /// caller — it is purely silent server-side bookkeeping at this point.
  static Future<void> _recoverCompletedAccountDeletionAndReceipt(
    AccountDeletionJournal checkpoint, {
    required AccountDeletionFeedbackCloser closeFeedback,
  }) async {
    await closeFeedback();
    await _recoverCompletedAccountDeletion(checkpoint);
    final receipt = await _accountDeletionStatusReceiptStore.read();
    if (receipt == null) {
      return;
    }
    try {
      final client = AccountOperationClient.firebase();
      await AccountDeletionReceiptRecoveryCoordinator(
        journalStore: _accountDeletionJournalStore,
        receiptStore: _accountDeletionStatusReceiptStore,
        sessions: cloudWriteSessionController,
        currentIdentity: () =>
            (uid: current?.uid, isAnonymous: current?.isAnonymous ?? false),
        readStatus: client.getAccountDeletionStatusByReceipt,
        acknowledge: client.acknowledgeAccountDeletionStatusReceipt,
        closeFeedback: _noopAccountDeletionFeedbackCloser,
        recoverCompleted: (_) async {},
      ).resume();
    } catch (error) {
      AccountFailureDiagnostics.log('deletion.receipt.verify.failed', error);
    }
  }

  static void _preflightCompletedAccountDeletionRecovery(
    AccountDeletionJournal checkpoint,
  ) {
    final live = current;
    assertCompletedDeletionRecoveryIdentitySafe(
      checkpoint: checkpoint,
      currentUid: live?.uid,
      currentIsAnonymous: live?.isAnonymous ?? false,
    );
  }

  static Future<void> completeLocalAccountDeletionCleanup({
    AccountDeletionFeedbackActivator? activateFeedback,
  }) => _completedFeedbackFinalizationGate.run(
    () => CompletedDeletionFeedbackActivationCoordinator(
      completedStore: _accountDeletionJournalStore,
      activationStore: _accountDeletionFeedbackActivationJournalStore,
      activateFeedback: activateFeedback ?? (_) async => true,
    ).run(),
  );

  /// Finishes only the post-cleanup feedback handoff left by a crash or an
  /// earlier activation failure. This path never repeats remote deletion or
  /// destructive local account cleanup.
  static Future<bool> finalizePendingAccountDeletionFeedback({
    required AccountDeletionFeedbackCloser closeFeedback,
    required AccountDeletionFeedbackActivator activateFeedback,
  }) {
    return _completedFeedbackFinalizationGate.run(
      () => _finalizePendingAccountDeletionFeedback(
        closeFeedback: closeFeedback,
        activateFeedback: activateFeedback,
      ),
    );
  }

  static Future<bool> _finalizePendingAccountDeletionFeedback({
    required AccountDeletionFeedbackCloser closeFeedback,
    required AccountDeletionFeedbackActivator activateFeedback,
  }) {
    return CompletedDeletionFeedbackFinalizer(
      prepareWithinAdmission: () => runDurableAccountAdmission<bool>(
        allowAccountDeletionCheckpoint: true,
        allowFeedbackActivationCheckpoint: true,
        onAdmitted: () async {
          final activation =
              await _accountDeletionFeedbackActivationJournalStore.read();
          if (activation == null) {
            return false;
          }
          final completed = await _accountDeletionJournalStore.read();
          if (activation.operation?.phase != AccountOperationPhase.completed ||
              activation.operationId == null ||
              (completed != null &&
                  jsonEncode(completed.toJson()) !=
                      jsonEncode(activation.toJson()))) {
            throw const AccountOperationFailure(
              AccountOperationFailureCode.blocked,
              retryable: false,
            );
          }
          final live = current;
          assertCompletedDeletionFeedbackActivationIdentitySafe(
            checkpoint: activation,
            currentUid: live?.uid,
            currentIsAnonymous: live?.isAnonymous ?? false,
          );
          return true;
        },
        onBlocked: () => Future<bool>.error(
          const AccountOperationFailure(
            AccountOperationFailureCode.blocked,
            retryable: false,
          ),
        ),
      ),
      closeAfterAdmission: closeFeedback,
      finalizeAfterAdmission: () =>
          CompletedDeletionFeedbackActivationCoordinator(
            completedStore: _accountDeletionJournalStore,
            activationStore: _accountDeletionFeedbackActivationJournalStore,
            activateFeedback: activateFeedback,
          ).run(),
    ).run();
  }

  static Future<AccountDeletionJournal?>
  _readPrimaryDeletionCheckpointForRemoteGate() async {
    final activation = await _accountDeletionFeedbackActivationJournalStore
        .read();
    if (activation != null) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    return _accountDeletionJournalStore.read();
  }

  static Future<AccountDeletionJournal?> readAccountDeletionCheckpoint() async {
    final completed = await _accountDeletionJournalStore.read();
    final activation = await _accountDeletionFeedbackActivationJournalStore
        .read();
    if (activation != null &&
        (activation.operation?.phase != AccountOperationPhase.completed ||
            activation.operationId == null)) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    if (completed != null &&
        activation != null &&
        jsonEncode(completed.toJson()) != jsonEncode(activation.toJson())) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.blocked,
        retryable: false,
      );
    }
    return completed ?? activation;
  }

  /// Continues the exact durable server operation restored at startup.
  static Future<void> resumePendingAccountDeletion({
    required AccountDeletionFeedbackCloser closeFeedback,
  }) {
    return runDurableAccountAdmission<void>(
      allowAccountDeletionCheckpoint: true,
      allowCloudBackupDeletionJournal: true,
      onAdmitted: () => _resumePendingAccountDeletionAfterCloudBackupAdmission(
        closeFeedback: closeFeedback,
      ),
      onBlocked: () => Future<void>.error(
        const AccountOperationFailure(
          AccountOperationFailureCode.blocked,
          retryable: false,
        ),
      ),
    );
  }

  /// Reads only a capability-bound deletion status after source Auth removal.
  /// It never creates, advances, or cancels a remote account operation, never
  /// triggers Google/Apple OAuth, and never throws out of startup — any
  /// failure (including admission being blocked) is logged and swallowed.
  static Future<void> resumePendingAccountDeletionByReceipt({
    required AccountDeletionFeedbackCloser closeFeedback,
  }) async {
    try {
      await runDurableAccountAdmission<void>(
        allowAccountDeletionCheckpoint: true,
        allowCloudBackupDeletionJournal: true,
        onAdmitted: () async {
          final client = AccountOperationClient.firebase();
          await AccountDeletionReceiptRecoveryCoordinator(
            journalStore: _accountDeletionJournalStore,
            receiptStore: _accountDeletionStatusReceiptStore,
            sessions: cloudWriteSessionController,
            currentIdentity: () =>
                (uid: current?.uid, isAnonymous: current?.isAnonymous ?? false),
            readStatus: client.getAccountDeletionStatusByReceipt,
            acknowledge: client.acknowledgeAccountDeletionStatusReceipt,
            closeFeedback: closeFeedback,
            recoverCompleted: _recoverCompletedAccountDeletion,
          ).resume();
        },
        onBlocked: () => Future<void>.error(
          const AccountOperationFailure(
            AccountOperationFailureCode.blocked,
            retryable: false,
          ),
        ),
      );
    } catch (error) {
      AccountFailureDiagnostics.log('deletion.receipt.verify.failed', error);
    }
  }

  static Future<void> _resumePendingAccountDeletionAfterCloudBackupAdmission({
    required AccountDeletionFeedbackCloser closeFeedback,
  }) async {
    final user = current;
    if (user == null) {
      throw const AccountOperationFailure(
        AccountOperationFailureCode.authenticationRequired,
        retryable: false,
      );
    }
    final client = AccountOperationClient.firebase();
    await AccountDeletionCoordinator(
      operations: _FirebaseAccountDeletionOperations(
        user: user,
        client: client,
        anonymousSource: _anonymousSourceOperationGateway(client),
        sessions: cloudWriteSessionController,
        journalStore: _accountDeletionJournalStore,
        receiptStore: _accountDeletionStatusReceiptStore,
      ),
      ownershipTransitions: _pushOwnershipTransitions,
      sessions: cloudWriteSessionController,
      closeFeedback: closeFeedback,
      rebindPush: () async {
        if (Storage.notificationsEnabled) {
          await pushService.bindCurrentUser();
        }
      },
    ).resumePendingDeletion();
  }

  /// Aus Google-Account ausloggen → wieder anonym.
  static Future<void> signOut() {
    return _runDurableIdentityMutation(() async {
      final auth = _auth;
      final oldUid = auth?.currentUser?.uid;
      final facebookLinked = isFacebookLinked;
      final googleLinked = isGoogleLinked;
      if (auth == null || oldUid == null) {
        return;
      }
      await _pushOwnershipTransitions.run(
        oldUid: oldUid,
        transition: () async {
          if (googleLinked || !facebookLinked) await GoogleOAuthClient.signOut();
          if (facebookLinked) await FacebookOAuthClient.signOut();
          await auth.signOut();
          await ensureSignedIn(); // wieder anonym
        },
      );
    });
  }

  static Future<void> _reauthenticateWithGoogle(User user) async {
    final googleUser = await GoogleOAuthClient.signIn();
    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'reauth-cancelled',
        message: 'Google reauthentication was cancelled.',
      );
    }

    await user.reauthenticateWithCredential(
      GoogleOAuthClient.credentialFromAuthentication(
        await googleUser.authentication,
      ),
    );
  }

  static Future<AuthCredential> _acquireFreshProviderCredential(
    AccountLinkProvider provider, {
    void Function()? assertCurrent,
  }) async {
    switch (provider) {
      case AccountLinkProvider.facebook:
        final facebook = await _facebookNativeCredential(fresh: true);
        assertCurrent?.call();
        if (facebook == null) {
          throw FirebaseAuthException(code: 'target-verification-cancelled');
        }
        return facebook;
      case AccountLinkProvider.google:
        final googleUser = await GoogleOAuthClient.signInFresh(
          assertCurrent: assertCurrent ?? () {},
        );
        assertCurrent?.call();
        if (googleUser == null) {
          throw FirebaseAuthException(
            code: 'target-verification-cancelled',
            message: 'Target verification was cancelled.',
          );
        }
        final authentication = await googleUser.authentication;
        assertCurrent?.call();
        return GoogleOAuthClient.credentialFromAuthentication(authentication);
      case AccountLinkProvider.apple:
        final rawNonce = _generateNonce();
        final apple = await _requestAppleIdCredential(
          nonce: _sha256(rawNonce),
          includeFullName: false,
          cancelReturnsNull: false,
        );
        assertCurrent?.call();
        if (apple == null) {
          throw FirebaseAuthException(
            code: 'target-verification-cancelled',
            message: 'Target verification was cancelled.',
          );
        }
        return OAuthProvider(
          'apple.com',
        ).credential(idToken: apple.identityToken, rawNonce: rawNonce);
    }
  }

  static Future<String?> _reauthenticateWithApple(User user) async {
    final rawNonce = _generateNonce();
    final appleCredential = await _requestAppleIdCredential(
      nonce: _sha256(rawNonce),
      includeFullName: false,
      cancelReturnsNull: false,
    );
    if (appleCredential == null) {
      throw FirebaseAuthException(
        code: 'reauth-cancelled',
        message: 'Apple reauthentication was cancelled.',
      );
    }
    final credential = OAuthProvider(
      'apple.com',
    ).credential(idToken: appleCredential.identityToken, rawNonce: rawNonce);
    await user.reauthenticateWithCredential(credential);
    final authorizationCode = appleCredential.authorizationCode.trim();
    return authorizationCode.isEmpty ? null : authorizationCode;
  }

  static Future<AuthorizationCredentialAppleID?> _requestAppleIdCredential({
    required String nonce,
    required bool includeFullName,
    required bool cancelReturnsNull,
  }) async {
    try {
      final android =
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
      return await requestAppleOAuthCredential(
        android: android,
        nonce: nonce,
        state: _generateNonce(),
        includeFullName: includeFullName,
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        if (cancelReturnsNull) {
          return null;
        }
        throw FirebaseAuthException(
          code: 'reauth-cancelled',
          message: 'Apple authentication was cancelled.',
        );
      }
      rethrow;
    }
  }

  /// Krypto-sicherer Nonce für Apple Sign-In (Replay-Schutz). Roh-Nonce geht
  /// an Firebase (`rawNonce`), der SHA-256-Hash an Apple (`nonce`).
  static String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  static String _sha256(String input) =>
      sha256.convert(utf8.encode(input)).toString();
}
