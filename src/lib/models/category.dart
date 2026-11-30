/// Категория расходов.
class Category {
  final int? id;
  final String name;
  final bool isDefault;

  const Category({this.id, required this.name, this.isDefault = false});

  /// Категория, в которую переносятся расходы удалённой категории (ФТ-4).
  static const otherName = 'Прочее';

  static const defaultNames = [
    'Продукты',
    'Транспорт',
    'Жильё',
    'Развлечения',
    'Здоровье',
    otherName,
  ];

  Map<String, Object?> toMap() =>
      {'id': id, 'name': name, 'is_default': isDefault ? 1 : 0};

  factory Category.fromMap(Map<String, Object?> m) => Category(
        id: m['id'] as int?,
        name: m['name'] as String,
        isDefault: (m['is_default'] as int? ?? 0) == 1,
      );

  Category copyWith({int? id, String? name}) =>
      Category(id: id ?? this.id, name: name ?? this.name, isDefault: isDefault);
}
