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

enum CategoryKind { expense, income }

class Category {
  const Category({
    required this.id,
    required this.kind,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
    required this.archived,
    this.parentId,
    this.systemKey,
  });

  final String id;
  final CategoryKind kind;
  final String nameAr;
  final String nameEn;
  final String icon;
  final bool archived;
  final String? parentId;
  final String? systemKey;

  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;
}

/// One account line of a transaction.
class TxLeg {
  const TxLeg({required this.accountId, required this.share, required this.delta});
  final String accountId;
  final Money share;
  final Money delta;
}

/// One category line of a transaction.
class TxSplit {
  const TxSplit({required this.categoryId, required this.amount, required this.baseAmount});
  final String categoryId;
  final Money amount;
  final Money baseAmount;
}

/// A saved transaction with its account and category lines.
class Tx {
  const Tx({
    required this.id,
    required this.kind,
    required this.occurredAt,
    required this.amount,
    required this.baseAmount,
    required this.legs,
    required this.splits,
    this.rate,
    this.rateSource,
    this.rateAsOf,
    this.description,
    this.note,
    this.necessity,
    this.parentId,
    this.origin,
    this.deletedAt,
    this.updatedAt,
  });

  final String id;
  final TxKind kind;
  final DateTime occurredAt;
  final Money amount;
  final Money baseAmount;
  final List<TxLeg> legs;
  final List<TxSplit> splits;
  final String? rate;
  final String? rateSource;
  final DateTime? rateAsOf;
  final String? description;
  final String? note;
  final Necessity? necessity;
  final String? parentId;
  final String? origin;
  final DateTime? deletedAt;
  final DateTime? updatedAt;

  bool get isTip => origin == 'tip';
}

/// Input for creating or editing a transaction.
class TxInput {
  const TxInput({
    required this.kind,
    required this.amount,
    required this.occurredAt,
    required this.legs,
    this.id,
    this.splits = const [],
    this.description,
    this.note,
    this.necessity,
    this.parentId,
    this.rate,
    this.origin,
  });

  final String? id;
  final TxKind kind;
  final Money amount;
  final DateTime occurredAt;

  /// accountId, share (transaction currency), amount in account currency
  /// when it differs.
  final List<({String accountId, Money share, Money? accountAmount})> legs;
  final List<({String categoryId, Money amount})> splits;
  final String? description;
  final String? note;
  final Necessity? necessity;
  final String? parentId;

  /// Rate from the transaction currency to the base currency.
  final ExchangeRate? rate;
  final String? origin;
}

/// Filters for the transaction list.
class TxFilter {
  const TxFilter({this.from, this.to, this.accountId, this.categoryId, this.kinds, this.query});
  final DateTime? from;
  final DateTime? to;
  final String? accountId;
  final String? categoryId;
  final Set<TxKind>? kinds;
  final String? query;

  TxFilter copyWith({
    DateTime? from,
    DateTime? to,
    String? accountId,
    String? categoryId,
    Set<TxKind>? kinds,
    String? query,
    bool clearAccount = false,
    bool clearCategory = false,
    bool clearKinds = false,
  }) =>
      TxFilter(
        from: from ?? this.from,
        to: to ?? this.to,
        accountId: clearAccount ? null : accountId ?? this.accountId,
        categoryId: clearCategory ? null : categoryId ?? this.categoryId,
        kinds: clearKinds ? null : kinds ?? this.kinds,
        query: query ?? this.query,
      );
}

class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.at,
    required this.action,
    required this.entity,
    required this.entityId,
    this.before,
    this.after,
  });

  final String id;
  final DateTime at;
  final String action;
  final String entity;
  final String entityId;
  final String? before;
  final String? after;
}
