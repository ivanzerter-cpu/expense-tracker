import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/category.dart';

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
    await db.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        is_default INTEGER NOT NULL DEFAULT 0)''');
    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount_kop INTEGER NOT NULL CHECK (amount_kop > 0),
        category_id INTEGER NOT NULL REFERENCES categories(id),
        date TEXT NOT NULL,
        comment TEXT DEFAULT '')''');
    await db.execute('CREATE INDEX idx_expenses_date ON expenses(date)');
    await db.execute(
        'CREATE INDEX idx_expenses_cat_date ON expenses(category_id, date)');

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
