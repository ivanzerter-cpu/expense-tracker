import '../models/category.dart';
import '../models/expense.dart';

/// Интерфейс хранилища расходов (save, load, search, delete).
abstract class ExpenseRepository {
  Future<int> insert(Expense e);
  Future<void> update(Expense e);
  Future<void> delete(int id);
  Future<Expense?> getById(int id);

  /// Расходы за период включительно, при необходимости одной категории.
  Future<List<Expense>> query(DateTime from, DateTime to, {int? categoryId});

  /// Перенос всех расходов категории в другую и удаление исходной категории.
  Future<void> moveToCategory(int fromCategoryId, int toCategoryId);
}

/// Интерфейс хранилища категорий.
abstract class CategoryRepository {
  Future<int> insert(Category c);
  Future<void> update(Category c);
  Future<List<Category>> getAll();
  Future<Category?> getById(int id);
  Future<Category?> getByName(String name);
}
