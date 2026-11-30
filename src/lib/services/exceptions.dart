/// Ошибка проверки введённых данных (показывается пользователю).
class ValidationException implements Exception {
  final String message;
  ValidationException(this.message);
  @override
  String toString() => message;
}

/// Ошибка слоя данных: БД или файловая система.
class DataException implements Exception {
  final String message;
  DataException(this.message);
  @override
  String toString() => message;
}
