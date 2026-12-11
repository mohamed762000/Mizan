import 'package:mizan_core/mizan_core.dart';

enum AccountType { cash, bank, vodafoneCash, instapay, card, other }

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
    required this.archived,
  });

  final String id;
  final String name;
  final AccountType type;
  final Money openingBalance;
  final bool archived;

  Currency get currency => openingBalance.currency;
}

/// Dashboard cards from PRD §4, in their default order.
enum DashboardCard {
  totalBalance,
  monthlyIncome,
  monthlyExpenses,
  budgetRemaining,
  upcomingDebts,
  dueBills,
  savingsGoals,
  emergencyFund,
  charts,
  healthScore,
  alerts,
}

class DashboardCardPref {
  const DashboardCardPref(this.card, {required this.visible});

  final DashboardCard card;
  final bool visible;

  DashboardCardPref copyWith({bool? visible}) =>
      DashboardCardPref(card, visible: visible ?? this.visible);
}
