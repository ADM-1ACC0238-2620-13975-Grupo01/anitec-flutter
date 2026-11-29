// Feature context: entries a module adds to the "More" tab.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/user_session.dart';

/// One row of the "More" tab. Each module declares its own entries in its `*_routes.dart` file, so the
/// "More" screen never needs editing when a module is added.
class MoreEntry {
  const MoreEntry({
    required this.id,
    required this.order,
    required this.builder,
    this.roles = const {UserRole.rancher, UserRole.veterinarian},
  });

  /// A link row that opens [location]; [badge] shows a count next to the title when it is above zero.
  factory MoreEntry.link({
    required String id,
    required int order,
    required IconData icon,
    required String Function(BuildContext context) title,
    required String location,
    Set<UserRole> roles = const {UserRole.rancher, UserRole.veterinarian},
    int Function(WidgetRef ref)? badge,
  }) => MoreEntry(
    id: id,
    order: order,
    roles: roles,
    builder: (context, ref) {
      final count = badge?.call(ref) ?? 0;
      return ListTile(
        leading: Icon(icon),
        title: Text(title(context)),
        trailing: count > 0
            ? Badge.count(count: count)
            : const Icon(Icons.chevron_right),
        onTap: () => context.push(location),
      );
    },
  );

  /// Stable name, used by tests and to keep two modules from registering the same row.
  final String id;

  /// Position in the list; lower comes first.
  final int order;

  /// Roles that see the row.
  final Set<UserRole> roles;
  final Widget Function(BuildContext context, WidgetRef ref) builder;
}
