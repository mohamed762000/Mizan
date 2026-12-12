import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/journal.dart';
import 'package:mizan/data/models.dart';
import 'package:mizan/data/repositories/accounts_repository.dart';
import 'package:mizan/data/repositories/categories_repository.dart';
import 'package:mizan/data/repositories/rates_repository.dart';
import 'package:mizan/data/repositories/transactions_repository.dart';
import 'package:mizan/data/sync_stamp.dart';
import 'package:mizan_core/mizan_core.dart';
import 'package:sqlite3/sqlite3.dart';

import 'helpers.dart';

const egp = Currencies.egp;
const usd = Currencies.usd;
Money e(int m) => Money(m, egp);
Money u(int m) => Money(m, usd);

/// Fake data only (PRD §32.13).
void main() {
  late MizanDatabase db;
  late DateTime now;
  late Journal journal;
  late AccountsRepository accounts;
  late TransactionsRepository txs;
  late String cash;
  late String bank;

  setUp(() async {
    db = memoryDatabase();
    now = DateTime.utc(2026, 6, 15, 12);
    journal = Journal(db, SyncStamp(db, 'dev'), clock: () => now);
    accounts = AccountsRepository(db, journal);
    txs = TransactionsRepository(db, journal);
    cash = (await accounts.create(name: 'Cash', type: AccountType.cash, openingBalance: e(100000))).id;
    bank = (await accounts.create(name: 'Bank', type: AccountType.bank, openingBalance: e(500000))).id;
  });
  tearDown(() => db.close());

  Future<Map<String, Money>> balances() async {
    final totals = await txs.watchPostingTotals().first;
    final rows = await db.select(db.accounts).get();
    return {
      for (final a in rows)
        a.id: accountBalance(Money(a.openingBalanceMinor, Currencies.byCode(a.currency)),
            [if (totals[a.id] != null) Money(totals[a.id]!, Currencies.byCode(a.currency))]),
    };
  }

  TxInput expense(int amount, {String? account, DateTime? at, String category = 'sys.food', String? id}) => TxInput(
        id: id,
        kind: TxKind.expense,
        amount: e(amount),
        occurredAt: at ?? DateTime(2026, 6, 10),
        legs: [(accountId: account ?? cash, share: e(amount), accountAmount: null)],
        splits: [(categoryId: category, amount: e(amount))],
      );

  test('built-in categories are seeded once', () async {
    final rows = await db.select(db.categories).get();
    expect(rows.where((c) => c.id == 'sys.salary'), hasLength(1));
    await db.seedDefaultCategories();
    expect(await db.select(db.categories).get(), hasLength(rows.length));
  });

  test('expense reduces the right account once; income increases it once', () async {
    await txs.save(expense(15000), baseCurrency: egp);
    await txs.save(
      TxInput(
        kind: TxKind.income,
        amount: e(300000),
        occurredAt: DateTime(2026, 6, 1),
        legs: [(accountId: bank, share: e(300000), accountAmount: null)],
        splits: [(categoryId: 'sys.salary', amount: e(300000))],
      ),
      baseCurrency: egp,
    );
    final b = await balances();
    expect(b[cash], e(85000));
    expect(b[bank], e(800000));
    final totals = await txs.watchTotals(DateTime(2026, 6), DateTime(2026, 7), egp).first;
    expect(totals.income, e(300000));
    expect(totals.expenses, e(15000));
  });

  test('a failed save writes nothing (atomic)', () async {
    final before = await db.select(db.syncOutbox).get();
    final bad = TxInput(
      kind: TxKind.expense,
      amount: e(100),
      occurredAt: DateTime(2026, 6, 1),
      legs: [(accountId: cash, share: e(100), accountAmount: null)],
      splits: [(categoryId: 'sys.food', amount: e(90))],
    );
    await expectLater(txs.save(bad, baseCurrency: egp), throwsA(isA<LedgerException>()));
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.syncOutbox).get(), hasLength(before.length));
  });

  test('transfer moves money and is not income or expense', () async {
    await txs.save(
      TxInput(
        kind: TxKind.transfer,
        amount: e(20000),
        occurredAt: DateTime(2026, 6, 3),
        legs: [
          (accountId: bank, share: e(20000), accountAmount: null),
          (accountId: cash, share: e(20000), accountAmount: null),
        ],
      ),
      baseCurrency: egp,
    );
    final b = await balances();
    expect(b[bank], e(480000));
    expect(b[cash], e(120000));
    final totals = await txs.watchTotals(DateTime(2026, 6), DateTime(2026, 7), egp).first;
    expect(totals.income, e(0));
    expect(totals.expenses, e(0));
  });

  test('editing changes the date and the amount without duplicating', () async {
    final id = await txs.save(expense(10000), baseCurrency: egp);
    await txs.save(expense(12000, id: id, at: DateTime(2026, 5, 20)), baseCurrency: egp);
    expect(await db.select(db.transactions).get(), hasLength(1));
    expect((await balances())[cash], e(88000));
    final june = await txs.watchTotals(DateTime(2026, 6), DateTime(2026, 7), egp).first;
    final may = await txs.watchTotals(DateTime(2026, 5), DateTime(2026, 6), egp).first;
    expect(june.expenses, e(0));
    expect(may.expenses, e(12000));
  });

  test('refunds are linked, capped and reduce expenses', () async {
    final id = await txs.save(expense(10000), baseCurrency: egp);
    TxInput refund(int amount) => TxInput(
          kind: TxKind.refund,
          amount: e(amount),
          occurredAt: DateTime(2026, 6, 12),
          legs: [(accountId: cash, share: e(amount), accountAmount: null)],
          parentId: id,
        );
    await txs.save(refund(6000), baseCurrency: egp);
    await expectLater(txs.save(refund(4001), baseCurrency: egp), throwsA(isA<LedgerException>()));
    await txs.save(refund(4000), baseCurrency: egp);
    expect((await balances())[cash], e(100000));
    final totals = await txs.watchTotals(DateTime(2026, 6), DateTime(2026, 7), egp).first;
    expect(totals.expenses, e(0));
    expect(await txs.categorySpending(DateTime(2026, 6), DateTime(2026, 7)), {'sys.food': 0});
  });

  test('tip is a separate expense linked to its parent', () async {
    final id = await txs.saveExpenseWithTip(expense(20000), e(1500), baseCurrency: egp);
    final children = await txs.watchChildren(id).first;
    expect(children.single.isTip, isTrue);
    expect(children.single.splits.single.categoryId, 'sys.tips');
    expect((await balances())[cash], e(78500));
  });

  test('trash: delete removes the effect, restore brings it back, purge is final', () async {
    final id = await txs.saveExpenseWithTip(expense(20000), e(1000), baseCurrency: egp);
    await txs.delete(id);
    expect((await balances())[cash], e(100000));
    expect(await txs.watchTrash().first, hasLength(2));

    await txs.restore(id);
    expect((await balances())[cash], e(79000));

    await txs.delete(id);
    await txs.purge(id);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.postings).get(), isEmpty);
    expect(await db.select(db.splits).get(), isEmpty);
  });

  test('items older than 30 days are purged automatically', () async {
    final id = await txs.save(expense(500), baseCurrency: egp);
    await txs.delete(id);
    now = now.add(const Duration(days: 29));
    expect(await txs.purgeExpired(), 0);
    now = now.add(const Duration(days: 2));
    expect(await txs.purgeExpired(), 1);
    expect(await db.select(db.transactions).get(), isEmpty);
  });

  test('restoring a refund that would exceed the original is refused', () async {
    final id = await txs.save(expense(10000), baseCurrency: egp);
    TxInput refund(int amount) => TxInput(
          kind: TxKind.refund,
          amount: e(amount),
          occurredAt: DateTime(2026, 6, 12),
          legs: [(accountId: cash, share: e(amount), accountAmount: null)],
          parentId: id,
        );
    final first = await txs.save(refund(7000), baseCurrency: egp);
    await txs.delete(first);
    await txs.save(refund(5000), baseCurrency: egp);
    await expectLater(txs.restore(first), throwsA(isA<TxException>()));
  });

  test('foreign currency keeps original amount and historical rate', () async {
    final rates = RatesRepository(db, journal);
    await rates.addManual(usd, egp, Decimal.parse('48.5'));
    final rate = await rates.latest(usd, egp);
    final id = await txs.save(
      TxInput(
        kind: TxKind.expense,
        amount: u(1000),
        occurredAt: DateTime(2026, 6, 5),
        legs: [(accountId: bank, share: u(1000), accountAmount: e(48700))],
        splits: [(categoryId: 'sys.shopping', amount: u(1000))],
        rate: rate,
      ),
      baseCurrency: egp,
    );
    await rates.addManual(usd, egp, Decimal.parse('55'));
    final saved = (await txs.byId(id))!;
    expect(saved.amount, u(1000));
    expect(saved.baseAmount, e(48500));
    expect(saved.rate, '48.5');
    expect((await balances())[bank], e(451300));
    expect((await rates.latest(egp, usd))!.rate, greaterThan(Decimal.zero));
  });

  test('archived accounts cannot get new transactions but keep history', () async {
    await txs.save(expense(1000), baseCurrency: egp);
    await accounts.setArchived(cash, true);
    await expectLater(txs.save(expense(500), baseCurrency: egp), throwsA(isA<TxException>()));
    expect((await balances())[cash], e(99000));
  });

  test('a category used by transactions cannot be deleted', () async {
    final cats = CategoriesRepository(db, journal);
    final id = await cats.create(kind: CategoryKind.expense, name: 'Pets');
    await txs.save(expense(300, category: id), baseCurrency: egp);
    await expectLater(cats.delete(id), throwsA(isA<CategoryInUseException>()));
    final unused = await cats.create(kind: CategoryKind.expense, name: 'Unused');
    await cats.delete(unused);
  });

  test('upgrading a v1 database keeps accounts and adds the new tables', () async {
    final raw = sqlite3.openInMemory();
    raw.execute('''
      CREATE TABLE accounts (id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
        hlc TEXT NOT NULL, device_id TEXT NOT NULL, deleted_at INTEGER NULL, version INTEGER NOT NULL DEFAULT 1,
        name TEXT NOT NULL, type TEXT NOT NULL, currency TEXT NOT NULL, opening_balance_minor INTEGER NOT NULL DEFAULT 0,
        archived INTEGER NOT NULL DEFAULT 0, sort_order INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE app_settings (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
      CREATE TABLE dashboard_cards (card_id TEXT NOT NULL PRIMARY KEY, position INTEGER NOT NULL, visible INTEGER NOT NULL DEFAULT 1);
      CREATE TABLE sync_outbox (op_id TEXT NOT NULL PRIMARY KEY, entity TEXT NOT NULL, entity_id TEXT NOT NULL,
        hlc TEXT NOT NULL, payload TEXT NOT NULL, created_at INTEGER NOT NULL, sent_at INTEGER NULL);
      INSERT INTO accounts (id, created_at, updated_at, hlc, device_id, name, type, currency, opening_balance_minor)
        VALUES ('old', 0, 0, 'h', 'd', 'Old wallet', 'cash', 'EGP', 4200);
      PRAGMA user_version = 1;
    ''');
    final upgraded = MizanDatabase(NativeDatabase.opened(raw));
    addTearDown(upgraded.close);
    final rows = await upgraded.select(upgraded.accounts).get();
    expect(rows.single.openingBalanceMinor, 4200);
    expect(await upgraded.select(upgraded.categories).get(), isNotEmpty);
    expect(await upgraded.select(upgraded.transactions).get(), isEmpty);
  });

  test('upgrading a v3 database deletes the removed period closes', () async {
    final raw = sqlite3.openInMemory();
    final fresh = MizanDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await fresh.select(fresh.accounts).get();
    await fresh.close();
    raw.execute('''
      CREATE TABLE period_closes (id TEXT NOT NULL PRIMARY KEY, period_start INTEGER NOT NULL,
        period_end INTEGER NOT NULL, summary TEXT NOT NULL, reopened_at INTEGER NULL);
      INSERT INTO period_closes VALUES ('p1', 0, 1, '{}', NULL);
      PRAGMA user_version = 3;
    ''');
    final upgraded = MizanDatabase(NativeDatabase.opened(raw));
    addTearDown(upgraded.close);
    await upgraded.select(upgraded.accounts).get();
    final left = await upgraded
        .customSelect("SELECT name FROM sqlite_master WHERE name = 'period_closes'")
        .get();
    expect(left, isEmpty);
  });

  test('upgrading a v2 database deletes the removed activity log', () async {
    final raw = sqlite3.openInMemory();
    final fresh = MizanDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false));
    await fresh.select(fresh.accounts).get();
    await fresh.close();
    raw.execute('''
      CREATE TABLE activity_log (id TEXT NOT NULL PRIMARY KEY, at INTEGER NOT NULL, action TEXT NOT NULL,
        entity TEXT NOT NULL, entity_id TEXT NOT NULL, before TEXT NULL, after TEXT NULL);
      INSERT INTO activity_log VALUES ('a1', 0, 'update', 'account', 'x', '{"name":"old"}', '{"name":"new"}');
      PRAGMA user_version = 2;
    ''');
    final upgraded = MizanDatabase(NativeDatabase.opened(raw));
    addTearDown(upgraded.close);
    await upgraded.select(upgraded.accounts).get();
    final left = await upgraded
        .customSelect("SELECT name FROM sqlite_master WHERE name = 'activity_log'")
        .get();
    expect(left, isEmpty);
    expect(await upgraded.select(upgraded.categories).get(), isNotEmpty);
  });
}
