import 'package:drift/drift.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Accounts, AppSettings, DashboardCards, SyncOutbox])
class MizanDatabase extends _$MizanDatabase {
  MizanDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
            'CREATE INDEX idx_accounts_active ON accounts (archived, deleted_at, sort_order)',
          );
          await customStatement(
            'CREATE INDEX idx_outbox_pending ON sync_outbox (sent_at, created_at)',
          );
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
