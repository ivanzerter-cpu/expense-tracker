import '../models/category.dart';
import '../models/expense.dart';
import '../services/exceptions.dart';
import 'repositories.dart';

/// Хранилище в памяти: используется в ядре на день 3 и в unit-тестах.
class MemoryCategoryRepository implements CategoryRepository {
  final _items = <int, Category>{};
  int _next = 1;

  MemoryCategoryRepository();

  factory MemoryCategoryRepository.withDefaults() {
    final r = MemoryCategoryRepository();
    for (final n in Category.defaultNames) {
      final id = r._next++;
      r._items[id] = Category(id: id, name: n, isDefault: true);
    }
    return r;
  }

  @override
  Future<int> insert(Category c) async {
    if (await getByName(c.name) != null) {
      throw DataException('Такая категория уже существует');
    }
    final id = _next++;
    _items[id] = c.copyWith(id: id);
    return id;
  }

  @override
  Future<void> update(Category c) async => _items[c.id!] = c;

  @override
  Future<List<Category>> getAll() async => _items.values.toList();

  @override
  Future<Category?> getById(int id) async => _items[id];

  @override
  Future<Category?> getByName(String name) async {
    for (final c in _items.values) {
      if (c.name.toLowerCase() == name.toLowerCase()) return c;
    }
    return null;
  }

  void remove(int id) => _items.remove(id);
}

class MemoryExpenseRepository implements ExpenseRepository {
  final _items = <int, Expense>{};
  final MemoryCategoryRepository? categories;
  int _next = 1;

  MemoryExpenseRepository([this.categories]);

  @override
  Future<int> insert(Expense e) async {
    final id = _next++;
    _items[id] = e.copyWith(id: id);
    return id;
  }

  @override
  Future<void> update(Expense e) async => _items[e.id!] = e;

  @override
  Future<void> delete(int id) async => _items.remove(id);

  @override
  Future<Expense?> getById(int id) async => _items[id];

  @override
  Future<List<Expense>> query(DateTime from, DateTime to,
      {int? categoryId}) async {
    final f = Expense.dateKey(from), t = Expense.dateKey(to);
    return _items.values.where((e) {
      final d = Expense.dateKey(e.date);
      return d.compareTo(f) >= 0 &&
          d.compareTo(t) <= 0 &&
          (categoryId == null || e.categoryId == categoryId);
    }).toList();
  }

  @override
  Future<void> moveToCategory(int fromCategoryId, int toCategoryId) async {
    for (final e in _items.values.toList()) {
      if (e.categoryId == fromCategoryId) {
        _items[e.id!] = e.copyWith(categoryId: toCategoryId);
      }
    }
    categories?.remove(fromCategoryId);
  }
}
