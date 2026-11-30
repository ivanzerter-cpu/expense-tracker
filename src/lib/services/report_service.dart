import '../data/repositories.dart';
import '../models/category.dart';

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
    final list = await _expenses.query(from, to);
    final names = {
      for (final c in await _categories.getAll()) c.id!: c.name,
    };
    final sums = <int, int>{};
    for (final e in list) {
      sums[e.categoryId] = (sums[e.categoryId] ?? 0) + e.amountKop;
    }
    final total = sums.values.fold<int>(0, (a, b) => a + b);
    final items = sums.entries
        .map((kv) => ReportItem(kv.key, names[kv.key] ?? Category.otherName,
            kv.value, total == 0 ? 0 : kv.value * 100 / total))
        .toList()
      ..sort((a, b) => b.sumKop.compareTo(a.sumKop));
    return Report(from, to, total, items);
  }
}
