import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import '../models/course_mastery.dart';
import '../models/course_study_catalog.dart';
import '../models/learner_level.dart';
import 'account/cloud_write_session.dart';
import 'catalog_history_lease.dart';
import 'course_progress_service.dart';
import 'course_study_legacy.dart';
import 'decoration_reward_service.dart';
import 'diagnostics_service.dart';
import 'hangul_start_progress.dart';
import 'legacy_preferences_native_snapshot.dart';
import 'storage_service.dart';

export 'course_study_legacy.dart' show CourseStudyLegacy;

enum CourseStudyOutcome { correct, incorrect, selfChecked }

typedef _Response = ({CourseStudyOutcome first, CourseStudyOutcome latest});

class _StudyRecord {
  bool introduced = false;
  bool finished = false;
  bool reviewError = false;
  DateTime? nextReview;
  DateTime? firstFinishedAt;
  String? practiceDay;
  final answers = <String, _Response>{};

  _StudyRecord();

  _StudyRecord.fromJson(Map<String, dynamic> json)
    : introduced = json['introduced'] as bool,
      finished = json['finished'] as bool,
      reviewError = json['reviewError'] as bool,
      firstFinishedAt = DateTime.tryParse(
        json['firstFinishedAt'] as String? ?? '',
      ),
      practiceDay = json['practiceDay'] as String?,
      nextReview = json['nextReview'] == null
          ? null
          : DateTime.parse(json['nextReview'] as String) {
    for (final entry in (json['answers'] as Map<String, dynamic>).entries) {
      final pair = (entry.value as List).cast<String>();
      answers[entry.key] = (
        first: CourseStudyOutcome.values.byName(pair.first),
        latest: CourseStudyOutcome.values.byName(pair.last),
      );
    }
  }

  Map<String, Object?> toJson() => {
    'introduced': introduced,
    'finished': finished,
    if (firstFinishedAt != null)
      'firstFinishedAt': firstFinishedAt!.toUtc().toIso8601String(),
    if (practiceDay != null) 'practiceDay': practiceDay,
    'reviewError': reviewError,
    'nextReview': nextReview?.toUtc().toIso8601String(),
    'answers': {
      for (final e in answers.entries)
        e.key: [e.value.first.name, e.value.latest.name],
    },
  };
}

/// Frozen when today's tasks are first needed. The referenced unit is stable
/// even after a later lesson becomes the current workbook recommendation.
typedef WorkbookDailyPlan = ({String day, int unitSlots, String practice});

class CourseStudyProgress {
  CourseStudyProgress._(this._catalog, this.legacy, this._now, this._startLevel)
    : _legacyPractice = legacy.relatedPractice(_catalog);

  final CourseStudyCatalog _catalog;
  final CourseStudyLegacy legacy;
  final DateTime _now;
  final LearnerLevel? _startLevel;
  final Map<String, Set<String>> _legacyPractice;
  final _units = <String, _StudyRecord>{};
  final _gates = <String, _StudyRecord>{};
  bool _storyCompleted = false;
  WorkbookDailyPlan? _daily;
  String get _day => Storage.todayIsoFor(_now.toLocal());
  WorkbookDailyPlan? get dailyPlan => _daily?.day == _day ? _daily : null;
  bool practicedToday(String id) => _units[id]?.practiceDay == _day;

  void _planToday() {
    if (dailyPlan != null) return;
    final stage = _currentStage;
    final earned = _units.values
        .where(
          (r) =>
              r.firstFinishedAt != null &&
              Storage.todayIsoFor(r.firstFinishedAt!.toLocal()) == _day,
        )
        .length;
    final remaining = stage == null
        ? 0
        : _catalog.levels
              .where((l) => l.id.compareTo(stage.id) >= 0)
              .expand((l) => l.units)
              .where((u) => !studied(u.id))
              .length;
    final practice = gameUnitIds
        .where(
          (id) =>
              _catalog.unit(id)!.items.any((item) => item.kind != 'selfCheck'),
        )
        .firstOrNull;
    _daily = (
      day: _day,
      unitSlots: (earned + remaining).clamp(0, 2),
      practice:
          practice ??
          (Storage.kkeunmariWins < 10 || Storage.lastWordChainWinDay == _day
              ? 'wordChain'
              : 'dailyChallenge'),
    );
  }

  bool get storyCompleted => _storyCompleted;
  bool introduced(String unitId) => _units[unitId]?.introduced ?? false;
  // Workbook study is independent of the legacy mastery graph. Its confirmed
  // units raise the Hanok through HanokCompetenceProjectionService.
  bool studied(String unitId) => _units[unitId]?.finished ?? false;
  bool gateReviewed(String stageId) => _gates[stageId]?.finished ?? false;
  CourseStudyOutcome? check(String unitId, String itemId) =>
      _units[unitId]?.answers[itemId]?.latest;
  CourseStudyOutcome? gateCheck(String stageId, String itemId) =>
      _gates[stageId]?.answers[itemId]?.latest;
  bool wasCorrectFirstTry(String unitOrStageId, String itemId) =>
      (_units[unitOrStageId] ?? _gates[unitOrStageId])
          ?.answers[itemId]
          ?.first ==
      CourseStudyOutcome.correct;
  Set<String> legacyPractice(String unitId) =>
      Set.unmodifiable(_legacyPractice[unitId] ?? const <String>{});

  CourseStudyLevel? get _currentStage {
    final start = _startLevel;
    final firstStage = start == null || start == LearnerLevel.a1
        ? (legacy.canStartAtL01 ? 'L01' : 'L00')
        : 'L${(start.rank * 2 + 1).toString().padLeft(2, '0')}';
    for (final level in _catalog.levels) {
      if (level.id.compareTo(firstStage) < 0) {
        continue;
      }
      if (!gateReviewed(level.id)) {
        return level;
      }
    }
    return null;
  }

  String? get currentUnitId {
    for (final unit in _currentStage?.units ?? const <CourseStudyUnit>[]) {
      if (!studied(unit.id)) {
        return unit.id;
      }
    }
    return null;
  }

  String? get currentGateId => currentUnitId == null ? _currentStage?.id : null;

  List<String> get gameUnitIds {
    final current = currentUnitId;
    String? latestStudied;
    final due = <String>[];
    final errors = <String>[];
    for (final level in _catalog.levels) {
      for (final unit in level.units) {
        final record = _units[unit.id];
        if (record == null || !record.introduced) {
          continue;
        }
        if (unit.id == current) {
          continue;
        }
        if (record.finished) {
          latestStudied = unit.id;
          if (record.reviewError) {
            errors.add(unit.id);
          } else if (record.nextReview != null &&
              !record.nextReview!.isAfter(_now)) {
            due.add(unit.id);
          }
        }
      }
    }
    return <String>{
      ...errors,
      if (current != null && introduced(current)) current,
      if (latestStudied != null) latestStudied,
      ...due,
      if (dailyPlan?.practice case final String id when introduced(id)) id,
    }.toList(growable: false);
  }

  bool gateReadyToFinish(String stageId) {
    final level = _catalog.level(stageId);
    if (level == null || level.gate.items.isEmpty) {
      return false;
    }
    var dictation = 0;
    var sound = 0;
    for (final item in level.gate.items) {
      final answer = gateCheck(stageId, item.id);
      if (answer == null) {
        return false;
      }
      if (stageId == 'L00' && item.id.startsWith('L00.G.dict')) {
        if (answer == CourseStudyOutcome.correct) {
          dictation++;
        }
      } else if (stageId == 'L00' && item.id.startsWith('L00.G.sound')) {
        if (answer == CourseStudyOutcome.correct) {
          sound++;
        }
      } else if (!_finishedItem(item, answer)) {
        return false;
      }
    }
    return stageId != 'L00' || (dictation >= 6 && sound >= 5);
  }

  static bool _finishedItem(
    CourseStudyItem item,
    CourseStudyOutcome? outcome,
  ) => item.kind == 'selfCheck'
      ? outcome == CourseStudyOutcome.selfChecked
      : outcome == CourseStudyOutcome.correct;

  void _read(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['version'] != 1) {
      throw const FormatException('Unsupported study progress version');
    }
    _storyCompleted = json['storyCompleted'] as bool;
    if (json['dailyPlan'] case {
      'day': final String day,
      'slots': final int slots,
      'practice': final String practice,
    }) {
      if (slots >= 0 &&
          slots <= 2 &&
          (practice == 'wordChain' ||
              practice == 'dailyChallenge' ||
              _catalog.unit(practice) != null)) {
        _daily = (day: day, unitSlots: slots, practice: practice);
      }
    }
    void readRecords(String key, Map<String, _StudyRecord> target) {
      for (final e in (json[key] as Map<String, dynamic>).entries) {
        target[e.key] = _StudyRecord.fromJson(e.value as Map<String, dynamic>);
      }
    }

    readRecords('units', _units);
    readRecords('gates', _gates);
  }

  String _encode() => jsonEncode({
    'version': 1,
    'storyCompleted': _storyCompleted,
    if (_daily case final plan?)
      'dailyPlan': {
        'day': plan.day,
        'slots': plan.unitSlots,
        'practice': plan.practice,
      },
    'units': {for (final e in _units.entries) e.key: e.value.toJson()},
    'gates': {for (final e in _gates.entries) e.key: e.value.toJson()},
  });
}

/// Local workbook navigation is scoped to the current account and data lifetime.
/// The legacy, cloud-reconciled mastery graph remains the authority for its own
/// evidence; it is projected on read and is never rewritten by this store.
final class CourseStudyProgressStore {
  static final _activityChanges = ValueNotifier<int>(0);
  static ValueListenable<int> get activityChanges => _activityChanges;
  CourseStudyProgressStore({
    CatalogHistoryLease? lease,
    DateTime Function()? clock,
    this.legacyLoader,
  }) : _lease = lease ?? CatalogHistoryLease.capture(),
       _clock = clock ?? DateTime.now;

  final CatalogHistoryLease _lease;
  final DateTime Function() _clock;
  final Future<CourseStudyLegacy> Function()? legacyLoader;
  String? _legacyGeneration;
  CourseMasterySnapshot? _legacyCourse;
  static Future<void>? _pending;
  static Future<void>? _nativeWrite;
  static Future<void>? get nativeWrite => _nativeWrite;
  static final _unconfirmed = <String>{};
  static const _reviewInterval = Duration(days: 1);

  bool get isCurrent =>
      _lease.isCurrent &&
      (_lease.session != null || !cloudWriteSessionController.hasBeenActivated);

  void _assertCurrent() {
    if (!isCurrent || Storage.learningWritesLockReason != null) {
      throw StateError('Study progress owner changed');
    }
  }

  String get _key {
    final uid = _lease.session?.uid;
    final suffix = uid == null
        ? 'local'
        : sha256.convert(utf8.encode(uid)).toString();
    return 'kl_course_study_progress_v1_$suffix';
  }

  Future<CourseStudyLegacy> _legacy() async {
    final injected = legacyLoader;
    if (injected != null) {
      return injected();
    }
    final foundation = await HangulStartProgressStore(lease: _lease).load();
    final canonical = Storage.courseMasterySnapshotRawJson;
    final generation = canonical.isNotEmpty
        ? canonical
        : Storage.legacyCourseMasteryRawJson;
    final unconfirmed = Storage.hasUnconfirmedCourseMasteryState;
    if (!unconfirmed && _legacyGeneration == generation) {
      return CourseStudyLegacy(foundation, _legacyCourse);
    }
    final course = generation.isEmpty && !unconfirmed
        ? null
        : await CourseProgressService.shared.readForDisplay();
    // An intervening old-course write or cloud restore will have a different
    // generation. Never label that newer result with an earlier cache key.
    final latest = Storage.courseMasterySnapshotRawJson;
    if ((latest.isNotEmpty ? latest : Storage.legacyCourseMasteryRawJson) ==
            generation &&
        !Storage.hasUnconfirmedCourseMasteryState) {
      _legacyGeneration = generation;
      _legacyCourse = course;
    }
    return CourseStudyLegacy(foundation, course);
  }

  Future<CourseStudyProgress> _access(
    CourseStudyCatalog catalog, [
    void Function(CourseStudyProgress state)? change,
  ]) {
    if (change != null) {
      PackCompletionStorage.assertAdmission();
    }
    Future<CourseStudyProgress> run() async {
      _assertCurrent();
      final prefs = await SharedPreferences.getInstance();
      final legacy = await _legacy();
      _assertCurrent();
      final selected = await Storage.readWorkbookStartLevel(prefs, _startKey);
      final state = CourseStudyProgress._(
        catalog,
        legacy,
        _clock().toUtc(),
        selected == legacy.course?.placementLevel
            ? LearnerLevel.fromCode(selected)
            : null,
      );
      final key = _key;
      final raw = _unconfirmed.contains(key)
          ? (await readLegacyPreferencesNativeSnapshot(
                  SharedPreferencesStorePlatform.instance,
                ))[key]
                as String?
          : prefs.getString(key);
      _assertCurrent();
      if (raw != null) {
        state._read(raw);
      }
      if (change != null) {
        final current = state.currentUnitId;
        final introduced = current != null && state.introduced(current);
        final story = state.storyCompleted;
        final before = state._encode();
        change(state);
        final after = state._encode();
        if (before != after) {
          PackCompletionStorage.assertAdmission();
          final write = prefs.setString(key, after);
          _nativeWrite = write.then<void>(
            (_) {},
            onError: (Object _, StackTrace _) {},
          );
          try {
            if (!await write) {
              throw StateError('Study progress write failed');
            }
            _unconfirmed.remove(key);
          } catch (_) {
            // Legacy SharedPreferences updates its process cache optimistically.
            // Re-read this key from native storage until a write is confirmed.
            _unconfirmed.add(key);
            rethrow;
          } finally {
            _nativeWrite = null;
          }
          _assertCurrent();
          if (current != state.currentUnitId ||
              story != state.storyCompleted ||
              (current != null && introduced != state.introduced(current))) {
            _activityChanges.value++;
          }
        }
      }
      return state;
    }

    final prior = _pending;
    final operation = prior == null ? run() : prior.then((_) => run());
    final tail = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _pending = tail;
    tail.then((_) {
      if (identical(_pending, tail)) {
        _pending = null;
      }
    });
    return operation;
  }

  Future<CourseStudyProgress> load(CourseStudyCatalog catalog) =>
      _access(catalog);

  Future<CourseStudyProgress> loadDailyPlan(CourseStudyCatalog catalog) =>
      _access(catalog, (state) => state._planToday());

  /// This read runs inside the wallet queue. Read the confirmed workbook
  /// document directly, without invoking the mastery/wallet reconciliation.
  Future<Map<String, DateTime>> confirmedRewardSources() async {
    final json = await _confirmedDocument();
    if (json == null) return {};
    final catalog = await CourseStudyCatalog.load();
    _assertCurrent();
    final units = json['units'] as Map<String, dynamic>;
    final result = <String, DateTime>{};
    for (final entry in units.entries) {
      final record = _StudyRecord.fromJson(entry.value as Map<String, dynamic>);
      final unit = catalog.unit(entry.key);
      if (record.introduced &&
          record.finished &&
          record.firstFinishedAt != null &&
          unit != null &&
          unit.items.any((i) => i.kind != 'selfCheck') &&
          unit.items.every((i) => record.answers.containsKey(i.id))) {
        result['unit:${entry.key}'] = record.firstFinishedAt!;
      }
    }
    return result;
  }

  Future<Map<String, dynamic>?> _confirmedDocument() async {
    _assertCurrent();
    final prefs = await SharedPreferences.getInstance();
    await _nativeWrite;
    _assertCurrent();
    final key = _key;
    final raw = _unconfirmed.contains(key)
        ? (await readLegacyPreferencesNativeSnapshot(
                SharedPreferencesStorePlatform.instance,
              ))[key]
              as String?
        : prefs.getString(key);
    _assertCurrent();
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    if (json['version'] != 1) {
      throw const FormatException('Unknown workbook schema');
    }
    return json;
  }

  /// Older checkpoints have no verified reward timestamp and stay complete.
  /// Replaying a newly earned checkpoint is safe even after its box was opened.
  Future<void> recoverCheckpointRewards() async {
    final json = await _confirmedDocument();
    if (json == null) return;
    final gates = json['gates'] as Map<String, dynamic>;
    for (final entry in gates.entries) {
      final record = _StudyRecord.fromJson(entry.value as Map<String, dynamic>);
      if (record.finished && record.firstFinishedAt != null) {
        await DecorationRewardService.completeWorkbookCheckpoint(
          entry.key,
          assertCurrent: _assertCurrent,
        );
      }
    }
  }

  String get _startKey => '${_key}_start';

  Future<bool> hasChosenStartingLevel(LearnerLevel level) async {
    _assertCurrent();
    final prefs = await SharedPreferences.getInstance();
    final explicit = await Storage.readWorkbookStartLevel(prefs, _startKey);
    _assertCurrent();
    return explicit == level.code &&
        Storage.dedicatedCoursePlacementLevelCode == level.code;
  }

  /// Settings and Profile explicitly move the path. Onboarding placement,
  /// previous CEFR records and independent library filters grant no such move.
  Future<void> changeStartingLevel(
    LearnerLevel level, {
    bool syncBrowseLevel = false,
  }) async {
    _assertCurrent();
    await CourseProgressService.shared.initializeForPlacement(
      level.code,
      syncBrowseLevel: syncBrowseLevel,
      preserveHistory: true,
      workbookStartKey: _startKey,
      assertCurrentWrite: _assertCurrent,
    );
    _assertCurrent();
    _activityChanges.value++;
  }

  Future<CourseStudyProgress> completeStory(
    CourseStudyCatalog catalog, {
    bool free = false,
  }) => free
      ? load(catalog)
      : _access(catalog, (state) {
          state._storyCompleted = true;
        });

  Future<CourseStudyProgress> introduce(
    CourseStudyCatalog catalog,
    String unitId, {
    bool free = false,
  }) => free
      ? load(catalog)
      : _access(catalog, (state) {
          if (catalog.unit(unitId) == null ||
              (state.currentUnitId != unitId && !state.studied(unitId)) ||
              (unitId.startsWith('L00.') && !state.storyCompleted)) {
            throw StateError('Lesson is not available for study');
          }
          state._planToday();
          (state._units[unitId] ??= _StudyRecord()).introduced = true;
        });

  void _record(
    _StudyRecord record,
    CourseStudyItem item,
    CourseStudyOutcome outcome,
  ) {
    if ((item.kind == 'selfCheck') !=
        (outcome == CourseStudyOutcome.selfChecked)) {
      throw ArgumentError(
        'Outcome does not match the assessment for ${item.id}',
      );
    }
    record.answers[item.id] = (
      first: record.answers[item.id]?.first ?? outcome,
      latest: outcome,
    );
  }

  Future<CourseStudyProgress> recordCheck(
    CourseStudyCatalog catalog,
    String unitId,
    String itemId,
    CourseStudyOutcome outcome, {
    bool free = false,
  }) => free
      ? load(catalog)
      : _access(catalog, (state) {
          final unit = catalog.unit(unitId);
          final record = state._units[unitId];
          if (unit == null || record == null || !record.introduced) {
            throw StateError('Study the lesson before attempting its checks');
          }
          state._planToday();
          final item = unit.items.firstWhere((item) => item.id == itemId);
          _record(record, item, outcome);
          if (outcome == CourseStudyOutcome.incorrect) {
            record.reviewError = true;
          }
          if (!record.finished &&
              unit.items.every(
                (item) => CourseStudyProgress._finishedItem(
                  item,
                  record.answers[item.id]?.latest,
                ),
              )) {
            record.finished = true;
            if (unit.items.any((i) => i.kind != 'selfCheck')) {
              record.firstFinishedAt = state._now;
            }
            record.nextReview = state._now.add(_reviewInterval);
          }
        });

  Future<CourseStudyProgress> recordGateItem(
    CourseStudyCatalog catalog,
    String stageId,
    String itemId,
    CourseStudyOutcome outcome, {
    bool free = false,
  }) => free
      ? load(catalog)
      : _access(catalog, (state) {
          if (state.currentGateId != stageId && !state.gateReviewed(stageId)) {
            throw StateError('Complete the stage lessons before its gate');
          }
          final item = catalog
              .level(stageId)!
              .gate
              .items
              .firstWhere((item) => item.id == itemId);
          _record(state._gates[stageId] ??= _StudyRecord(), item, outcome);
        });

  Future<CourseStudyProgress> finishGate(
    CourseStudyCatalog catalog,
    String stageId, {
    bool free = false,
  }) async {
    if (free) return load(catalog);
    final progress = await _access(catalog, (state) {
      if (state.gateReviewed(stageId)) return;
      if (state.currentGateId != stageId || !state.gateReadyToFinish(stageId)) {
        throw StateError('The stage gate still has outstanding checks');
      }
      final gate = state._gates[stageId]!;
      gate.finished = true;
      final verified = catalog.level(stageId)!.units.every((unit) {
        final record = state._units[unit.id];
        if (record == null || !record.finished) return false;
        return unit.items.any(
          (item) =>
              item.kind != 'selfCheck' &&
              (record.answers[item.id]?.latest == CourseStudyOutcome.correct ||
                  record.answers[item.id]?.first == CourseStudyOutcome.correct),
        );
      });
      if (verified) gate.firstFinishedAt = state._now;
    });
    if (isCurrent) {
      try {
        await recoverCheckpointRewards();
      } catch (error, stack) {
        await DiagnosticsService.reportSwallowed(
          'course_study.checkpoint_reward',
          error,
          stack,
        );
      }
    }
    return progress;
  }

  Future<CourseStudyProgress> recordGame(
    CourseStudyCatalog catalog,
    String unitId, {
    required bool correct,
    bool free = false,
  }) => free
      ? load(catalog)
      : _access(catalog, (state) {
          state._planToday();
          if (!state.gameUnitIds.contains(unitId)) {
            return;
          }
          final record = state._units[unitId]!;
          record.reviewError = !correct;
          if (correct) {
            record.practiceDay = state._day;
            record.nextReview = state._now.add(_reviewInterval);
          }
        });
}
