import 'allocation.dart';
import 'currency.dart';
import 'exchange_rate.dart';
import 'money.dart';

/// Kinds of transactions (PRD §6, §26).
///
/// A tip is an [expense] linked to its parent expense, so it needs no kind
/// of its own. A bill payment or installment is an [expense] too (Phase 3).
enum TxKind {
  expense,
  income,
  transfer,

  /// Money back for an earlier expense. Linked to it and capped by it.
  refund,

  /// Manual correction of an account balance. Always logged (PRD §26.9).
  adjustment,
}

/// How necessary an expense was (PRD §6).
enum Necessity { essential, important, luxury }

/// Why a draft transaction was rejected. The UI maps each code to a message.
enum LedgerError {
  nonPositiveAmount,
  zeroAdjustment,
  noAccount,
  allocationMismatch,
  splitMismatch,
  splitRequired,
  splitNotAllowed,
  sameAccountTransfer,
  transferNeedsTwoLegs,
  missingRate,
  rateMismatch,
  refundWithoutOriginal,
  refundExceedsOriginal,
  refundCurrencyMismatch,
  negativePart,
}

final class LedgerException implements Exception {
  const LedgerException(this.error, [this.detail]);
  final LedgerError error;
  final String? detail;

  @override
  String toString() => 'LedgerException(${error.name}${detail == null ? '' : ': $detail'})';
}

/// One account taking part in a transaction.
final class DraftLeg {
  const DraftLeg({
    required this.accountId,
    required this.accountCurrency,
    required this.share,
    this.accountAmount,
  });

  final String accountId;
  final Currency accountCurrency;

  /// This account's part of the transaction, in the transaction currency.
  final Money share;

  /// The same part in the account's currency. Required when the currencies
  /// differ (the user types what actually left or entered the account).
  final Money? accountAmount;
}

/// One category line of a transaction.
final class DraftSplit {
  const DraftSplit(this.categoryId, this.amount);
  final String categoryId;
  final Money amount;
}

/// What a refund needs to know about the expense it returns money for.
final class RefundContext {
  const RefundContext({
    required this.originalAmount,
    required this.alreadyRefunded,
    required this.originalSplits,
  });

  final Money originalAmount;

  /// Sum of earlier refunds of the same expense (not in the trash).
  final Money alreadyRefunded;

  /// The original expense's category lines; the refund is spread over them
  /// in the same proportions.
  final List<DraftSplit> originalSplits;

  Money get refundable => originalAmount - alreadyRefunded;
}

/// A transaction before it is saved.
final class TransactionDraft {
  const TransactionDraft({
    required this.kind,
    required this.amount,
    required this.legs,
    this.splits = const [],
    this.baseCurrency,
    this.baseRate,
    this.refund,
  });

  final TxKind kind;

  /// Total in the transaction currency. Positive, except for an adjustment
  /// where the sign is the direction of the correction.
  final Money amount;

  /// Accounts involved. For a transfer: exactly two, source first.
  final List<DraftLeg> legs;
  final List<DraftSplit> splits;

  /// The user's base currency (EGP by default). Totals are kept in it.
  final Currency? baseCurrency;

  /// Rate from the transaction currency to [baseCurrency], saved with the
  /// transaction and never changed later (PRD §13, §26.8).
  final ExchangeRate? baseRate;
  final RefundContext? refund;
}

/// Effect of a transaction on one account.
final class Posting {
  const Posting({required this.accountId, required this.share, required this.delta});
  final String accountId;

  /// Part of the transaction amount, in the transaction currency (positive).
  final Money share;

  /// Signed change of the account balance, in the account currency.
  final Money delta;
}

/// A split with its value in the base currency, for reports.
final class PostedSplit {
  const PostedSplit({required this.categoryId, required this.amount, required this.baseAmount});
  final String categoryId;
  final Money amount;
  final Money baseAmount;
}

/// A validated transaction, ready to be written in one database transaction.
final class PostedTransaction {
  const PostedTransaction({
    required this.kind,
    required this.amount,
    required this.baseAmount,
    required this.postings,
    required this.splits,
    this.baseRate,
  });

  final TxKind kind;
  final Money amount;

  /// Absolute value in the base currency, fixed at save time.
  final Money baseAmount;
  final ExchangeRate? baseRate;
  final List<Posting> postings;
  final List<PostedSplit> splits;
}

/// The financial rules of PRD §26. Pure functions: no database, no clock.
abstract final class Ledger {
  static PostedTransaction post(TransactionDraft d) {
    final amount = d.amount;
    if (d.kind == TxKind.adjustment) {
      if (amount.isZero) throw const LedgerException(LedgerError.zeroAdjustment);
    } else if (!amount.isPositive) {
      throw const LedgerException(LedgerError.nonPositiveAmount);
    }
    if (d.legs.isEmpty) throw const LedgerException(LedgerError.noAccount);

    final base = d.baseCurrency ?? amount.currency;
    final baseAmount = _toBase(amount.abs(), base, d.baseRate);

    final postings = switch (d.kind) {
      TxKind.transfer => _transferPostings(d),
      TxKind.adjustment => _adjustmentPostings(d),
      _ => _flowPostings(d),
    };

    final splits = switch (d.kind) {
      TxKind.transfer || TxKind.adjustment => _noSplits(d),
      TxKind.refund => _refundSplits(d),
      _ => _checkedSplits(d),
    };

    final weights = [for (final s in splits) s.amount.minor];
    final baseParts = splits.isEmpty || baseAmount.isZero
        ? <Money>[for (final _ in splits) Money.zero(base)]
        : allocateProportionally(baseAmount, weights);

    return PostedTransaction(
      kind: d.kind,
      amount: amount,
      baseAmount: baseAmount,
      baseRate: d.baseRate,
      postings: postings,
      splits: [
        for (var i = 0; i < splits.length; i++)
          PostedSplit(categoryId: splits[i].categoryId, amount: splits[i].amount, baseAmount: baseParts[i]),
      ],
    );
  }

  static Money _toBase(Money amount, Currency base, ExchangeRate? rate) {
    if (amount.currency == base) return amount;
    if (rate == null) throw const LedgerException(LedgerError.missingRate);
    if (rate.from != amount.currency || rate.to != base) {
      throw const LedgerException(LedgerError.rateMismatch);
    }
    return rate.convert(amount);
  }

  /// Expense, income and refund: one or more accounts share the amount.
  static List<Posting> _flowPostings(TransactionDraft d) {
    final sign = d.kind == TxKind.expense ? -1 : 1;
    var total = Money.zero(d.amount.currency);
    final out = <Posting>[];
    for (final leg in d.legs) {
      if (leg.share.currency != d.amount.currency) {
        throw const LedgerException(LedgerError.allocationMismatch, 'leg currency');
      }
      if (!leg.share.isPositive) throw const LedgerException(LedgerError.negativePart);
      total += leg.share;
      final inAccount = _accountAmount(leg);
      out.add(Posting(accountId: leg.accountId, share: leg.share, delta: sign < 0 ? -inAccount : inAccount));
    }
    if (total != d.amount) throw const LedgerException(LedgerError.allocationMismatch);
    return out;
  }

  static List<Posting> _transferPostings(TransactionDraft d) {
    if (d.legs.length != 2) throw const LedgerException(LedgerError.transferNeedsTwoLegs);
    final from = d.legs[0];
    final to = d.legs[1];
    if (from.accountId == to.accountId) {
      throw const LedgerException(LedgerError.sameAccountTransfer);
    }
    if (from.share != d.amount || to.share != d.amount) {
      throw const LedgerException(LedgerError.allocationMismatch);
    }
    return [
      Posting(accountId: from.accountId, share: from.share, delta: -_accountAmount(from)),
      Posting(accountId: to.accountId, share: to.share, delta: _accountAmount(to)),
    ];
  }

  static List<Posting> _adjustmentPostings(TransactionDraft d) {
    if (d.legs.length != 1) throw const LedgerException(LedgerError.allocationMismatch);
    final leg = d.legs.single;
    if (leg.accountCurrency != d.amount.currency) {
      throw const LedgerException(LedgerError.allocationMismatch, 'adjust in account currency');
    }
    return [Posting(accountId: leg.accountId, share: d.amount.abs(), delta: d.amount)];
  }

  static Money _accountAmount(DraftLeg leg) {
    if (leg.accountCurrency == leg.share.currency) {
      if (leg.accountAmount != null && leg.accountAmount != leg.share) {
        throw const LedgerException(LedgerError.allocationMismatch, 'same currency');
      }
      return leg.share;
    }
    final converted = leg.accountAmount;
    if (converted == null) throw const LedgerException(LedgerError.missingRate);
    if (converted.currency != leg.accountCurrency || !converted.isPositive) {
      throw const LedgerException(LedgerError.rateMismatch);
    }
    return converted;
  }

  static List<DraftSplit> _noSplits(TransactionDraft d) {
    if (d.splits.isNotEmpty) throw const LedgerException(LedgerError.splitNotAllowed);
    return const [];
  }

  static List<DraftSplit> _checkedSplits(TransactionDraft d) {
    if (d.splits.isEmpty) throw const LedgerException(LedgerError.splitRequired);
    var total = Money.zero(d.amount.currency);
    for (final s in d.splits) {
      if (s.amount.currency != d.amount.currency) {
        throw const LedgerException(LedgerError.splitMismatch, 'currency');
      }
      if (!s.amount.isPositive) throw const LedgerException(LedgerError.negativePart);
      total += s.amount;
    }
    if (total != d.amount) throw const LedgerException(LedgerError.splitMismatch);
    return d.splits;
  }

  static List<DraftSplit> _refundSplits(TransactionDraft d) {
    final ctx = d.refund;
    if (ctx == null) throw const LedgerException(LedgerError.refundWithoutOriginal);
    if (ctx.originalAmount.currency != d.amount.currency) {
      throw const LedgerException(LedgerError.refundCurrencyMismatch);
    }
    if (d.amount > ctx.refundable) throw const LedgerException(LedgerError.refundExceedsOriginal);
    if (ctx.originalSplits.isEmpty) return const [];
    final parts = allocateProportionally(d.amount, [for (final s in ctx.originalSplits) s.amount.minor]);
    return [
      for (var i = 0; i < parts.length; i++)
        if (!parts[i].isZero) DraftSplit(ctx.originalSplits[i].categoryId, parts[i]),
    ];
  }
}

/// Balance of an account (PRD §26.1): opening balance plus every posting of
/// transactions that are not in the trash.
Money accountBalance(Money opening, Iterable<Money> deltas) =>
    deltas.fold(opening, (sum, d) => sum + d);

/// A transaction as reports see it: base-currency value and date.
final class ReportEntry {
  const ReportEntry({required this.kind, required this.baseAmount, required this.date});
  final TxKind kind;
  final Money baseAmount;
  final DateTime date;
}

/// Income, expenses and net for a period (PRD §14). Transfers and
/// adjustments are not income or expenses (PRD §26.2). Refunds reduce
/// expenses.
final class PeriodTotals {
  const PeriodTotals({required this.income, required this.expenses});

  factory PeriodTotals.of(Iterable<ReportEntry> entries, Currency base) {
    var income = Money.zero(base);
    var expenses = Money.zero(base);
    for (final e in entries) {
      switch (e.kind) {
        case TxKind.income:
          income += e.baseAmount;
        case TxKind.expense:
          expenses += e.baseAmount;
        case TxKind.refund:
          expenses -= e.baseAmount;
        case TxKind.transfer:
        case TxKind.adjustment:
          break;
      }
    }
    return PeriodTotals(income: income, expenses: expenses);
  }

  final Money income;
  final Money expenses;
  Money get net => income - expenses;
}

/// A financial month that starts on [startDay] (1–28, PRD §10).
///
/// Dates are local calendar dates. Changing the start day only changes how
/// future periods are drawn: no stored transaction is modified.
final class FinancialPeriod {
  const FinancialPeriod(this.start, this.end);

  /// Start (inclusive) and end (exclusive), at local midnight.
  final DateTime start;
  final DateTime end;

  factory FinancialPeriod.containing(DateTime date, int startDay) {
    if (startDay < 1 || startDay > 28) {
      throw ArgumentError.value(startDay, 'startDay', 'must be 1..28');
    }
    var year = date.year;
    var month = date.month;
    if (date.day < startDay) {
      month -= 1;
      if (month == 0) {
        month = 12;
        year -= 1;
      }
    }
    final start = DateTime(year, month, startDay);
    final end = DateTime(year, month + 1, startDay);
    return FinancialPeriod(start, end);
  }

  bool contains(DateTime d) => !d.isBefore(start) && d.isBefore(end);

  FinancialPeriod previous() {
    final p = DateTime(start.year, start.month - 1, start.day);
    return FinancialPeriod(p, start);
  }

  FinancialPeriod next() => FinancialPeriod(end, DateTime(end.year, end.month + 1, end.day));

  @override
  bool operator ==(Object other) => other is FinancialPeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}
