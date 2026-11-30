/// Расход. Сумма хранится целым числом копеек (НФТ-5).
class Expense {
  final int? id;
  final int amountKop;
  final int categoryId;
  final DateTime date;
  final String comment;

  const Expense({
    this.id,
    required this.amountKop,
    required this.categoryId,
    required this.date,
    this.comment = '',
  });

  /// Дата в формате ГГГГ-ММ-ДД (так она хранится в БД).
  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Map<String, Object?> toMap() => {
        'id': id,
        'amount_kop': amountKop,
        'category_id': categoryId,
        'date': dateKey(date),
        'comment': comment,
      };

  factory Expense.fromMap(Map<String, Object?> m) => Expense(
        id: m['id'] as int?,
        amountKop: m['amount_kop'] as int,
        categoryId: m['category_id'] as int,
        date: DateTime.parse(m['date'] as String),
        comment: (m['comment'] as String?) ?? '',
      );

  Expense copyWith({
    int? id,
    int? amountKop,
    int? categoryId,
    DateTime? date,
    String? comment,
  }) =>
      Expense(
        id: id ?? this.id,
        amountKop: amountKop ?? this.amountKop,
        categoryId: categoryId ?? this.categoryId,
        date: date ?? this.date,
        comment: comment ?? this.comment,
      );
}
