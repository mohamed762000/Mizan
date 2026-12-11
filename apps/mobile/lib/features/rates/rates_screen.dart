import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../design/formats.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Exchange rates (PRD §13). Manual entry; past transactions keep the
/// rate they were saved with.
class RatesScreen extends ConsumerWidget {
  const RatesScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final base = ref.read(settingsProvider).baseCurrency;
    var from = Currencies.all.firstWhere((c) => c != base);
    var to = base;
    final value = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.ratesAdd),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Expanded(
                  child: DropdownButtonFormField<Currency>(
                    initialValue: from,
                    decoration: InputDecoration(labelText: l.ratesFrom),
                    items: [for (final x in Currencies.all) DropdownMenuItem(value: x, child: Text(x.code))],
                    onChanged: (v) => setState(() => from = v ?? from),
                  ),
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: DropdownButtonFormField<Currency>(
                    initialValue: to,
                    decoration: InputDecoration(labelText: l.ratesTo),
                    items: [for (final x in Currencies.all) DropdownMenuItem(value: x, child: Text(x.code))],
                    onChanged: (v) => setState(() => to = v ?? to),
                  ),
                ),
              ]),
              const SizedBox(height: Space.sm),
              TextField(
                controller: value,
                textDirection: TextDirection.ltr,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.ratesValue),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.commonSave)),
          ],
        ),
      ),
    );
    final rate = Decimal.tryParse(value.text.trim());
    value.dispose();
    if (ok != true) return;
    if (rate == null || rate <= Decimal.zero || from == to) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.commonInvalidAmount)));
      return;
    }
    await ref.read(servicesProvider).rates.addManual(from, to, rate);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final rates = ref.watch(ratesProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.ratesTitle)),
      // Start side, so it never covers the shell's (+) button.
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.ratesAdd),
      ),
      body: rates == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                Padding(padding: const EdgeInsets.all(Space.lg), child: EmptyHint(l.ratesHint)),
                if (rates.isEmpty) Padding(padding: const EdgeInsets.all(Space.lg), child: EmptyHint(l.ratesEmpty)),
                for (final r in rates)
                  ListTile(
                    leading: const Icon(Icons.currency_exchange_rounded),
                    title: Text('1 ${r.from.code} = ${r.rate} ${r.to.code}', textDirection: TextDirection.ltr),
                    subtitle: Text('${r.source == 'manual' ? l.ratesManual : r.source} · ${formatDate(context, r.asOf)}'),
                  ),
              ],
            ),
    );
  }
}
