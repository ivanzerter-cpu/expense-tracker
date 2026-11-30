import '../data/repositories.dart';
import '../models/expense.dart';
import 'exceptions.dart';
import 'validator.dart';

/// Учёт расходов: создание, изменение, удаление, список за период (ФТ-1 - ФТ-3).
class ExpenseService {
  final ExpenseRepository _expenses;
  final CategoryRepository _categories;

  ExpenseService(this._expenses, this._categories);

  Future<Expense> add(String amountText, int categoryId, DateTime date,
      {String comment = ''}) async {
    final e = await _build(null, amountText, categoryId, date, comment);
    final id = await _expenses.insert(e);
    return e.copyWith(id: id);
  }

  Future<Expense> edit(int id, String amountText, int categoryId, DateTime date,
      {String comment = ''}) async {
    if (await _expenses.getById(id) == null) {
      throw ValidationException('Запись не найдена');
    }
    final e = await _build(id, amountText, categoryId, date, comment);
    await _expenses.update(e);
    return e;
  }

  Future<void> delete(int id) => _expenses.delete(id);

  /// Список за период, новые сверху.
  Future<List<Expense>> list(DateTime from, DateTime to,
      {int? categoryId}) async {
    final items = await _expenses.query(from, to, categoryId: categoryId);
    items.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : (b.id ?? 0).compareTo(a.id ?? 0);
    });
    return items;
  }

  static int total(List<Expense> items) =>
      items.fold(0, (sum, e) => sum + e.amountKop);

  Future<Expense> _build(int? id, String amountText, int categoryId,
      DateTime date, String comment) async {
    final amount = Validator.parseAmount(amountText);
    Validator.checkDate(date);
    if (await _categories.getById(categoryId) == null) {
      throw ValidationException('Категория не найдена');
    }
    return Expense(
      id: id,
      amountKop: amount,
      categoryId: categoryId,
      date: DateTime(date.year, date.month, date.day),
      comment: comment.trim(),
    );
  }
}
