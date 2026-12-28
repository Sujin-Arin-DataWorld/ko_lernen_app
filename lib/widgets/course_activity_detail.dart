import 'package:flutter/material.dart';

import '../services/account/cloud_write_session.dart';
import '../services/catalog_history_lease.dart';
import '../services/local_data_lifetime.dart';
import 'course_activity_unavailable.dart';

/// A pushed workbook detail can outlive the catalog route underneath it.
class CourseActivityDetail extends StatelessWidget {
  const CourseActivityDetail({
    super.key,
    required this.lease,
    required this.browseRoute,
    required this.child,
  });

  final CatalogHistoryLease lease;
  final String browseRoute;
  final Widget child;

  CourseActivityDetail withChild(Widget next) =>
      CourseActivityDetail(lease: lease, browseRoute: browseRoute, child: next);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      LocalDataLifetime.changes,
      cloudWriteSessionController.changes,
    ]),
    child: child,
    builder: (_, detail) => lease.isCurrent
        ? detail!
        : CourseActivityUnavailable(route: browseRoute),
  );
}
