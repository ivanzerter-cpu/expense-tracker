/// Схема БД в одном месте (раньше SQL был внутри DatabaseHelper).
class DbSchema {
  static const createCategories = '''
    CREATE TABLE categories(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL UNIQUE,
      is_default INTEGER NOT NULL DEFAULT 0)''';

  static const createExpenses = '''
    CREATE TABLE expenses(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      amount_kop INTEGER NOT NULL CHECK (amount_kop > 0),
      category_id INTEGER NOT NULL REFERENCES categories(id),
      date TEXT NOT NULL,
      comment TEXT DEFAULT '')''';

  static const indexes = [
    'CREATE INDEX idx_expenses_date ON expenses(date)',
    'CREATE INDEX idx_expenses_cat_date ON expenses(category_id, date)',
  ];
}
