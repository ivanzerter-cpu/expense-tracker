/// Единое форматирование денежных сумм (раньше дублировалось в каждом экране).
class MoneyFormat {
  static const kopPerRub = 100;
  static const maxFraction = 2;

  /// 450000 -> "4 500,00 р"
  static String format(int kop) {
    final sign = kop < 0 ? '-' : '';
    final abs = kop.abs();
    final rub = abs ~/ kopPerRub;
    final rest = (abs % kopPerRub).toString().padLeft(maxFraction, '0');
    final groups = rub
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ' ');
    return '$sign$groups,$rest р';
  }

  /// 25050 -> "250,50" (для поля ввода).
  static String toInput(int kop) =>
      '${kop ~/ kopPerRub},${(kop % kopPerRub).toString().padLeft(maxFraction, '0')}';
}
