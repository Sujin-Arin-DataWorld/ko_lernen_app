import 'dart:async';

import '../config/hanok_release.dart';
import '../models/course_mastery.dart';
import '../models/hanok_competence.dart';
import '../models/yeopjeon_wallet.dart';
import 'course_mastery_service.dart';
import 'course_study_progress.dart';
import 'curriculum_catalog.dart';
import 'diagnostics_service.dart';
import 'storage_service.dart';

typedef HanokCompetenceCatalogLoader = Future<CurriculumCatalog> Function();
typedef HanokCompetenceSnapshotReader =
    CourseMasterySnapshot? Function(CurriculumCatalog catalog);
typedef HanokWorkbookUnitReader = Future<Set<String>> Function();

/// Reads the Hanok progress from completed units: curriculum units, and the
/// workbook units of `/course/study` once [workbookUnitsBuildHanok] is on.
///
/// Pack completion and placement bypasses are deliberately outside this
/// projection, so neither can reveal an unearned construction stage.
abstract final class HanokCompetenceProjectionService {
  static Future<HanokCompetenceProjection> loadCurrent({
    HanokCompetenceCatalogLoader? catalogLoader,
    HanokCompetenceSnapshotReader? snapshotReader,
  }) async {
    try {
      return await readCurrent(
        catalogLoader: catalogLoader,
        snapshotReader: snapshotReader,
      );
    } catch (_) {
      return const HanokCompetenceProjection.empty();
    }
  }

  /// Honest read for presentation/receipts; legacy loadCurrent keeps fallback.
  static Future<HanokCompetenceProjection> readCurrent({
    HanokCompetenceCatalogLoader? catalogLoader,
    HanokCompetenceSnapshotReader? snapshotReader,
    HanokWorkbookUnitReader? workbookUnitReader,
  }) async {
    final catalog = await (catalogLoader ?? CurriculumCatalog.load)();
    final snapshot = snapshotReader != null
        ? snapshotReader(catalog)
        : await _readStoredSnapshot(catalog);
    // An injected snapshot describes a complete, isolated history.
    final readWorkbook =
        workbookUnitReader ??
        (workbookUnitsBuildHanok && snapshotReader == null
            ? _readWorkbookUnits
            : null);
    final workbook = readWorkbook == null
        ? const <String>{}
        : await readWorkbook();
    return HanokCompetenceProjection.fromSnapshot(
      snapshot: snapshot ?? const CourseMasterySnapshot.empty(),
      courseUnits: catalog.courseUnits,
      workbookUnitIds: workbook,
    );
  }

  /// Union of two records of the same completions. This device's workbook is
  /// local; the ledger travels with the account and remembers every unit it
  /// has ever rewarded. Together they survive a restore, a second device and
  /// studying a unit again, and each id counts once.
  ///
  /// It runs inside the wallet queue, so it reads both documents directly. A
  /// source that is unavailable right now can only delay a stage: the ledger
  /// never lowers one.
  static Future<Set<String>> _readWorkbookUnits() async {
    const prefix = 'unit:';
    final ids = <String>{};
    void addAll(Iterable<String> sources) {
      for (final source in sources) {
        if (source.startsWith(prefix)) {
          ids.add(source.substring(prefix.length));
        }
      }
    }

    try {
      final raw = await Storage.readYeopjeonRawJsonStrict();
      if (raw != null) {
        addAll(YeopjeonWallet.decode(raw).completedSourceIds);
      }
    } catch (error, stackTrace) {
      unawaited(
        DiagnosticsService.reportSwallowed(
          'hanok_competence_projection.wallet_sources',
          error,
          stackTrace,
        ),
      );
    }
    try {
      addAll((await CourseStudyProgressStore().confirmedRewardSources()).keys);
    } catch (error, stackTrace) {
      // An account change can be in progress; the next read has the new owner.
      unawaited(
        DiagnosticsService.reportSwallowed(
          'hanok_competence_projection.workbook_sources',
          error,
          stackTrace,
        ),
      );
    }
    return ids;
  }

  static Future<CourseMasterySnapshot?> _readStoredSnapshot(
    CurriculumCatalog catalog,
  ) async {
    final service = CourseMasteryService(catalog);
    // A lost native write reply leaves synchronous readers fenced. Retry must
    // first confirm durable bytes, just like CourseProgressService, rather
    // than remaining unavailable after the preference store has recovered.
    await service.confirmDurableState();
    return service.readForReconciliation();
  }
}
