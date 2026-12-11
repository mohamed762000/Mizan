import 'package:drift/drift.dart';

/// Columns every synced record carries (Phase 0 §5.1), so sync can be added
/// in Phase 6 without migrating user data.
mixin SyncedRecord on Table {
  /// UUIDv7 created on the device.
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Hybrid logical clock of the last change.
  TextColumn get hlc => text()();
  TextColumn get deviceId => text()();

  /// Soft delete: set when moved to the trash.
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cash, bank accounts, wallets and cards (PRD §5).
@DataClassName('AccountRow')
class Accounts extends Table with SyncedRecord {
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// One of `AccountType` names.
  TextColumn get type => text()();
  TextColumn get currency => text().withLength(min: 3, max: 3)();

  /// Opening balance in minor units (never floating point).
  IntColumn get openingBalanceMinor => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Device-local preferences (language, theme, lock...). Not synced.
@DataClassName('SettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Order and visibility of dashboard cards (PRD §4). Not synced.
@DataClassName('DashboardCardRow')
class DashboardCards extends Table {
  TextColumn get cardId => text()();
  IntColumn get position => integer()();
  BoolColumn get visible => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {cardId};
}

/// Outbox of local changes waiting to be encrypted and uploaded (Phase 6).
/// Written in the same transaction as the change itself.
@DataClassName('OutboxRow')
class SyncOutbox extends Table {
  TextColumn get opId => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();
  TextColumn get hlc => text()();

  /// JSON snapshot of the record after the change.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get sentAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {opId};
}
