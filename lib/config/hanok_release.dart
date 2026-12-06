import 'package:flutter/foundation.dart';

const showUnfinishedHanok = bool.fromEnvironment(
  'ENABLE_UNFINISHED_HANOK',
  defaultValue: kDebugMode,
);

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
