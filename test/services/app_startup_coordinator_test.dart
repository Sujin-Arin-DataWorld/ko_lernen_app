import 'package:flutter_test/flutter_test.dart';
import 'package:ko_lernen_app/services/account/cloud_write_session.dart';
import 'package:ko_lernen_app/services/app_startup_coordinator.dart';

void main() {
  test('activates App Check before any protected startup call', () async {
    final events = <String>[];
    final coordinator = AppStartupCoordinator(
      initializeFirebase: () async {
        events.add('firebase');
        return true;
      },
      initializeAppCheck: () async => events.add('app-check'),
      ensureSignedIn: () async => events.add('auth'),
      currentUserId: () => 'uid-live',
      restorePendingAccountState: (liveUid) async {
        events.add('restore:$liveUid');
        return const AccountStartupRestoration.none();
      },
      synchronizeReadySession: (uid) => events.add('ready:$uid'),
      resumeFeedbackOutbox: () async => events.add('feedback-resume'),
      resumeFirstDurableLinkBackfill: () async =>
          events.add('first-link-resume'),
      resumeMediaCleanup: () async => events.add('media-resume'),
      resumeBookshelfSync: () async => events.add('bookshelf-resume'),
      resumeAccountOperation: () async => events.add('protected-resume'),
      initializeAccessSnapshot: () async => events.add('access-snapshot'),
      enablePush: () async => events.add('push'),
      notificationsEnabled: () => true,
    );

    expect(await coordinator.start(), isTrue);
    expect(events, [
      'firebase',
      'app-check',
      'restore:uid-live',
      'auth',
      'ready:uid-live',
      'feedback-resume',
      'first-link-resume',
      'media-resume',
      'bookshelf-resume',
      'access-snapshot',
      'push',
    ]);
    expect(
      events.indexOf('app-check'),
      lessThan(events.indexOf('access-snapshot')),
    );
  });

  test(
    'legacy Apple deletion with live source fences without startup OAuth',
    () async {
      final events = <String>[];
      final restored = const CloudWriteSession(
        uid: 'uid-live',
        epoch: 7,
        mode: CloudWriteMode.blocked,
      );
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth'),
        currentUserId: () => 'uid-live',
        restorePendingAccountState: (liveUid) async {
          events.add('restore:$liveUid');
          return AccountStartupRestoration.deletion(restored);
        },
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeFeedbackOutbox: () async => events.add('feedback-resume'),
        resumeMediaCleanup: () async => events.add('media-resume'),
        resumeBookshelfSync: () async => events.add('bookshelf-resume'),
        resumeAccountOperation: () async => events.add('resume-existing'),
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, ['app-check', 'restore:uid-live']);
    },
  );

  test('does not touch Firebase-backed startup when App Check fails', () async {
    final events = <String>[];
    final coordinator = AppStartupCoordinator(
      initializeFirebase: () async => true,
      initializeAppCheck: () async {
        events.add('app-check');
        throw StateError('activation failed');
      },
      ensureSignedIn: () async => events.add('auth'),
      currentUserId: () => 'uid-live',
      restorePendingAccountState: (_) async =>
          const AccountStartupRestoration.none(),
      synchronizeReadySession: (_) {},
      resumeMediaCleanup: () async => events.add('media-resume'),
      resumeBookshelfSync: () async => events.add('bookshelf-resume'),
      resumeAccountOperation: () async => events.add('resume'),
      initializeAccessSnapshot: () async => events.add('access-snapshot'),
      enablePush: () async => events.add('push'),
      notificationsEnabled: () => true,
    );

    await expectLater(coordinator.start(), throwsStateError);
    expect(events, ['app-check']);
  });

  test(
    'switch-pending journal resumes the switch, then continues normal startup',
    () async {
      final events = <String>[];
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth'),
        currentUserId: () => 'durable-target',
        restorePendingAccountState: (liveUid) async {
          events.add('restore:$liveUid');
          return const AccountStartupRestoration.switchPending();
        },
        resumeAccountSwitch: () async => events.add('switch-resume'),
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeFeedbackOutbox: () async => events.add('feedback-resume'),
        resumeFirstDurableLinkBackfill: () async =>
            events.add('first-link-resume'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('deletion-resume'),
        resumeCloudAutoSync: () async => events.add('auto-sync'),
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>[
        'app-check',
        'restore:durable-target',
        'auth',
        'switch-resume',
        'auth',
        'ready:durable-target',
        'feedback-resume',
        'first-link-resume',
        'media',
        'bookshelf',
        'auto-sync',
        'access-snapshot',
        'push',
      ]);
    },
  );

  test(
    'a failing switch resume is swallowed and startup still completes',
    () async {
      final events = <String>[];
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth'),
        currentUserId: () => 'durable-target',
        restorePendingAccountState: (_) async =>
            const AccountStartupRestoration.switchPending(),
        resumeAccountSwitch: () async {
          events.add('switch-resume');
          throw StateError('merge deferred');
        },
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('deletion-resume'),
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>[
        'app-check',
        'auth',
        'switch-resume',
        'auth',
        'ready:durable-target',
        'media',
        'bookshelf',
        'access-snapshot',
        'push',
      ]);
    },
  );

  test('one failing step never stops the backup or push', () async {
    final events = <String>[];
    Future<void> fail(String name) async {
      events.add(name);
      throw StateError(name);
    }

    final coordinator = AppStartupCoordinator(
      initializeFirebase: () async => true,
      initializeAppCheck: () async {},
      ensureSignedIn: () async {},
      currentUserId: () => 'uid',
      synchronizeReadySession: (_) {},
      resumeFeedbackOutbox: () => fail('feedback'),
      resumeFirstDurableLinkBackfill: () => fail('first-link'),
      resumeMediaCleanup: () => fail('media'),
      resumeBookshelfSync: () => fail('bookshelf'),
      resumeCloudAutoSync: () async => events.add('auto-sync'),
      resumeAccountOperation: () async {},
      initializeAccessSnapshot: () => fail('access'),
      enablePush: () async => events.add('push'),
      notificationsEnabled: () => true,
    );

    expect(await coordinator.start(), isTrue);
    expect(events, [
      'feedback',
      'first-link',
      'media',
      'bookshelf',
      'auto-sync',
      'access',
      'push',
    ]);
  });

  test('blocked or malformed journal never unfreezes writers', () async {
    final events = <String>[];
    final coordinator = AppStartupCoordinator(
      initializeFirebase: () async => true,
      initializeAppCheck: () async => events.add('app-check'),
      ensureSignedIn: () async => events.add('auth-create'),
      currentUserId: () => null,
      restorePendingAccountState: (liveUid) async {
        events.add('restore:${liveUid ?? 'none'}');
        return const AccountStartupRestoration.blocked();
      },
      synchronizeReadySession: (uid) => events.add('ready:$uid'),
      resumeMediaCleanup: () async => events.add('media'),
      resumeBookshelfSync: () async => events.add('bookshelf'),
      resumeAccountOperation: () async => events.add('deletion-resume'),
      initializeAccessSnapshot: () async => events.add('access-snapshot'),
      enablePush: () async => events.add('push'),
      notificationsEnabled: () => true,
    );

    expect(await coordinator.start(), isTrue);
    expect(events, <String>['app-check', 'restore:none']);
  });

  test(
    'remote-complete local cleanup stays fenced for manual recovery',
    () async {
      final events = <String>[];
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth-create'),
        currentUserId: () => 'new-anonymous',
        restorePendingAccountState: (_) async {
          events.add('restore');
          return const AccountStartupRestoration.localCleanupPending();
        },
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeFeedbackOutbox: () async => events.add('feedback-resume'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('remote-delete-resume'),
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>['app-check', 'restore']);
    },
  );

  test(
    // T5: the receipt path is now silent, best-effort background
    // verification — the user-visible deletion already finished on this
    // device. It runs before ensureSignedIn() creates any replacement
    // identity, then normal startup continues (ensureSignedIn, sync,
    // access snapshot, push) instead of fencing the rest of the boot.
    'receipt-owned deletion verifies silently, then normal startup continues',
    () async {
      final events = <String>[];
      String? liveUid;
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async {
          events.add('auth-create');
          liveUid = 'new-anonymous';
        },
        currentUserId: () => liveUid,
        restorePendingAccountState: (_) async {
          events.add('restore');
          return const AccountStartupRestoration.deletionReceiptPending();
        },
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeFeedbackOutbox: () async => events.add('feedback-resume'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('authenticated-resume'),
        resumeAccountDeletionByReceipt: () async {
          events.add('receipt-resume');
        },
        resumeCloudAutoSync: () async => events.add('auto-sync'),
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>[
        'app-check',
        'restore',
        'receipt-resume',
        'auth-create',
        'ready:new-anonymous',
        'feedback-resume',
        'media',
        'bookshelf',
        'auto-sync',
        'access-snapshot',
        'push',
      ]);
    },
  );

  test(
    'feedback activation finalization rechecks then continues normal startup',
    () async {
      final events = <String>[];
      var activationPending = true;
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth-create'),
        currentUserId: () => 'new-anonymous',
        restorePendingAccountState: (_) async {
          events.add('restore');
          return activationPending
              ? const AccountStartupRestoration.feedbackActivationPending()
              : const AccountStartupRestoration.none();
        },
        synchronizeReadySession: (_) => events.add('ready'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('pending-remote'),
        resumeCompletedFeedbackActivation: () async {
          events.add('activation-finalize');
          activationPending = false;
        },
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>[
        'app-check',
        'restore',
        'activation-finalize',
        'restore',
        'auth-create',
        'ready',
        'media',
        'bookshelf',
        'access-snapshot',
        'push',
      ]);
    },
  );

  test(
    'marker activation creates an anonymous identity before finalization',
    () async {
      final events = <String>[];
      String? liveUid;
      var activationPending = true;
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async {
          events.add('auth-create');
          liveUid = 'new-anonymous';
        },
        currentUserId: () => liveUid,
        restorePendingAccountState: (uid) async {
          events.add('restore:${uid ?? 'none'}');
          return activationPending
              ? const AccountStartupRestoration.feedbackActivationPending()
              : const AccountStartupRestoration.none();
        },
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('pending-remote'),
        resumeCompletedFeedbackActivation: () async {
          events.add('activation-finalize:$liveUid');
          activationPending = false;
        },
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>[
        'app-check',
        'restore:none',
        'auth-create',
        'activation-finalize:new-anonymous',
        'restore:new-anonymous',
        'auth-create',
        'ready:new-anonymous',
        'media',
        'bookshelf',
        'access-snapshot',
        'push',
      ]);
    },
  );

  test('cloud backup deletion journal resumes its own operation at startup '
      'while the rest of startup stays fenced', () async {
    final events = <String>[];
    const restored = CloudWriteSession(
      uid: 'uid-live',
      epoch: 4,
      mode: CloudWriteMode.cleanupPending,
    );
    final coordinator = AppStartupCoordinator(
      initializeFirebase: () async => true,
      initializeAppCheck: () async => events.add('app-check'),
      ensureSignedIn: () async => events.add('auth-create'),
      currentUserId: () => 'uid-live',
      restorePendingAccountState: (_) async {
        events.add('restore');
        return const AccountStartupRestoration.cloudBackupDeletion(restored);
      },
      synchronizeReadySession: (uid) => events.add('ready:$uid'),
      resumeFeedbackOutbox: () async => events.add('feedback-resume'),
      resumeMediaCleanup: () async => events.add('media'),
      resumeBookshelfSync: () async => events.add('bookshelf'),
      resumeAccountOperation: () async => events.add('deletion-resume'),
      resumeCloudBackupDeletion: () async => events.add('cloud-delete-resume'),
      initializeAccessSnapshot: () async => events.add('access-snapshot'),
      enablePush: () async => events.add('push'),
      notificationsEnabled: () => true,
    );

    expect(await coordinator.start(), isTrue);
    expect(events, <String>['app-check', 'restore', 'cloud-delete-resume']);
  });

  test(
    'cloud backup deletion resume defaults to a noop for existing wiring',
    () async {
      final events = <String>[];
      const restored = CloudWriteSession(
        uid: 'uid-live',
        epoch: 4,
        mode: CloudWriteMode.cleanupPending,
      );
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth-create'),
        currentUserId: () => 'uid-live',
        restorePendingAccountState: (_) async {
          events.add('restore');
          return const AccountStartupRestoration.cloudBackupDeletion(restored);
        },
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('deletion-resume'),
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => true,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>['app-check', 'restore']);
    },
  );

  test(
    'auto cloud sync runs only on the clear path, after bookshelf sync',
    () async {
      final events = <String>[];
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth'),
        currentUserId: () => 'uid-live',
        restorePendingAccountState: (_) async =>
            const AccountStartupRestoration.none(),
        synchronizeReadySession: (uid) => events.add('ready:$uid'),
        resumeMediaCleanup: () async => events.add('media'),
        resumeBookshelfSync: () async => events.add('bookshelf'),
        resumeAccountOperation: () async => events.add('resume'),
        resumeCloudAutoSync: () async => events.add('auto-sync'),
        initializeAccessSnapshot: () async => events.add('access-snapshot'),
        enablePush: () async => events.add('push'),
        notificationsEnabled: () => false,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>[
        'app-check',
        'auth',
        'ready:uid-live',
        'media',
        'bookshelf',
        'auto-sync',
        'access-snapshot',
      ]);
    },
  );

  test('auto cloud sync never runs while a journal fences startup', () async {
    final events = <String>[];
    const restored = CloudWriteSession(
      uid: 'uid-live',
      epoch: 4,
      mode: CloudWriteMode.cleanupPending,
    );
    final coordinator = AppStartupCoordinator(
      initializeFirebase: () async => true,
      initializeAppCheck: () async => events.add('app-check'),
      ensureSignedIn: () async => events.add('auth'),
      currentUserId: () => 'uid-live',
      restorePendingAccountState: (_) async =>
          const AccountStartupRestoration.cloudBackupDeletion(restored),
      synchronizeReadySession: (uid) => events.add('ready:$uid'),
      resumeMediaCleanup: () async => events.add('media'),
      resumeBookshelfSync: () async => events.add('bookshelf'),
      resumeAccountOperation: () async => events.add('resume'),
      resumeCloudBackupDeletion: () async => events.add('cloud-delete-resume'),
      resumeCloudAutoSync: () async => events.add('auto-sync'),
      initializeAccessSnapshot: () async => events.add('access-snapshot'),
      enablePush: () async => events.add('push'),
      notificationsEnabled: () => true,
    );

    expect(await coordinator.start(), isTrue);
    expect(events, <String>['app-check', 'cloud-delete-resume']);
  });

  test(
    'pending remote deletion never runs completed cleanup recovery',
    () async {
      final events = <String>[];
      const restored = CloudWriteSession(
        uid: 'deleted-source',
        epoch: 13,
        mode: CloudWriteMode.cleanupPending,
      );
      final coordinator = AppStartupCoordinator(
        initializeFirebase: () async => true,
        initializeAppCheck: () async => events.add('app-check'),
        ensureSignedIn: () async => events.add('auth-create'),
        currentUserId: () => 'deleted-source',
        restorePendingAccountState: (_) async =>
            const AccountStartupRestoration.deletion(restored),
        synchronizeReadySession: (_) {},
        resumeMediaCleanup: () async {},
        resumeBookshelfSync: () async {},
        resumeAccountOperation: () async => events.add('remote-delete-resume'),
        initializeAccessSnapshot: () async {},
        enablePush: () async {},
        notificationsEnabled: () => false,
      );

      expect(await coordinator.start(), isTrue);
      expect(events, <String>['app-check']);
    },
  );
}
