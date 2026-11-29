// Feature context: signed-in shell with the bottom navigation of each role.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../core/sync/sync_banner.dart';
import '../../l10n/app_localizations.dart';
import '../router_paths.dart';

/// Width from which the bottom bar becomes a side rail and the content is capped.
const _wideBreakpoint = 720.0;
const _maxContentWidth = 840.0;

class _Destination {
  const _Destination(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations l10n) label;
}

/// The five tabs of a role: Home, Animals (Patients for a veterinarian), Health, Activities and More.
List<_Destination> _destinationsFor(UserRole role) => [
  _Destination(Icons.home_outlined, Icons.home, (l) => l.navHome),
  switch (role) {
    UserRole.rancher => _Destination(
      Icons.pets_outlined,
      Icons.pets,
      (l) => l.navAnimals,
    ),
    UserRole.veterinarian => _Destination(
      Icons.groups_outlined,
      Icons.groups,
      (l) => l.navPatients,
    ),
  },
  _Destination(
    Icons.medical_services_outlined,
    Icons.medical_services,
    (l) => l.navHealth,
  ),
  _Destination(Icons.event_outlined, Icons.event, (l) => l.navActivities),
  _Destination(Icons.more_horiz, Icons.more_horiz, (l) => l.navMore),
];

/// Frame of the signed-in app: app bar with the scanner, the sync banner, and the tabs as a bottom bar
/// on phones or a rail on wide screens.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final role = switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session.role,
      _ => UserRole.rancher,
    };
    final destinations = _destinationsFor(role);
    final index = navigationShell.currentIndex;
    final wide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;

    void select(int value) => navigationShell.goBranch(
      value,
      // Tapping the current tab goes back to its first screen.
      initialLocation: value == navigationShell.currentIndex,
    );

    final content = Column(
      children: [
        const SyncBanner(),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: navigationShell,
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(destinations[index].label(l10n)),
        actions: [
          IconButton(
            tooltip: l10n.scannerTooltip,
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => context.push(Routes.scanner),
          ),
        ],
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: select,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.selectedIcon),
                        label: Text(d.label(l10n)),
                      ),
                  ],
                ),
                Expanded(child: content),
              ],
            )
          : content,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: select,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label(l10n),
                  ),
              ],
            ),
    );
  }
}
