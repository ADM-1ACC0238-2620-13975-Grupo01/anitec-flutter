// Feature context: tabs whose content depends on the role of the signed-in user.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/session/session_controller.dart';
import '../core/session/user_session.dart';
import '../livestock/presentation/animals_screen.dart';
import '../veterinary/presentation/patients_screen.dart';
import '../veterinary/presentation/vet_home_screen.dart';
import 'home/home_screen.dart';

UserRole _roleOf(WidgetRef ref) =>
    switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session.role,
      _ => UserRole.rancher,
    };

/// Home tab: the rancher's dashboard or the veterinarian's.
class RoleHomeScreen extends ConsumerWidget {
  const RoleHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (_roleOf(ref)) {
    UserRole.rancher => const HomeScreen(),
    UserRole.veterinarian => const VetHomeScreen(),
  };
}

/// Second tab: the animals of a rancher or the patients of a veterinarian.
class RoleBrowseScreen extends ConsumerWidget {
  const RoleBrowseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (_roleOf(ref)) {
    UserRole.rancher => const AnimalsScreen(),
    UserRole.veterinarian => const PatientsScreen(),
  };
}
