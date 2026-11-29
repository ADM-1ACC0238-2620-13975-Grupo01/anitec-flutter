// Feature context: avatar with the initials of a person, shared by the veterinary and consent lists.

import 'package:flutter/material.dart';

import '../domain/available_rancher.dart';

/// Circle with up to two initials of [name].
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CircleAvatar(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        child: Text(initialsOf(name)),
      ),
    );
  }
}
