import '../data/repositories.dart';
import '../models/category.dart';
import '../models/expense.dart';

class ReportItem {
  final int categoryId;
  final String category;
  final int sumKop;
  final double percent;

  ReportItem(this.categoryId, this.category, this.sumKop, this.percent);
}

class Report {
  final DateTime from;
  final DateTime to;
  final int totalKop;
  final List<ReportItem> items;

  Report(this.from, this.to, this.totalKop, this.items);

  bool get isEmpty => items.isEmpty;
}

/// Отчёт за период: общая сумма, сумма и доля по категориям (ФТ-5).
class ReportService {
  final ExpenseRepository _expenses;
  final CategoryRepository _categories;

  ReportService(this._expenses, this._categories);

  Future<Report> buildReport(DateTime from, DateTime to) async {
    final sums = _groupByCategory(await _expenses.query(from, to));
    final names = {
      for (final c in await _categories.getAll()) c.id!: c.name,
    };
    final total = sums.values.fold<int>(0, (a, b) => a + b);
    return Report(from, to, total, _toItems(sums, names, total));
  }

  static Map<int, int> _groupByCategory(List<Expense> list) {
    final sums = <int, int>{};
    for (final e in list) {
      sums[e.categoryId] = (sums[e.categoryId] ?? 0) + e.amountKop;
    }
    return sums;
  }

  /// Доли округляются до 0,1 %; последней категории достаётся остаток,
  /// чтобы сумма долей всегда была ровно 100 % (BUG-02).
  static List<ReportItem> _toItems(
      Map<int, int> sums, Map<int, String> names, int total) {
    final sorted = sums.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final items = <ReportItem>[];
    var used = 0.0;
    for (var i = 0; i < sorted.length; i++) {
      final kv = sorted[i];
      final pct = i == sorted.length - 1
          ? 100 - used
          : (kv.value * 1000 / total).roundToDouble() / 10;
      used += pct;
      items.add(ReportItem(
          kv.key, names[kv.key] ?? Category.otherName, kv.value, pct));
    }
    return items;
  }
}
