import 'exceptions.dart';

/// Проверка пользовательского ввода.
class Validator {
  static final _amountRe = RegExp(r'^\d{1,9}([.,]\d{1,2})?$');

  /// "250,5" -> 25050 копеек. Сумма должна быть больше 0, не более 2 знаков после запятой.
  static int parseAmount(String text) {
    final s = text.trim().replaceAll(' ', '');
    if (!_amountRe.hasMatch(s)) {
      throw ValidationException('Введите сумму, например 250,50');
    }
    final parts = s.replaceAll(',', '.').split('.');
    final rub = int.parse(parts[0]);
    final kop = parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0;
    final total = rub * 100 + kop;
    if (total <= 0) {
      throw ValidationException('Сумма должна быть больше 0');
    }
    return total;
  }

  /// Дата расхода не может быть в будущем.
  static void checkDate(DateTime d, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final end = DateTime(today.year, today.month, today.day, 23, 59, 59);
    if (d.isAfter(end)) {
      throw ValidationException('Дата расхода не может быть в будущем');
    }
  }

  /// Название категории: от 1 до 30 символов.
  static String checkName(String name) {
    final n = name.trim();
    if (n.isEmpty || n.length > 30) {
      throw ValidationException('Название категории: от 1 до 30 символов');
    }
    return n;
  }
}
