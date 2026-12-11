import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mizan_core/mizan_core.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../design/colors.dart';
import '../../design/money_text.dart';
import '../../l10n/gen/app_localizations.dart';

extension TxKindUi on TxKind {
  String label(AppLocalizations l) => switch (this) {
        TxKind.expense => l.txKindExpense,
        TxKind.income => l.txKindIncome,
        TxKind.transfer => l.txKindTransfer,
        TxKind.refund => l.txKindRefund,
        TxKind.adjustment => l.txKindAdjustment,
      };

  IconData get icon => switch (this) {
        TxKind.expense => Icons.arrow_upward_rounded,
        TxKind.income => Icons.arrow_downward_rounded,
        TxKind.transfer => Icons.swap_horiz_rounded,
        TxKind.refund => Icons.undo_rounded,
        TxKind.adjustment => Icons.tune_rounded,
      };
}

extension NecessityUi on Necessity {
  String label(AppLocalizations l) => switch (this) {
        Necessity.essential => l.necessityEssential,
        Necessity.important => l.necessityImportant,
        Necessity.luxury => l.necessityLuxury,
      };
}

const _categoryIcons = <String, IconData>{
  'restaurant': Icons.restaurant_rounded,
  'shopping_basket': Icons.shopping_basket_rounded,
  'local_cafe': Icons.local_cafe_rounded,
  'directions_car': Icons.directions_car_rounded,
  'local_gas_station': Icons.local_gas_station_rounded,
  'home': Icons.home_rounded,
  'receipt': Icons.receipt_rounded,
  'medical_services': Icons.medical_services_rounded,
  'school': Icons.school_rounded,
  'shopping_bag': Icons.shopping_bag_rounded,
  'movie': Icons.movie_rounded,
  'family_restroom': Icons.family_restroom_rounded,
  'volunteer_activism': Icons.volunteer_activism_rounded,
  'spa': Icons.spa_rounded,
  'redeem': Icons.redeem_rounded,
  'payments': Icons.payments_rounded,
  'more_horiz': Icons.more_horiz_rounded,
  'work': Icons.work_rounded,
  'laptop': Icons.laptop_rounded,
  'storefront': Icons.storefront_rounded,
  'card_giftcard': Icons.card_giftcard_rounded,
  'add_card': Icons.add_card_rounded,
  'savings': Icons.savings_rounded,
};

IconData categoryIcon(String key) => _categoryIcons[key] ?? Icons.category_rounded;

/// Color of an amount: expenses red, income and refunds green.
Color txColor(TxKind kind, ThemeData theme) {
  final dark = theme.brightness == Brightness.dark;
  return switch (kind) {
    TxKind.expense => dark ? MizanColors.expenseDark : MizanColors.expense,
    TxKind.income || TxKind.refund => dark ? MizanColors.incomeDark : MizanColors.income,
    _ => theme.colorScheme.onSurface,
  };
}

/// One row in a transaction list.
class TxTile extends ConsumerWidget {
  const TxTile(this.tx, {super.key, this.onTap, this.trailing});

  final Tx tx;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final hidden = ref.watch(settingsProvider.select((s) => s.hideBalances));
    final categories = ref.watch(categoriesProvider).value ?? const <Category>[];
    final accounts = ref.watch(allAccountsProvider).value ?? const <Account>[];

    final firstCategory = tx.splits.isEmpty ? null : findCategory(categories, tx.splits.first.categoryId);
    final categoryName = firstCategory?.name(lang);
    final title = tx.description ??
        (tx.isTip ? l.txTip : null) ??
        (tx.splits.length > 1 ? '${categoryName ?? ''} +${tx.splits.length - 1}' : categoryName) ??
        tx.kind.label(l);
    final accountNames = [
      for (final leg in tx.legs)
        accounts.where((a) => a.id == leg.accountId).map((a) => a.name).firstOrNull ?? '—',
    ];
    final subtitle = tx.kind == TxKind.transfer ? accountNames.join(' ← ') : accountNames.join('، ');
    final sign = switch (tx.kind) {
      TxKind.expense => -1,
      TxKind.income || TxKind.refund => 1,
      TxKind.adjustment => tx.amount.isNegative ? -1 : 1,
      TxKind.transfer => 0,
    };
    final shown = sign < 0 ? -tx.amount.abs() : tx.amount.abs();

    return ListTile(
      onTap: onTap ?? () => context.push('/tx/${tx.id}'),
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(firstCategory == null ? tx.kind.icon : categoryIcon(firstCategory.icon), size: 20),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: trailing ??
          MoneyText(
            shown,
            hidden: hidden,
            style: theme.textTheme.titleSmall?.copyWith(color: txColor(tx.kind, theme), fontWeight: FontWeight.w700),
          ),
    );
  }
}

/// Signed money for display ("+" is implied by color; "-" is shown).
Money displayAmount(Tx tx) => tx.kind == TxKind.expense ? -tx.amount.abs() : tx.amount;

/// Parents in their order, each followed by its sub-categories.
List<Category> orderedCategories(List<Category> items) {
  final ids = {for (final c in items) c.id};
  final parents = items.where((c) => c.parentId == null || !ids.contains(c.parentId));
  return [
    for (final p in parents) ...[p, ...items.where((c) => c.parentId == p.id)],
  ];
}
