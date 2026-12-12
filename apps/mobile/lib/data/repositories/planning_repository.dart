import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../db/database.dart';
import '../journal.dart';
import '../models.dart';
import 'transactions_repository.dart';

enum PlanError { alreadyPaid, overpay, notFound, invalid }

class PlanException implements Exception {
  const PlanException(this.error);
  final PlanError error;

  @override
  String toString() => 'PlanException(${error.name})';
}

// ------------------------------------------------------------------ models

class Budget {
  const Budget({required this.id, required this.scope, required this.amount, this.categoryId});
  final String id;

  /// `month`, `day` or `week`.
  final String scope;
  final String? categoryId;
  final Money amount;
}

class Goal {
  const Goal({
    required this.id,
    required this.name,
    required this.target,
    required this.saved,
    required this.isEmergencyFund,
    required this.archived,
    this.deadline,
    this.emergencyMonths,
  });
  final String id;
  final String name;
  final Money target;
  final Money saved;
  final DateTime? deadline;
  final bool isEmergencyFund;
  final int? emergencyMonths;
  final bool archived;

  GoalProgress get progress => GoalProgress(target: target, saved: saved, deadline: deadline);
}

class GoalMove {
  const GoalMove({required this.id, required this.amount, required this.at, this.note});
  final String id;
  final Money amount;
  final DateTime at;
  final String? note;
}

enum DebtDirection { payable, receivable }

class Installment {
  const Installment({required this.id, required this.seq, required this.amount, required this.paid, this.dueDate});
  final String id;
  final int seq;
  final DateTime? dueDate;
  final Money amount;

  /// Paid against this installment.
  final Money paid;
  bool get settled => paid >= amount;
}

class DebtPayment {
  const DebtPayment({required this.id, required this.amount, required this.paidAt, this.installmentId, this.transactionId});
  final String id;
  final Money amount;
  final DateTime paidAt;
  final String? installmentId;
  final String? transactionId;
}

class Debt {
  const Debt({
    required this.id,
    required this.direction,
    required this.counterparty,
    required this.total,
    required this.installments,
    required this.payments,
    required this.closed,
    this.note,
  });
  final String id;
  final DebtDirection direction;
  final String counterparty;
  final Money total;
  final String? note;
  final bool closed;
  final List<Installment> installments;
  final List<DebtPayment> payments;

  Money get paid => Money.sum(payments.map((p) => p.amount), total.currency);
  Money get remaining => debtRemaining(total, payments.map((p) => p.amount));

  /// Next unpaid installment, if any.
  Installment? get nextInstallment => installments.where((i) => !i.settled).firstOrNull;
}

class Bill {
  const Bill({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.frequency,
    required this.nextDue,
    required this.active,
    this.categoryId,
    this.accountId,
  });
  final String id;
  final String name;
  final String type;
  final Money amount;
  final Frequency frequency;
  final DateTime nextDue;
  final bool active;
  final String? categoryId;
  final String? accountId;
}

class BillDue {
  const BillDue({
    required this.id,
    required this.billId,
    required this.dueDate,
    required this.amount,
    required this.status,
    this.paidAt,
    this.transactionId,
  });
  final String id;
  final String billId;
  final DateTime dueDate;
  final Money amount;

  /// due, paid or cancelled.
  final String status;
  final DateTime? paidAt;
  final String? transactionId;
}

class Recurrence {
  const Recurrence({
    required this.id,
    required this.kind,
    required this.amount,
    required this.accountId,
    required this.categoryId,
    required this.frequency,
    required this.startDate,
    required this.nextDate,
    required this.paused,
    required this.remindDaysBefore,
    this.customDays,
    this.endDate,
    this.description,
  });
  final String id;
  final TxKind kind;
  final Money amount;
  final String accountId;
  final String categoryId;
  final Frequency frequency;
  final int? customDays;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime nextDate;
  final bool paused;
  final int remindDaysBefore;
  final String? description;

  bool get ended => endDate != null && nextDate.isAfter(endDate!);
}

class PeriodClose {
  const PeriodClose({required this.id, required this.start, required this.end, required this.summary, this.reopenedAt});
  final String id;
  final DateTime start;
  final DateTime end;
  final Map<String, Object?> summary;
  final DateTime? reopenedAt;
  bool get open => reopenedAt != null;
}

/// Budgets, goals, emergency fund, debts, bills, recurring items and
/// period closing (PRD §7–§10, §20). Every change goes through the journal
/// (sync outbox + activity log) inside one database transaction.
class PlanningRepository {
  PlanningRepository(this._db, this._journal, this._txs);

  final MizanDatabase _db;
  final Journal _journal;
  final TransactionsRepository _txs;

  Future<({String id, DateTime now, Hlc hlc})> _stamp([String? id]) async =>
      (id: id ?? newId(), now: _journal.now(), hlc: await _journal.nextHlc());

  // ----------------------------------------------------------------- budgets

  Stream<List<Budget>> watchBudgets() => (_db.select(_db.budgets)..where((b) => b.deletedAt.isNull())).watch().map(
        (rows) => [
          for (final r in rows)
            Budget(id: r.id, scope: r.scope, categoryId: r.categoryId, amount: Money(r.amountMinor, Currencies.byCode(r.currency))),
        ],
      );

  /// Sets the budget for a scope and category (one per pair). A zero
  /// amount removes it.
  Future<void> setBudget({required String scope, String? categoryId, required Money amount}) {
    if (amount.isNegative || !const {'month', 'day', 'week'}.contains(scope)) {
      throw const PlanException(PlanError.invalid);
    }
    return _db.transaction(() async {
      final existing = await (_db.select(_db.budgets)
            ..where((b) =>
                b.deletedAt.isNull() &
                b.scope.equals(scope) &
                (categoryId == null ? b.categoryId.isNull() : b.categoryId.equals(categoryId))))
          .getSingleOrNull();
      final s = await _stamp(existing?.id);
      if (amount.isZero) {
        if (existing == null) return;
        await (_db.update(_db.budgets)..where((b) => b.id.equals(existing.id)))
            .write(BudgetsCompanion(deletedAt: Value(s.now), hlc: Value(s.hlc.toString())));
        await _journal.record(action: 'delete', entity: 'budget', entityId: existing.id, hlc: s.hlc, before: {'amount_minor': existing.amountMinor});
        return;
      }
      await _db.into(_db.budgets).insertOnConflictUpdate(BudgetsCompanion.insert(
            id: s.id,
            createdAt: existing?.createdAt ?? s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            scope: scope,
            categoryId: Value(categoryId),
            amountMinor: amount.minor,
            currency: amount.currency.code,
          ));
      await _journal.record(
        action: existing == null ? 'create' : 'update',
        entity: 'budget',
        entityId: s.id,
        hlc: s.hlc,
        before: existing == null ? null : {'amount_minor': existing.amountMinor},
        after: {'scope': scope, 'category_id': categoryId, 'amount_minor': amount.minor, 'currency': amount.currency.code},
      );
    });
  }

  /// Thresholds (50/80/100) newly reached for [budgetId] in the period that
  /// starts at [periodStart]. Each is returned once, then remembered.
  Future<List<int>> takeNewAlerts(String budgetId, DateTime periodStart, BudgetStatus status) {
    return _db.transaction(() async {
      final seen = await (_db.select(_db.budgetAlerts)
            ..where((a) => a.budgetId.equals(budgetId) & a.periodStart.equals(periodStart)))
          .get();
      final known = {for (final a in seen) a.threshold};
      final out = [for (final t in status.reached) if (!known.contains(t)) t];
      for (final t in out) {
        await _db.into(_db.budgetAlerts).insert(
              BudgetAlertsCompanion.insert(budgetId: budgetId, periodStart: periodStart, threshold: t),
            );
      }
      return out;
    });
  }

  // ------------------------------------------------------------------- goals

  Stream<List<Goal>> watchGoals() {
    final q = _db.select(_db.goals)..where((g) => g.deletedAt.isNull());
    return _db
        .customSelect('SELECT goal_id, SUM(amount_minor) AS total FROM goal_moves WHERE deleted_at IS NULL GROUP BY goal_id',
            readsFrom: {_db.goalMoves, _db.goals})
        .watch()
        .asyncMap((sums) async {
      final saved = {for (final r in sums) r.read<String>('goal_id'): r.read<int>('total')};
      final rows = await q.get();
      return [
        for (final r in rows)
          Goal(
            id: r.id,
            name: r.name,
            target: Money(r.targetMinor, Currencies.byCode(r.currency)),
            saved: Money(saved[r.id] ?? 0, Currencies.byCode(r.currency)),
            deadline: r.deadline,
            isEmergencyFund: r.isEmergencyFund,
            emergencyMonths: r.emergencyMonths,
            archived: r.archived,
          ),
      ];
    });
  }

  Stream<List<GoalMove>> watchGoalMoves(String goalId) => (_db.select(_db.goalMoves)
        ..where((m) => m.goalId.equals(goalId) & m.deletedAt.isNull())
        ..orderBy([(m) => OrderingTerm.desc(m.at)]))
      .watch()
      .asyncMap((rows) async {
        final goal = await (_db.select(_db.goals)..where((g) => g.id.equals(goalId))).getSingleOrNull();
        final currency = Currencies.byCode(goal?.currency ?? 'EGP');
        return [for (final r in rows) GoalMove(id: r.id, amount: Money(r.amountMinor, currency), at: r.at, note: r.note)];
      });

  Future<String> saveGoal({
    String? id,
    required String name,
    required Money target,
    DateTime? deadline,
    bool isEmergencyFund = false,
    int? emergencyMonths,
  }) {
    if (TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) == null || target.isNegative) throw const PlanException(PlanError.invalid);
    return _db.transaction(() async {
      final existing = id == null ? null : await (_db.select(_db.goals)..where((g) => g.id.equals(id))).getSingleOrNull();
      final s = await _stamp(id);
      await _db.into(_db.goals).insertOnConflictUpdate(GoalsCompanion.insert(
            id: s.id,
            createdAt: existing?.createdAt ?? s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            name: TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '',
            targetMinor: target.minor,
            currency: target.currency.code,
            deadline: Value(deadline),
            isEmergencyFund: Value(isEmergencyFund),
            emergencyMonths: Value(emergencyMonths),
          ));
      await _journal.record(
        action: existing == null ? 'create' : 'update',
        entity: 'goal',
        entityId: s.id,
        hlc: s.hlc,
        before: existing == null ? null : {'target_minor': existing.targetMinor, 'name': existing.name},
        after: {'name': TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '', 'target_minor': target.minor, 'emergency': isEmergencyFund},
      );
      return s.id;
    });
  }

  /// Earmarks money for a goal (+) or releases it (−). This does not move
  /// money between accounts (decision D5): it only reserves part of it.
  Future<void> moveGoalMoney(String goalId, Money amount, {String? note}) {
    if (amount.isZero) throw const PlanException(PlanError.invalid);
    return _db.transaction(() async {
      final s = await _stamp();
      await _db.into(_db.goalMoves).insert(GoalMovesCompanion.insert(
            id: s.id,
            createdAt: s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            goalId: goalId,
            amountMinor: amount.minor,
            at: s.now,
            note: Value(TextSanitizer.note(note)),
          ));
      await _journal.record(
        action: amount.isNegative ? 'withdraw' : 'deposit',
        entity: 'goal',
        entityId: goalId,
        hlc: s.hlc,
        after: {'amount_minor': amount.minor, 'note': note},
      );
    });
  }

  Future<void> setGoalArchived(String id, bool archived) => _db.transaction(() async {
        final s = await _stamp(id);
        await (_db.update(_db.goals)..where((g) => g.id.equals(id)))
            .write(GoalsCompanion(archived: Value(archived), updatedAt: Value(s.now), hlc: Value(s.hlc.toString())));
        await _journal.record(action: archived ? 'archive' : 'unarchive', entity: 'goal', entityId: id, hlc: s.hlc);
      });

  // ------------------------------------------------------------------- debts

  Stream<List<Debt>> watchDebts() {
    final trigger = _db.tableUpdates(TableUpdateQuery.onAllTables([_db.debts, _db.installments, _db.debtPayments]));
    return Stream<void>.value(null).asyncExpand((_) async* {
      yield await _loadDebts();
      await for (final _ in trigger) {
        yield await _loadDebts();
      }
    });
  }

  Future<List<Debt>> _loadDebts() async {
    final debts = await (_db.select(_db.debts)..where((d) => d.deletedAt.isNull())).get();
    final inst = await (_db.select(_db.installments)
          ..where((i) => i.deletedAt.isNull())
          ..orderBy([(i) => OrderingTerm(expression: i.seq)]))
        .get();
    final pays = await (_db.select(_db.debtPayments)
          ..where((p) => p.deletedAt.isNull())
          ..orderBy([(p) => OrderingTerm(expression: p.paidAt)]))
        .get();
    return [
      for (final d in debts)
        () {
          final c = Currencies.byCode(d.currency);
          final payments = [
            for (final p in pays)
              if (p.debtId == d.id)
                DebtPayment(id: p.id, amount: Money(p.amountMinor, c), paidAt: p.paidAt, installmentId: p.installmentId, transactionId: p.transactionId),
          ];
          return Debt(
            id: d.id,
            direction: DebtDirection.values.byName(d.direction),
            counterparty: d.counterparty,
            total: Money(d.totalMinor, c),
            note: d.note,
            closed: d.closed,
            payments: payments,
            installments: [
              for (final i in inst)
                if (i.debtId == d.id)
                  Installment(
                    id: i.id,
                    seq: i.seq,
                    dueDate: i.dueDate,
                    amount: Money(i.amountMinor, c),
                    paid: Money.sum(payments.where((p) => p.installmentId == i.id).map((p) => p.amount), c),
                  ),
            ],
          );
        }(),
    ];
  }

  /// Creates a debt with its installment plan (a debt without installments
  /// gets one installment for the whole amount).
  Future<String> createDebt({
    required DebtDirection direction,
    required String counterparty,
    required Money total,
    int? count,
    Money? installment,
    DateTime? firstDue,
    Frequency frequency = Frequency.monthly,
    String? note,
  }) {
    final party = TextSanitizer.clean(counterparty, maxLength: TextSanitizer.counterpartyMax);
    if (party == null) throw const PlanException(PlanError.invalid);
    final plan = planInstallments(total: total, count: count, installment: installment, firstDue: firstDue, frequency: frequency);
    return _db.transaction(() async {
      final s = await _stamp();
      await _db.into(_db.debts).insert(DebtsCompanion.insert(
            id: s.id,
            createdAt: s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            direction: direction.name,
            counterparty: party,
            totalMinor: total.minor,
            currency: total.currency.code,
            note: Value(TextSanitizer.note(note)),
          ));
      for (final p in plan) {
        final si = await _stamp();
        await _db.into(_db.installments).insert(InstallmentsCompanion.insert(
              id: si.id,
              createdAt: si.now,
              updatedAt: si.now,
              hlc: si.hlc.toString(),
              deviceId: _journal.deviceId,
              debtId: s.id,
              seq: p.seq,
              dueDate: Value(p.dueDate),
              amountMinor: p.amount.minor,
            ));
      }
      await _journal.record(
        action: 'create',
        entity: 'debt',
        entityId: s.id,
        hlc: s.hlc,
        after: {
          'direction': direction.name,
          'counterparty': party,
          'total_minor': total.minor,
          'currency': total.currency.code,
          'installments': plan.length,
        },
      );
      return s.id;
    });
  }

  /// Pays (payable) or collects (receivable) [amount] against [debtId],
  /// recording one expense or income transaction from/to [accountId].
  Future<void> recordDebtPayment({
    required String debtId,
    required Money amount,
    required String accountId,
    required Currency baseCurrency,
    String? installmentId,
    DateTime? at,
    ExchangeRate? rate,
  }) {
    return _db.transaction(() async {
      final debt = (await _loadDebts()).where((d) => d.id == debtId).firstOrNull;
      if (debt == null) throw const PlanException(PlanError.notFound);
      if (!amount.isPositive) throw const PlanException(PlanError.invalid);
      if (amount > debt.remaining) throw const PlanException(PlanError.overpay);
      final when = at ?? DateTime.now();
      final payable = debt.direction == DebtDirection.payable;
      final txId = await _txs.saveInTransaction(
        TxInput(
          kind: payable ? TxKind.expense : TxKind.income,
          amount: amount,
          occurredAt: when,
          legs: [(accountId: accountId, share: amount, accountAmount: null)],
          splits: [(categoryId: payable ? 'sys.debt_payments' : 'sys.debt_collections', amount: amount)],
          description: debt.counterparty,
          origin: 'installment',
          rate: rate,
        ),
        baseCurrency: baseCurrency,
      );
      final s = await _stamp();
      await _db.into(_db.debtPayments).insert(DebtPaymentsCompanion.insert(
            id: s.id,
            createdAt: s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            debtId: debtId,
            installmentId: Value(installmentId ?? debt.nextInstallment?.id),
            amountMinor: amount.minor,
            paidAt: when,
            transactionId: Value(txId),
          ));
      final closed = (debt.remaining - amount).isZero;
      if (closed) {
        await (_db.update(_db.debts)..where((d) => d.id.equals(debtId))).write(const DebtsCompanion(closed: Value(true)));
      }
      await _journal.record(
        action: 'pay',
        entity: 'debt',
        entityId: debtId,
        hlc: s.hlc,
        before: {'remaining_minor': debt.remaining.minor},
        after: {'paid_minor': amount.minor, 'remaining_minor': (debt.remaining - amount).minor, 'transaction_id': txId},
      );
    });
  }

  /// Undoes a payment: removes it and moves its transaction to the trash.
  Future<void> undoDebtPayment(String paymentId) => _db.transaction(() async {
        final p = await (_db.select(_db.debtPayments)..where((x) => x.id.equals(paymentId))).getSingleOrNull();
        if (p == null || p.deletedAt != null) return;
        if (p.transactionId != null) await _txs.deleteInTransaction(p.transactionId!, allowLinked: true);
        final s = await _stamp(paymentId);
        await (_db.update(_db.debtPayments)..where((x) => x.id.equals(paymentId)))
            .write(DebtPaymentsCompanion(deletedAt: Value(s.now), hlc: Value(s.hlc.toString()), transactionId: const Value(null)));
        await (_db.update(_db.debts)..where((d) => d.id.equals(p.debtId))).write(const DebtsCompanion(closed: Value(false)));
        await _journal.record(action: 'undo_pay', entity: 'debt', entityId: p.debtId, hlc: s.hlc, before: {'paid_minor': p.amountMinor});
      });

  Future<void> deleteDebt(String id) => _db.transaction(() async {
        final s = await _stamp(id);
        await (_db.update(_db.debts)..where((d) => d.id.equals(id)))
            .write(DebtsCompanion(deletedAt: Value(s.now), hlc: Value(s.hlc.toString())));
        await _journal.record(action: 'delete', entity: 'debt', entityId: id, hlc: s.hlc);
      });

  // ------------------------------------------------------------------- bills

  Stream<List<Bill>> watchBills() => (_db.select(_db.bills)
        ..where((b) => b.deletedAt.isNull())
        ..orderBy([(b) => OrderingTerm(expression: b.nextDue)]))
      .watch()
      .map((rows) => [for (final r in rows) _bill(r)]);

  Stream<List<BillDue>> watchDues({String? billId}) {
    final q = _db.select(_db.billDues)
      ..where((d) => d.deletedAt.isNull())
      ..orderBy([(d) => OrderingTerm(expression: d.dueDate)]);
    if (billId != null) q.where((d) => d.billId.equals(billId));
    return q.watch().asyncMap((rows) async {
      final bills = {for (final b in await _db.select(_db.bills).get()) b.id: b};
      return [
        for (final r in rows)
          BillDue(
            id: r.id,
            billId: r.billId,
            dueDate: r.dueDate,
            amount: Money(r.amountMinor, Currencies.byCode(bills[r.billId]?.currency ?? 'EGP')),
            status: r.status,
            paidAt: r.paidAt,
            transactionId: r.transactionId,
          ),
      ];
    });
  }

  Future<String> saveBill({
    String? id,
    required String name,
    required String type,
    required Money amount,
    required Frequency frequency,
    required DateTime nextDue,
    String? categoryId,
    String? accountId,
  }) {
    if (TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) == null || !amount.isPositive) throw const PlanException(PlanError.invalid);
    return _db.transaction(() async {
      final existing = id == null ? null : await (_db.select(_db.bills)..where((b) => b.id.equals(id))).getSingleOrNull();
      final s = await _stamp(id);
      await _db.into(_db.bills).insertOnConflictUpdate(BillsCompanion.insert(
            id: s.id,
            createdAt: existing?.createdAt ?? s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            name: TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '',
            type: type,
            amountMinor: amount.minor,
            currency: amount.currency.code,
            frequency: frequency.name,
            nextDue: nextDue,
            categoryId: Value(categoryId),
            accountId: Value(accountId),
          ));
      if (existing == null) {
        await _addDue(s.id, nextDue, amount);
      } else if (existing.amountMinor != amount.minor) {
        // Unpaid future dues follow the new amount; history keeps the old.
        await (_db.update(_db.billDues)..where((d) => d.billId.equals(s.id) & d.status.equals('due')))
            .write(BillDuesCompanion(amountMinor: Value(amount.minor)));
      }
      await _journal.record(
        action: existing == null ? 'create' : 'update',
        entity: 'bill',
        entityId: s.id,
        hlc: s.hlc,
        before: existing == null ? null : {'amount_minor': existing.amountMinor, 'next_due': existing.nextDue.toIso8601String()},
        after: {'name': TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '', 'amount_minor': amount.minor, 'frequency': frequency.name},
      );
      return s.id;
    });
  }

  Future<void> _addDue(String billId, DateTime date, Money amount) async {
    final s = await _stamp();
    await _db.into(_db.billDues).insert(
          BillDuesCompanion.insert(
            id: s.id,
            createdAt: s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            billId: billId,
            dueDate: DateTime(date.year, date.month, date.day),
            amountMinor: amount.minor,
            status: 'due',
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Pays a bill due: one expense linked to it, never twice (PRD §9).
  /// The next due date is scheduled automatically.
  Future<String> payBill({
    required String dueId,
    required String accountId,
    required Currency baseCurrency,
    Money? amount,
    DateTime? at,
    ExchangeRate? rate,
  }) {
    return _db.transaction(() async {
      final due = await (_db.select(_db.billDues)..where((d) => d.id.equals(dueId))).getSingleOrNull();
      if (due == null) throw const PlanException(PlanError.notFound);
      if (due.status != 'due') throw const PlanException(PlanError.alreadyPaid);
      final bill = await (_db.select(_db.bills)..where((b) => b.id.equals(due.billId))).getSingle();
      final value = amount ?? Money(due.amountMinor, Currencies.byCode(bill.currency));
      final when = at ?? DateTime.now();
      final txId = await _txs.saveInTransaction(
        TxInput(
          kind: TxKind.expense,
          amount: value,
          occurredAt: when,
          legs: [(accountId: accountId, share: value, accountAmount: null)],
          splits: [(categoryId: bill.categoryId ?? 'sys.bills', amount: value)],
          description: bill.name,
          origin: 'bill',
          necessity: Necessity.essential,
          rate: rate,
        ),
        baseCurrency: baseCurrency,
      );
      final s = await _stamp(dueId);
      await (_db.update(_db.billDues)..where((d) => d.id.equals(dueId))).write(BillDuesCompanion(
        status: const Value('paid'),
        paidAt: Value(when),
        transactionId: Value(txId),
        amountMinor: Value(value.minor),
        updatedAt: Value(s.now),
        hlc: Value(s.hlc.toString()),
      ));
      final frequency = Frequency.values.byName(bill.frequency);
      if (frequency != Frequency.once && bill.active) {
        final next = Schedule.next(due.dueDate, frequency, anchorDay: bill.nextDue.day);
        await (_db.update(_db.bills)..where((b) => b.id.equals(bill.id))).write(BillsCompanion(nextDue: Value(next)));
        await _addDue(bill.id, next, Money(bill.amountMinor, Currencies.byCode(bill.currency)));
      }
      await _journal.record(
        action: 'pay',
        entity: 'bill',
        entityId: bill.id,
        hlc: s.hlc,
        after: {'due_id': dueId, 'amount_minor': value.minor, 'transaction_id': txId},
      );
      return txId;
    });
  }

  /// Deletes a transaction that a bill or debt payment created, by undoing
  /// that payment: the bill becomes due again, or the amount goes back on
  /// the debt. Returns false when [txId] is not linked to either.
  Future<bool> deleteLinkedTransaction(String txId) async {
    final due = await (_db.select(_db.billDues)
          ..where((d) => d.transactionId.equals(txId) & d.status.equals('paid')))
        .getSingleOrNull();
    if (due != null) {
      await undoBillPayment(due.id);
      return true;
    }
    final payment = await (_db.select(_db.debtPayments)
          ..where((p) => p.transactionId.equals(txId) & p.deletedAt.isNull()))
        .getSingleOrNull();
    if (payment != null) {
      await undoDebtPayment(payment.id);
      return true;
    }
    return false;
  }

  /// Undoes a bill payment: the due becomes unpaid and its expense goes to
  /// the trash (restorable for 30 days).
  Future<void> undoBillPayment(String dueId) => _db.transaction(() async {
        final due = await (_db.select(_db.billDues)..where((d) => d.id.equals(dueId))).getSingleOrNull();
        if (due == null || due.status != 'paid') return;
        if (due.transactionId != null) await _txs.deleteInTransaction(due.transactionId!, allowLinked: true);
        final s = await _stamp(dueId);
        await (_db.update(_db.billDues)..where((d) => d.id.equals(dueId))).write(BillDuesCompanion(
          status: const Value('due'),
          paidAt: const Value(null),
          transactionId: const Value(null),
          hlc: Value(s.hlc.toString()),
        ));
        await _journal.record(action: 'undo_pay', entity: 'bill', entityId: due.billId, hlc: s.hlc, before: {'due_id': dueId});
      });

  /// Stops a bill. Unpaid dues are cancelled; paid expenses stay (PRD §9).
  Future<void> cancelBill(String billId) => _db.transaction(() async {
        final s = await _stamp(billId);
        await (_db.update(_db.bills)..where((b) => b.id.equals(billId)))
            .write(BillsCompanion(active: const Value(false), updatedAt: Value(s.now), hlc: Value(s.hlc.toString())));
        await (_db.update(_db.billDues)..where((d) => d.billId.equals(billId) & d.status.equals('due')))
            .write(const BillDuesCompanion(status: Value('cancelled')));
        await _journal.record(action: 'cancel', entity: 'bill', entityId: billId, hlc: s.hlc);
      });

  Bill _bill(BillRow r) => Bill(
        id: r.id,
        name: r.name,
        type: r.type,
        amount: Money(r.amountMinor, Currencies.byCode(r.currency)),
        frequency: Frequency.values.byName(r.frequency),
        nextDue: r.nextDue,
        active: r.active,
        categoryId: r.categoryId,
        accountId: r.accountId,
      );

  // -------------------------------------------------------------- recurring

  Stream<List<Recurrence>> watchRecurrences() => (_db.select(_db.recurrences)
        ..where((r) => r.deletedAt.isNull())
        ..orderBy([(r) => OrderingTerm(expression: r.nextDate)]))
      .watch()
      .map((rows) => [for (final r in rows) _recurrence(r)]);

  Future<String> saveRecurrence({
    String? id,
    required TxKind kind,
    required Money amount,
    required String accountId,
    required String categoryId,
    required Frequency frequency,
    required DateTime startDate,
    int? customDays,
    DateTime? endDate,
    String? description,
    int remindDaysBefore = 1,
  }) {
    if (!amount.isPositive || (kind != TxKind.expense && kind != TxKind.income) || frequency == Frequency.once) {
      throw const PlanException(PlanError.invalid);
    }
    if (frequency == Frequency.custom && (customDays == null || customDays < 1)) throw const PlanException(PlanError.invalid);
    return _db.transaction(() async {
      final existing = id == null ? null : await (_db.select(_db.recurrences)..where((r) => r.id.equals(id))).getSingleOrNull();
      final s = await _stamp(id);
      final start = DateTime(startDate.year, startDate.month, startDate.day);
      await _db.into(_db.recurrences).insertOnConflictUpdate(RecurrencesCompanion.insert(
            id: s.id,
            createdAt: existing?.createdAt ?? s.now,
            updatedAt: s.now,
            hlc: s.hlc.toString(),
            deviceId: _journal.deviceId,
            kind: kind.name,
            amountMinor: amount.minor,
            currency: amount.currency.code,
            accountId: accountId,
            categoryId: categoryId,
            description: Value(TextSanitizer.description(description)),
            frequency: frequency.name,
            customDays: Value(customDays),
            startDate: start,
            endDate: Value(endDate),
            nextDate: existing?.nextDate ?? start,
            paused: Value(existing?.paused ?? false),
            remindDaysBefore: Value(remindDaysBefore),
          ));
      await _journal.record(
        action: existing == null ? 'create' : 'update',
        entity: 'recurrence',
        entityId: s.id,
        hlc: s.hlc,
        after: {'kind': kind.name, 'amount_minor': amount.minor, 'frequency': frequency.name},
      );
      return s.id;
    });
  }

  Future<void> setRecurrencePaused(String id, bool paused) => _db.transaction(() async {
        final s = await _stamp(id);
        await (_db.update(_db.recurrences)..where((r) => r.id.equals(id)))
            .write(RecurrencesCompanion(paused: Value(paused), hlc: Value(s.hlc.toString()), updatedAt: Value(s.now)));
        await _journal.record(action: paused ? 'pause' : 'resume', entity: 'recurrence', entityId: id, hlc: s.hlc);
      });

  Future<void> deleteRecurrence(String id) => _db.transaction(() async {
        final s = await _stamp(id);
        await (_db.update(_db.recurrences)..where((r) => r.id.equals(id)))
            .write(RecurrencesCompanion(deletedAt: Value(s.now), hlc: Value(s.hlc.toString())));
        await _journal.record(action: 'delete', entity: 'recurrence', entityId: id, hlc: s.hlc);
      });

  /// Creates the transactions of every recurring item due up to [today].
  /// Each (item, date) runs at most once, even if called again or after a
  /// crash (PRD §7, §30). Returns how many were created.
  Future<int> runDueRecurrences({
    required DateTime today,
    required Currency baseCurrency,
    Future<ExchangeRate?> Function(Currency from)? rateFor,
  }) async {
    final day = DateTime(today.year, today.month, today.day);
    final items = await (_db.select(_db.recurrences)
          ..where((r) => r.deletedAt.isNull() & r.paused.equals(false) & r.nextDate.isSmallerOrEqualValue(day)))
        .get();
    var created = 0;
    for (final row in items) {
      final r = _recurrence(row);
      final dates = Schedule.between(r.nextDate, r.frequency, day, customDays: r.customDays, end: r.endDate, limit: 400);
      for (final date in dates) {
        final ok = await _db.transaction(() async {
          final already = await (_db.select(_db.recurrenceRuns)
                ..where((x) => x.recurrenceId.equals(r.id) & x.dueDate.equals(date)))
              .getSingleOrNull();
          final next = Schedule.next(date, r.frequency, customDays: r.customDays, anchorDay: r.startDate.day);
          if (already == null) {
            final rate = r.amount.currency == baseCurrency ? null : await rateFor?.call(r.amount.currency);
            try {
              final txId = await _txs.saveInTransaction(
                TxInput(
                  kind: r.kind,
                  amount: r.amount,
                  occurredAt: date,
                  legs: [(accountId: r.accountId, share: r.amount, accountAmount: null)],
                  splits: [(categoryId: r.categoryId, amount: r.amount)],
                  description: r.description,
                  origin: 'recurring',
                  rate: rate,
                ),
                baseCurrency: baseCurrency,
              );
              await _db.into(_db.recurrenceRuns).insert(
                    RecurrenceRunsCompanion.insert(recurrenceId: r.id, dueDate: date, transactionId: txId),
                  );
            } on Exception catch (e) {
              // Closed period, archived account or missing rate: skip this
              // date and log why, instead of blocking every later date.
              final s = await _stamp(r.id);
              await _journal.record(
                action: 'skip',
                entity: 'recurrence',
                entityId: r.id,
                hlc: s.hlc,
                after: {'date': date.toIso8601String(), 'reason': '$e'},
                sync: false,
              );
            }
          }
          await (_db.update(_db.recurrences)..where((x) => x.id.equals(r.id))).write(RecurrencesCompanion(nextDate: Value(next)));
          return already == null;
        });
        if (ok) created++;
      }
    }
    return created;
  }

  Recurrence _recurrence(RecurrenceRow r) => Recurrence(
        id: r.id,
        kind: TxKind.values.byName(r.kind),
        amount: Money(r.amountMinor, Currencies.byCode(r.currency)),
        accountId: r.accountId,
        categoryId: r.categoryId,
        frequency: Frequency.values.byName(r.frequency),
        customDays: r.customDays,
        startDate: r.startDate,
        endDate: r.endDate,
        nextDate: r.nextDate,
        paused: r.paused,
        remindDaysBefore: r.remindDaysBefore,
        description: r.description,
      );

  // ---------------------------------------------------------- period close

  Stream<List<PeriodClose>> watchCloses() => (_db.select(_db.periodCloses)
        ..where((p) => p.deletedAt.isNull())
        ..orderBy([(p) => OrderingTerm.desc(p.periodStart)]))
      .watch()
      .map((rows) => [
            for (final r in rows)
              PeriodClose(
                id: r.id,
                start: r.periodStart,
                end: r.periodEnd,
                summary: jsonDecode(r.summary) as Map<String, Object?>,
                reopenedAt: r.reopenedAt,
              ),
          ]);

  /// Closes a financial period and keeps its final summary (PRD §20).
  Future<void> closePeriod(FinancialPeriod period, Currency base) => _db.transaction(() async {
        final totals = await _txs.watchTotals(period.start, period.end, base).first;
        final categories = await _txs.categorySpending(period.start, period.end);
        final summary = {
          'currency': base.code,
          'income_minor': totals.income.minor,
          'expenses_minor': totals.expenses.minor,
          'net_minor': totals.net.minor,
          'categories': categories,
        };
        final s = await _stamp();
        await _db.into(_db.periodCloses).insert(PeriodClosesCompanion.insert(
              id: s.id,
              createdAt: s.now,
              updatedAt: s.now,
              hlc: s.hlc.toString(),
              deviceId: _journal.deviceId,
              periodStart: period.start,
              periodEnd: period.end,
              summary: jsonEncode(summary),
            ));
        await _journal.record(action: 'close', entity: 'period', entityId: s.id, hlc: s.hlc, after: summary);
      });

  /// Reopens a closed period after the user confirmed it.
  Future<void> reopenPeriod(String id) => _db.transaction(() async {
        final s = await _stamp(id);
        await (_db.update(_db.periodCloses)..where((p) => p.id.equals(id)))
            .write(PeriodClosesCompanion(reopenedAt: Value(s.now), hlc: Value(s.hlc.toString())));
        await _journal.record(action: 'reopen', entity: 'period', entityId: id, hlc: s.hlc);
      });
}
