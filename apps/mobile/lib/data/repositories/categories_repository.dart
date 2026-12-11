import 'package:drift/drift.dart';
import 'package:mizan_core/mizan_core.dart';

import '../db/database.dart';
import '../journal.dart';
import '../models.dart';

class CategoryInUseException implements Exception {
  const CategoryInUseException();
}

class CategoriesRepository {
  CategoriesRepository(this._db, this._journal);

  final MizanDatabase _db;
  final Journal _journal;

  Stream<List<Category>> watchAll({bool includeArchived = false}) {
    final q = _db.select(_db.categories)
      ..where((c) => c.deletedAt.isNull())
      ..orderBy([(c) => OrderingTerm(expression: c.sortOrder), (c) => OrderingTerm(expression: c.createdAt)]);
    if (!includeArchived) q.where((c) => c.archived.equals(false));
    return q.watch().map((rows) => rows.map(toModel).toList());
  }

  Future<List<Category>> all() async {
    final rows = await (_db.select(_db.categories)..where((c) => c.deletedAt.isNull())).get();
    return rows.map(toModel).toList();
  }

  Future<String> create({
    required CategoryKind kind,
    required String name,
    String? parentId,
    String icon = 'category',
  }) {
    final trimmed = TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '';
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'must not be empty');
    return _db.transaction(() async {
      final id = newId();
      final now = _journal.now();
      final hlc = await _journal.nextHlc();
      await _db.into(_db.categories).insert(CategoriesCompanion.insert(
            id: id,
            createdAt: now,
            updatedAt: now,
            hlc: hlc.toString(),
            deviceId: _journal.deviceId,
            kind: kind.name,
            parentId: Value(parentId),
            nameAr: trimmed,
            nameEn: trimmed,
            icon: Value(icon),
            sortOrder: const Value(1000),
          ));
      await _journal.record(
        action: 'create',
        entity: 'category',
        entityId: id,
        hlc: hlc,
        after: {'kind': kind.name, 'name': trimmed, 'parent_id': parentId},
      );
      return id;
    });
  }

  /// Renames a category. A built-in category keeps both language names
  /// in sync with what the user typed.
  Future<void> rename(String id, String name) {
    final trimmed = TextSanitizer.clean(name, maxLength: TextSanitizer.nameMax) ?? '';
    if (trimmed.isEmpty) throw ArgumentError.value(name, 'name', 'must not be empty');
    return _db.transaction(() async {
      final row = await (_db.select(_db.categories)..where((c) => c.id.equals(id))).getSingle();
      final hlc = await _journal.nextHlc();
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(
        nameAr: Value(trimmed),
        nameEn: Value(trimmed),
        updatedAt: Value(_journal.now()),
        hlc: Value(hlc.toString()),
        version: Value(row.version + 1),
      ));
      await _journal.record(
        action: 'update',
        entity: 'category',
        entityId: id,
        hlc: hlc,
        before: {'name_ar': row.nameAr, 'name_en': row.nameEn},
        after: {'name': trimmed},
      );
    });
  }

  Future<void> setArchived(String id, bool archived) {
    return _db.transaction(() async {
      final hlc = await _journal.nextHlc();
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(
        archived: Value(archived),
        updatedAt: Value(_journal.now()),
        hlc: Value(hlc.toString()),
      ));
      await _journal.record(
        action: archived ? 'archive' : 'unarchive',
        entity: 'category',
        entityId: id,
        hlc: hlc,
        after: {'archived': archived},
      );
    });
  }

  /// Deletes a category only when nothing uses it (PRD §30). Otherwise it
  /// must be archived, so past transactions keep their category.
  Future<void> delete(String id) {
    return _db.transaction(() async {
      final used = await (_db.select(_db.splits)..where((s) => s.categoryId.equals(id))..limit(1)).get();
      final children = await (_db.select(_db.categories)
            ..where((c) => c.parentId.equals(id) & c.deletedAt.isNull())
            ..limit(1))
          .get();
      final inBudget = await (_db.select(_db.budgets)
            ..where((b) => b.categoryId.equals(id) & b.deletedAt.isNull())
            ..limit(1))
          .get();
      if (used.isNotEmpty || children.isNotEmpty || inBudget.isNotEmpty) {
        throw const CategoryInUseException();
      }
      final hlc = await _journal.nextHlc();
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(CategoriesCompanion(
        deletedAt: Value(_journal.now()),
        hlc: Value(hlc.toString()),
      ));
      await _journal.record(action: 'delete', entity: 'category', entityId: id, hlc: hlc);
    });
  }

  static Category toModel(CategoryRow r) => Category(
        id: r.id,
        kind: CategoryKind.values.asNameMap()[r.kind] ?? CategoryKind.expense,
        nameAr: r.nameAr,
        nameEn: r.nameEn,
        icon: r.icon,
        archived: r.archived,
        parentId: r.parentId,
        systemKey: r.systemKey,
      );
}
