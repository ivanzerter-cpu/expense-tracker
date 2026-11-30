import '../data/repositories.dart';
import '../models/category.dart';
import 'exceptions.dart';
import 'validator.dart';

/// Управление категориями (ФТ-4).
class CategoryService {
  final CategoryRepository _categories;
  final ExpenseRepository _expenses;

  CategoryService(this._categories, this._expenses);

  Future<List<Category>> all() async {
    final list = await _categories.getAll();
    list.sort((a, b) => a.id!.compareTo(b.id!));
    return list;
  }

  Future<Category> add(String name) async {
    final n = Validator.checkName(name);
    if (await _categories.getByName(n) != null) {
      throw ValidationException('Такая категория уже существует');
    }
    final id = await _categories.insert(Category(name: n));
    return Category(id: id, name: n);
  }

  Future<void> rename(int id, String name) async {
    final c = await _categories.getById(id);
    if (c == null) throw ValidationException('Категория не найдена');
    if (c.name == Category.otherName) {
      throw ValidationException('Категорию «Прочее» нельзя переименовать');
    }
    final n = Validator.checkName(name);
    final same = await _categories.getByName(n);
    if (same != null && same.id != id) {
      throw ValidationException('Такая категория уже существует');
    }
    await _categories.update(c.copyWith(name: n));
  }

  /// Удаление категории: её расходы переносятся в «Прочее».
  Future<void> delete(int id) async {
    final c = await _categories.getById(id);
    if (c == null) return;
    final other = await _categories.getByName(Category.otherName);
    if (other == null || other.id == id) {
      throw ValidationException('Категорию «Прочее» удалить нельзя');
    }
    await _expenses.moveToCategory(id, other.id!);
  }
}
