import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import 'db_schema.dart';

/// Открытие БД SQLite, создание схемы и первоначальное заполнение.
class DatabaseHelper {
  static const _name = 'expenses.db';
  static const _version = 1;
  static Database? _db;

  static Future<Database> open() async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    _db = await openDatabase(
      join(dir, _name),
      version: _version,
      // Внешние ключи в SQLite по умолчанию выключены.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create,
    );
    return _db!;
  }

  static Future<void> _create(Database db, int version) async {
    await db.execute(DbSchema.createCategories);
    await db.execute(DbSchema.createExpenses);
    for (final sql in DbSchema.indexes) {
      await db.execute(sql);
    }

    final batch = db.batch();
    for (final n in Category.defaultNames) {
      batch.insert('categories', {'name': n, 'is_default': 1});
    }
    await batch.commit(noResult: true);
  }

  static Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
