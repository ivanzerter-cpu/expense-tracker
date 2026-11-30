import 'package:expense_tracker/data/csv_exporter.dart';
import 'package:expense_tracker/data/memory_repository.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/services/exceptions.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:expense_tracker/services/money_format.dart';
import 'package:expense_tracker/services/report_service.dart';
import 'package:expense_tracker/services/validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final nov1 = DateTime(2026, 11, 1), nov30 = DateTime(2026, 11, 30);

  group('Validator.parseAmount', () {
    test('рубли и копейки', () => expect(Validator.parseAmount('250,5'), 25050));
    test('точка как разделитель', () => expect(Validator.parseAmount('10.05'), 1005));
    test('ноль запрещён', () => expect(
        () => Validator.parseAmount('0'), throwsA(isA<ValidationException>())));
    test('3 знака после запятой', () => expect(
        () => Validator.parseAmount('1,555'), throwsA(isA<ValidationException>())));
    test('пустая строка', () => expect(
        () => Validator.parseAmount('  '), throwsA(isA<ValidationException>())));
  });

  group('ReportService', () {
    late MemoryCategoryRepository cat;
    late MemoryExpenseRepository exp;
    setUp(() {
      cat = MemoryCategoryRepository.withDefaults();
      exp = MemoryExpenseRepository(cat);
    });

    test('итог и доли по категориям', () async {
      await exp.insert(Expense(amountKop: 30000, categoryId: 1, date: DateTime(2026, 11, 3)));
      await exp.insert(Expense(amountKop: 10000, categoryId: 2, date: DateTime(2026, 11, 4)));
      final r = await ReportService(exp, cat).buildReport(nov1, nov30);
      expect(r.totalKop, 40000);
      expect(r.items.first.category, 'Продукты');
      expect(r.items.first.percent, closeTo(75, 0.01));
    });

    test('сумма долей равна 100 %', () async {
      for (var c = 1; c <= 3; c++) {
        await exp.insert(Expense(amountKop: 100, categoryId: c, date: DateTime(2026, 11, 5)));
      }
      final r = await ReportService(exp, cat).buildReport(nov1, nov30);
      expect(r.items.fold<double>(0, (s, i) => s + i.percent), closeTo(100, 0.001));
    });

    test('малая доля округляется точно (BUG-07)', () async {
      await exp.insert(Expense(amountKop: 912435, categoryId: 1, date: DateTime(2026, 11, 3)));
      await exp.insert(Expense(amountKop: 12400, categoryId: 2, date: DateTime(2026, 11, 3)));
      final r = await ReportService(exp, cat).buildReport(nov1, nov30);
      expect(r.items.last.percent, closeTo(1.3, 0.001)); // 124 из 9248,35 = 1,34 %
      expect(r.items.fold<double>(0, (s, i) => s + i.percent), closeTo(100, 0.001));
    });

    test('пустой период', () async {
      final r = await ReportService(exp, cat)
          .buildReport(DateTime(2026, 1, 1), DateTime(2026, 1, 31));
      expect(r.totalKop, 0);
      expect(r.items, isEmpty);
    });
  });

  test('граница периода включается', () async {
    final exp = MemoryExpenseRepository();
    await exp.insert(Expense(amountKop: 500, categoryId: 1, date: DateTime(2026, 11, 30)));
    expect((await exp.query(nov1, nov30)).length, 1);
  });

  test('список отсортирован по дате, новые сверху', () async {
    final cat = MemoryCategoryRepository.withDefaults();
    final s = ExpenseService(MemoryExpenseRepository(cat), cat);
    await s.add('10', 1, DateTime(2026, 11, 2));
    await s.add('20', 1, DateTime(2026, 11, 20));
    final l = await s.list(nov1, nov30);
    expect(l.map((e) => e.amountKop), [2000, 1000]);
  });

  group('MoneyFormat', () {
    test('разделение разрядов', () => expect(MoneyFormat.format(450000), '4 500,00 р'));
    test('сумма меньше рубля', () => expect(MoneyFormat.format(5), '0,05 р'));
  });

  test('CSV экранирует кавычки и точку с запятой', () {
    expect(CsvExporter.escape('Кафе "Луч"; ужин'), '"Кафе ""Луч""; ужин"');
    expect(CsvExporter.escape('обед'), 'обед');
  });
}
