import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../data/csv_exporter.dart';
import '../models/category.dart';
import '../models/expense.dart';
import '../services/category_service.dart';
import '../services/expense_service.dart';
import '../services/report_service.dart';

/// Состояние приложения: выбранный период, фильтр, список, отчёт.
/// Экраны подписываются на изменения через provider.
class ExpenseController extends ChangeNotifier {
  final ExpenseService expenses;
  final CategoryService categoriesService;
  final ReportService reports;
  final CsvExporter exporter;

  ExpenseController(
      this.expenses, this.categoriesService, this.reports, this.exporter) {
    final now = DateTime.now();
    from = DateTime(now.year, now.month, 1);
    to = DateTime(now.year, now.month + 1, 0);
  }

  late DateTime from;
  late DateTime to;
  int? categoryFilter;
  List<Expense> items = [];
  List<Category> categories = [];
  Report? report;
  bool loading = false;

  int get total => ExpenseService.total(items);

  String categoryName(int id) => categories
      .firstWhere((c) => c.id == id,
          orElse: () => const Category(name: Category.otherName))
      .name;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    categories = await categoriesService.all();
    items = await expenses.list(from, to, categoryId: categoryFilter);
    report = await reports.buildReport(from, to);
    loading = false;
    notifyListeners();
  }

  Future<void> setPeriod(DateTime f, DateTime t) async {
    from = f;
    to = t;
    await load();
  }

  Future<void> setCategoryFilter(int? id) async {
    categoryFilter = id;
    await load();
  }

  Future<void> add(String amount, int categoryId, DateTime date,
      {String comment = ''}) async {
    await expenses.add(amount, categoryId, date, comment: comment);
    await load();
  }

  Future<void> edit(int id, String amount, int categoryId, DateTime date,
      {String comment = ''}) async {
    await expenses.edit(id, amount, categoryId, date, comment: comment);
    await load();
  }

  Future<void> delete(int id) async {
    await expenses.delete(id);
    await load();
  }

  Future<void> addCategory(String name) async {
    await categoriesService.add(name);
    await load();
  }

  Future<void> renameCategory(int id, String name) async {
    await categoriesService.rename(id, name);
    await load();
  }

  Future<void> deleteCategory(int id) async {
    await categoriesService.delete(id);
    if (categoryFilter == id) categoryFilter = null;
    await load();
  }

  /// Экспорт за период в CSV, возвращает путь к файлу.
  Future<String> exportCsv() async {
    final all = await expenses.list(from, to);
    final names = {for (final c in categories) c.id!: c.name};
    final file = await exporter.export(all, names, from, to);
    return file.path;
  }
}
