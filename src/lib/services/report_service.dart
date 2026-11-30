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

  /// Доли с точностью 0,1 % по методу наибольших остатков: сумма долей
  /// ровно 100 % (BUG-02), и ни одна доля не отличается от точной
  /// больше чем на 0,1 % (BUG-07).
  static List<ReportItem> _toItems(
      Map<int, int> sums, Map<int, String> names, int total) {
    final sorted = sums.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (total == 0) return [];
    // Доли в десятых долях процента: 1000 = 100 %.
    final exact = [for (final kv in sorted) kv.value * 1000 / total];
    final tenths = [for (final e in exact) e.floor()];
    var rest = 1000 - tenths.fold<int>(0, (a, b) => a + b);
    final order = List.generate(sorted.length, (i) => i)
      ..sort((a, b) =>
          (exact[b] - tenths[b]).compareTo(exact[a] - tenths[a]));
    for (final i in order) {
      if (rest == 0) break;
      tenths[i]++;
      rest--;
    }
    return [
      for (var i = 0; i < sorted.length; i++)
        ReportItem(sorted[i].key, names[sorted[i].key] ?? Category.otherName,
            sorted[i].value, tenths[i] / 10),
    ];
  }
}
