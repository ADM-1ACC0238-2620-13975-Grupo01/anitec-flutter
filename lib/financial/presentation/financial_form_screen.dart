// Feature context: create and edit form of a financial record.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/error_messages.dart';
import '../../core/network/app_error.dart';
import '../../core/sync/conflict_dialog.dart';
import '../../core/util/iso_date.dart';
import '../../l10n/app_localizations.dart';
import '../domain/financial_record.dart';
import 'financial_controllers.dart';
import 'financial_labels.dart';

/// Form of a transaction. A new one is created even without a connection (it is queued and sent
/// later); an edit needs a connection and is checked against the version the form opened with.
class FinancialFormScreen extends ConsumerStatefulWidget {
  const FinancialFormScreen({super.key, this.recordId});

  /// Record to edit, or null for a new one.
  final int? recordId;

  @override
  ConsumerState<FinancialFormScreen> createState() =>
      _FinancialFormScreenState();
}

class _FinancialFormScreenState extends ConsumerState<FinancialFormScreen> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  final _date = TextEditingController();

  late final _provider = financialFormControllerProvider(widget.recordId);

  @override
  void initState() {
    super.initState();
    final state = ref.read(_provider);
    _amount.text = state.amount;
    _description.text = state.description;
    _date.text = state.date;
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    _date.dispose();
    super.dispose();
  }

  void _syncText(TextEditingController field, String value) {
    if (field.text != value) field.text = value;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final controller = ref.read(_provider.notifier);
    final state = ref.watch(_provider);
    ref.listen(_provider, (previous, next) {
      // The edit loads after the first frame, and the date comes from a picker: the fields follow the
      // state. While the user types, the text already equals the state and nothing changes.
      _syncText(_amount, next.amount);
      _syncText(_description, next.description);
      _syncText(_date, next.date);
      if (next.done && previous?.done != true) {
        if (next.queued) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.financialSavedOffline)));
        }
        Navigator.of(context).maybePop();
      }
      final error = next.error;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(appErrorMessage(l10n, error))));
        controller.errorShown();
      }
      final conflict = next.conflict;
      if (conflict != null && previous?.conflict == null) {
        _resolveConflict(conflict);
      }
    });

    final title = widget.recordId == null
        ? l10n.financialFormNew
        : l10n.financialFormEdit;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.financialFormSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('type-${state.type}'),
              initialValue: state.type,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.financialType),
              items: [
                for (final type in _optionsWith(FinancialTypes.all, state.type))
                  DropdownMenuItem(
                    value: type,
                    child: Text(financialTypeLabel(l10n, type)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) controller.setType(value);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('category-${state.category}'),
              initialValue: state.category,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.financialCategory),
              items: [
                for (final category in _optionsWith(
                  FinancialCategories.all,
                  state.category,
                ))
                  DropdownMenuItem(
                    value: category,
                    child: Text(financialCategoryLabel(l10n, category)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) controller.setCategory(value);
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amount,
              onChanged: controller.setAmount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                labelText: l10n.financialAmount,
                prefixText: 'S/ ',
                errorText: state.showErrors && !state.amountValid
                    ? l10n.financialAmountInvalid
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _date,
              readOnly: true,
              onTap: () => _pickDate(state.date),
              decoration: InputDecoration(
                labelText: l10n.financialDate,
                suffixIcon: const Icon(Icons.calendar_today),
                errorText: state.showErrors && !state.dateValid
                    ? l10n.errorFieldRequired
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _description,
              onChanged: controller.setDescription,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.financialDescription,
                hintText: l10n.financialDescriptionHint,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: state.saving ? null : controller.save,
              child: state.saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.financialSave),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ),
    );
  }

  /// A value the API holds that the app does not offer (free text) is kept as an option.
  List<String> _optionsWith(List<String> options, String current) =>
      options.contains(current) || current.isEmpty
      ? options
      : [...options, current];

  Future<void> _pickDate(String current) async {
    final initial = parseApiDay(current) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(initial.year + 5),
      locale: Localizations.localeOf(context),
    );
    if (picked != null) ref.read(_provider.notifier).setDate(isoDay(picked));
  }

  Future<void> _resolveConflict(OutOfDateError conflict) async {
    final controller = ref.read(_provider.notifier);
    final choice = await showSaveConflictDialog(context, conflict);
    switch (choice) {
      case ConflictChoice.keepMine:
        await controller.keepMine();
      case ConflictChoice.useServer:
        controller.useServer();
      case null:
        controller.dismissConflict();
    }
  }
}
