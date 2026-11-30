import '../services/category_service.dart';
import '../services/expense_service.dart';

/// Демо-данные для показа на защите. Включаются только при сборке
/// с флагом --dart-define=DEMO=true и только если расходов ещё нет.
class DemoData {
  static const enabled = bool.fromEnvironment('DEMO');

  static Future<void> seed(ExpenseService expenses, CategoryService categories) async {
    final today = DateTime.now();
    final from = today.subtract(const Duration(days: 365));
    if ((await expenses.list(from, today)).isNotEmpty) return;

    final cats = {for (final c in await categories.all()) c.name: c.id!};
    final cafe = await categories.add('Кафе');
    cats['Кафе'] = cafe.id!;

    const items = [
      (0, 'Продукты', '850,40', 'Магнит'),
      (1, 'Транспорт', '62,00', 'Автобус'),
      (2, 'Кафе', '420,00', 'Обед с группой'),
      (4, 'Продукты', '1230,75', 'Закупка на неделю'),
      (6, 'Здоровье', '540,00', 'Аптека'),
      (8, 'Развлечения', '700,00', 'Кино'),
      (10, 'Транспорт', '62,00', ''),
      (12, 'Жильё', '4500,00', 'Коммунальные услуги'),
      (15, 'Продукты', '610,20', ''),
      (20, 'Прочее', '299,00', 'Канцтовары'),
    ];
    for (final (daysAgo, cat, sum, comment) in items) {
      await expenses.add(sum, cats[cat]!, today.subtract(Duration(days: daysAgo)),
          comment: comment);
    }
  }
}
