import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../data/repositories/transactions_repository.dart';
import '../../design/spacing.dart';
import '../../design/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../common/errors.dart';
import '../transactions/tx_ui.dart';

/// Trash (PRD screen 40): restore within 30 days or delete for good.
class TrashScreen extends ConsumerWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final items = ref.watch(trashProvider).value;
    final repo = ref.read(servicesProvider).transactions;
    // Children (refunds, tips) are restored and purged with their parent.
    final roots = items?.where((t) => t.parentId == null || items.every((p) => p.id != t.parentId)).toList();

    Future<void> run(Future<void> Function() action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(errorText(e, l))));
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.trashTitle)),
      body: roots == null
          ? const Center(child: CircularProgressIndicator())
          : roots.isEmpty
              ? Center(child: EmptyHint(l.trashEmpty))
              : ListView(
                  children: [
                    Padding(padding: const EdgeInsets.all(Space.lg), child: EmptyHint(l.trashHint)),
                    for (final tx in roots)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TxTile(tx, onTap: () {}),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                            child: Row(
                              children: [
                                Text(l.trashDaysLeft(
                                  (trashRetention - DateTime.now().toUtc().difference(tx.deletedAt!)).inDays.clamp(0, 30),
                                )),
                                const Spacer(),
                                TextButton(onPressed: () => run(() => repo.restore(tx.id)), child: Text(l.trashRestore)),
                                TextButton(
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        content: Text(l.trashPurgeConfirm),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.commonCancel)),
                                          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.trashPurge)),
                                        ],
                                      ),
                                    );
                                    if (ok == true) await run(() => repo.purge(tx.id));
                                  },
                                  child: Text(l.trashPurge),
                                ),
                              ],
                            ),
                          ),
                          const Divider(),
                        ],
                      ),
                  ],
                ),
    );
  }
}
