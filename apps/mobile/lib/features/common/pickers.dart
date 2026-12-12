import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../data/repositories/planning_repository.dart';
import '../../design/formats.dart';
import '../../l10n/gen/app_localizations.dart';
import 'errors.dart';

extension FrequencyUi on Frequency {
  String label(AppLocalizations l) => switch (this) {
        Frequency.daily => l.freqDaily,
        Frequency.weekly => l.freqWeekly,
        Frequency.monthly => l.freqMonthly,
        Frequency.quarterly => l.freqQuarterly,
        Frequency.semiannual => l.freqSemiannual,
        Frequency.yearly => l.freqYearly,
        Frequency.custom => l.freqCustom,
        Frequency.once => l.freqOnce,
      };
}

/// A tappable row that shows a date and opens the date picker.
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onChanged, this.optional = false});

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.event_rounded),
      title: Text(label),
      subtitle: Text(value == null ? l.goalNoDeadline : formatDate(context, value!)),
      trailing: optional && value != null
          ? IconButton(icon: const Icon(Icons.close_rounded), tooltip: l.commonCancel, onPressed: () => onChanged(null))
          : null,
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 10),
          lastDate: DateTime(now.year + 30),
        );
        if (picked != null) onChanged(DateTime(picked.year, picked.month, picked.day));
      },
    );
  }
}

/// Dropdown of active accounts, optionally limited to one currency.
class AccountDropdown extends ConsumerWidget {
  const AccountDropdown({super.key, required this.value, required this.onChanged, this.currency, this.label});

  final String? value;
  final ValueChanged<String?> onChanged;
  final Currency? currency;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final accounts = (ref.watch(accountsProvider).value ?? const <Account>[])
        .where((a) => !a.archived && (currency == null || a.currency == currency))
        .toList();
    final selected = accounts.any((a) => a.id == value) ? value : null;
    return DropdownButtonFormField<String>(
      key: ValueKey('account-dropdown-$selected-${accounts.length}'),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label ?? l.txAccount),
      items: [
        for (final a in accounts) DropdownMenuItem(value: a.id, child: Text('${a.name} · ${a.currency.code}')),
      ],
      onChanged: onChanged,
    );
  }
}

/// Dropdown of expense or income categories.
class CategoryDropdown extends ConsumerWidget {
  const CategoryDropdown({super.key, required this.kind, required this.value, required this.onChanged, this.label});

  final CategoryKind kind;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final all = (ref.watch(categoriesProvider).value ?? const <Category>[])
        .where((c) => c.kind == kind && !c.archived && !(c.systemKey?.startsWith('debt_') ?? false))
        .toList();
    final selected = all.any((c) => c.id == value) ? value : null;
    return DropdownButtonFormField<String>(
      key: ValueKey('category-dropdown-$kind-$selected-${all.length}'),
      initialValue: selected,
      isExpanded: true,
      decoration: InputDecoration(labelText: label ?? l.txCategory),
      items: [for (final c in all) DropdownMenuItem(value: c.id, child: Text(c.name(lang)))],
      onChanged: onChanged,
    );
  }
}

Future<bool> confirm(BuildContext context, String message, {String? action}) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.commonCancel)),
        FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(action ?? l.commonConfirm)),
      ],
    ),
  );
  return ok ?? false;
}

/// Runs [action] and shows a readable message if a rule rejects it.
Future<bool> guarded(BuildContext context, Future<void> Function() action) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(planErrorText(e, l))));
    return false;
  }
}

String planErrorText(Object e, AppLocalizations l) {
  if (e is PlanException) {
    return switch (e.error) {
      PlanError.alreadyPaid => l.billAlreadyPaid,
      PlanError.overpay => l.debtOverpay,
      PlanError.notFound => l.commonError,
      PlanError.invalid => l.commonRequired,
    };
  }
  if (e is ArgumentError) return l.commonRequired;
  return errorText(e, l);
}

/// Opens a bottom sheet with standard padding for forms.
Future<T?> showFormSheet<T>(BuildContext context, Widget Function(BuildContext sheet, StateSetter setState) builder) =>
    showModalBottomSheet<T>(
      useRootNavigator: true,
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, setState) => Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.viewInsetsOf(sheet).bottom + 16),
          child: SingleChildScrollView(child: builder(sheet, setState)),
        ),
      ),
    );
