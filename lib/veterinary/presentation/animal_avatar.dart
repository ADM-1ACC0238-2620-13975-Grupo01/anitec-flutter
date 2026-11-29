// Feature context: avatar of an animal on the veterinarian screens.

import 'package:flutter/material.dart';

/// Circle with a paw. The photo of the animal belongs to the livestock module.
class AnimalAvatar extends StatelessWidget {
  const AnimalAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: CircleAvatar(
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
        child: const Icon(Icons.pets),
      ),
    );
  }
}
