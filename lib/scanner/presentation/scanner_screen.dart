// Feature context: scans the QR or barcode of an animal tag, or takes the code typed by hand, and opens the animal.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/designsystem/colors.dart';
import '../../core/designsystem/components.dart';
import '../../core/designsystem/status_colors.dart';
import '../../core/session/session_controller.dart';
import '../../core/session/user_session.dart';
import '../../l10n/app_localizations.dart';
import '../../livestock/domain/animal_status.dart';
import '../../livestock/domain/livestock.dart';
import '../domain/tag_resolver.dart';
import '../scanner_providers.dart';
import 'camera_view.dart';
import 'scanner_controller.dart';

/// Camera scanner with a manual field that works without the camera permission. The result is looked up
/// in the animals of the local cache, so it works offline.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final _manual = TextEditingController();

  @override
  void dispose() {
    _manual.dispose();
    super.dispose();
  }

  void _lookUp() =>
      ref.read(scannerControllerProvider.notifier).lookUp(_manual.text);

  void _scanAgain() {
    _manual.clear();
    ref.read(scannerControllerProvider.notifier).scanAgain();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(scannerControllerProvider);
    final controller = ref.read(scannerControllerProvider.notifier);
    final role = switch (ref.watch(sessionControllerProvider)) {
      SignedIn(:final session) => session.role,
      _ => UserRole.rancher,
    };
    final result = state.result;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.scannerTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            switch (result) {
              ScanFound(:final animal) => _FoundPanel(
                animal: animal,
                onOpen: () => context.push(scanDestination(role, animal.id)),
              ),
              ScanNotFound(:final code) => AniTecPanel(
                child: Text(
                  l10n.scannerNotFound(code),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              null => switch (state.camera) {
                CameraStatus.active => _CameraArea(
                  key: ValueKey(state.cameraAttempt),
                  onCode: controller.onCodeDetected,
                  onFailure: controller.onCameraFailure,
                ),
                CameraStatus.permissionDenied => _CameraProblem(
                  message: l10n.scannerDenied,
                  onRetry: controller.retryCamera,
                ),
                CameraStatus.unavailable => _CameraProblem(
                  message: l10n.scannerUnavailable,
                ),
              },
            },
            if (result != null) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: _scanAgain,
                child: Text(l10n.scannerAgain),
              ),
            ],
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                l10n.scannerManualTitle,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _manual,
              decoration: InputDecoration(labelText: l10n.scannerManualLabel),
              textInputAction: TextInputAction.search,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: (_) => _lookUp(),
            ),
            const SizedBox(height: 14),
            FilledButton(onPressed: _lookUp, child: Text(l10n.scannerLookup)),
          ],
        ),
      ),
    );
  }
}

/// The camera, square with rounded corners, with the permission rationale until the first frame.
class _CameraArea extends ConsumerWidget {
  const _CameraArea({super.key, required this.onCode, required this.onFailure});

  final ValueChanged<String> onCode;
  final ValueChanged<CameraFailure> onFailure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final builder = ref.watch(cameraViewBuilderProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text(
          l10n.scannerHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: builder(
              context,
              onCode: onCode,
              onFailure: onFailure,
              placeholder: ColoredBox(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      l10n.scannerPermission,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The camera cannot be used: says why, and offers to ask again when the permission was refused.
class _CameraProblem extends StatelessWidget {
  const _CameraProblem({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Icon(Icons.qr_code_scanner, color: theme.colorScheme.primary),
          Text(message, style: theme.textTheme.bodyMedium),
          if (onRetry != null)
            OutlinedButton(onPressed: onRetry, child: Text(l10n.scannerGrant)),
        ],
      ),
    );
  }
}

class _FoundPanel extends StatelessWidget {
  const _FoundPanel({required this.animal, required this.onOpen});

  final Animal animal;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = [
      animal.tag,
      animal.species,
      animal.breed,
    ].where((text) => text.isNotEmpty).join(' · ');
    final status = _statusTag(l10n, animal.healthStatus);
    return AniTecPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(
            l10n.scannerFound,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AniTecColors.greenText,
            ),
          ),
          Text(animal.name, style: theme.textTheme.headlineSmall),
          if (details.isNotEmpty)
            Text(
              details,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ?status,
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onOpen,
              child: Text(l10n.scannerOpen),
            ),
          ),
        ],
      ),
    );
  }
}

/// The status of the animal as a tag; none when the API sent a status the app does not know.
Widget? _statusTag(AppLocalizations l10n, AnimalStatus status) =>
    switch (status) {
      AnimalStatus.healthy => StatusTag(
        l10n.scannerStatusHealthy,
        Severity.success,
      ),
      AnimalStatus.observation => StatusTag(
        l10n.scannerStatusObservation,
        Severity.warn,
      ),
      AnimalStatus.inTreatment => StatusTag(
        l10n.scannerStatusInTreatment,
        Severity.danger,
      ),
      AnimalStatus.sold => StatusTag(l10n.scannerStatusSold, Severity.info),
      AnimalStatus.archived => StatusTag(
        l10n.scannerStatusArchived,
        Severity.neutral,
      ),
      AnimalStatus.unknown => null,
    };
