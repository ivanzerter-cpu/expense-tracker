import 'dart:developer';

import 'package:sqflite/sqflite.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../services/exceptions.dart';
import 'database_helper.dart';
import 'repositories.dart';

/// Единая обработка ошибок БД: исключения sqflite превращаются в понятные сообщения.
Future<T> _guard<T>(Future<T> Function() body) async {
  try {
    return await body();
  } on DatabaseException catch (e) {
    log('DB error: $e', name: 'db');
    if (e.isUniqueConstraintError()) {
      throw DataException('Такая запись уже существует');
    }
    throw DataException('Ошибка базы данных, повторите действие');
  }
}

class SqliteExpenseRepository implements ExpenseRepository {
  Future<Database> get _db => DatabaseHelper.open();

  @override
  Future<int> insert(Expense e) => _guard(() async =>
      (await _db).insert('expenses', e.toMap()..remove('id')));

  @override
  Future<void> update(Expense e) => _guard(() async {
        await (await _db).update('expenses', e.toMap()..remove('id'),
            where: 'id = ?', whereArgs: [e.id]);
      });

  @override
  Future<void> delete(int id) => _guard(() async {
        await (await _db).delete('expenses', where: 'id = ?', whereArgs: [id]);
      });

  @override
  Future<Expense?> getById(int id) => _guard(() async {
        final rows = await (await _db)
            .query('expenses', where: 'id = ?', whereArgs: [id], limit: 1);
        return rows.isEmpty ? null : Expense.fromMap(rows.first);
      });

  @override
  Future<List<Expense>> query(DateTime from, DateTime to, {int? categoryId}) =>
      _guard(() async {
        // Параметризованный запрос; даты сравниваются как строки ГГГГ-ММ-ДД.
        final where = StringBuffer('date BETWEEN ? AND ?');
        final args = <Object>[Expense.dateKey(from), Expense.dateKey(to)];
        if (categoryId != null) {
          where.write(' AND category_id = ?');
          args.add(categoryId);
        }
        final rows = await (await _db).query('expenses',
            where: where.toString(),
            whereArgs: args,
            orderBy: 'date DESC, id DESC');
        return rows.map(Expense.fromMap).toList();
      });

  @override
  Future<void> moveToCategory(int fromCategoryId, int toCategoryId) =>
      _guard(() async {
        await (await _db).transaction((txn) async {
          await txn.update('expenses', {'category_id': toCategoryId},
              where: 'category_id = ?', whereArgs: [fromCategoryId]);
          await txn.delete('categories',
              where: 'id = ?', whereArgs: [fromCategoryId]);
        });
      });

  /// Итоги по категориям считаются в SQL, в память попадают только суммы.
  Future<Map<int, int>> sumsByCategory(DateTime from, DateTime to) =>
      _guard(() async {
        final rows = await (await _db).rawQuery(
            'SELECT category_id, SUM(amount_kop) AS s FROM expenses '
            'WHERE date BETWEEN ? AND ? GROUP BY category_id',
            [Expense.dateKey(from), Expense.dateKey(to)]);
        return {for (final r in rows) r['category_id'] as int: r['s'] as int};
      });
}

class SqliteCategoryRepository implements CategoryRepository {
  Future<Database> get _db => DatabaseHelper.open();

  @override
  Future<int> insert(Category c) => _guard(() async =>
      (await _db).insert('categories', c.toMap()..remove('id')));

  @override
  Future<void> update(Category c) => _guard(() async {
        await (await _db).update('categories', {'name': c.name},
            where: 'id = ?', whereArgs: [c.id]);
      });

  @override
  Future<List<Category>> getAll() => _guard(() async =>
      (await (await _db).query('categories', orderBy: 'id'))
          .map(Category.fromMap)
          .toList());

  @override
  Future<Category?> getById(int id) => _guard(() async {
        final rows = await (await _db)
            .query('categories', where: 'id = ?', whereArgs: [id], limit: 1);
        return rows.isEmpty ? null : Category.fromMap(rows.first);
      });

  @override
  Future<Category?> getByName(String name) => _guard(() async {
        final rows = await (await _db).query('categories',
            where: 'name = ? COLLATE NOCASE', whereArgs: [name], limit: 1);
        return rows.isEmpty ? null : Category.fromMap(rows.first);
      });
}
