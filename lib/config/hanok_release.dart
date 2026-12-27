import 'package:flutter/foundation.dart';

const showUnfinishedHanok = bool.fromEnvironment(
  'ENABLE_UNFINISHED_HANOK',
  defaultValue: kDebugMode,
);

/// Workbook units (`/course/study`) raise the Sarangchae like course units do.
///
/// Every raised stage also credits its 40 yeopjeon to the permanent ledger, so
/// this waits for the Hanok release. Nothing is lost meanwhile: the units are
/// recorded, and all of them count as soon as this turns on.
const workbookUnitsBuildHanok = showUnfinishedHanok;

bool isUnfinishedHanokRoute(String route) {
  final path = Uri.tryParse(route)?.path ?? route;
  return path == '/hanok' ||
      path == '/hanok/overview' ||
      path == '/hanok/sarangbang-overview' ||
      path == '/hanok/anbang' ||
      path == '/hanok/daecheong' ||
      path == '/hanok/construction' ||
      path == '/hanok/estate' ||
      path == '/sarangbang' ||
      path.startsWith('/sarangbang/');
}

const hanokCourtyardTeaserAsset =
    'assets/illustrations/hanok/empty-courtyard-teaser.png';
