# День 4. Слой данных SQLite

## Использованные системные механизмы

| Механизм | Где | Средство |
|---|---|---|
| Локальная БД SQLite | Хранение расходов и категорий (ФТ-7) | `sqflite`, параметризованные запросы |
| Асинхронность | Все операции с БД | `Future`, `async/await`, транзакции |

## Схема БД

| Таблица | Поле | Тип | Ограничения |
|---|---|---|---|
| categories | id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| categories | name | TEXT | NOT NULL UNIQUE |
| categories | is_default | INTEGER | NOT NULL DEFAULT 0 |
| expenses | id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| expenses | amount_kop | INTEGER | NOT NULL CHECK (amount_kop > 0) |
| expenses | category_id | INTEGER | NOT NULL REFERENCES categories(id) |
| expenses | date | TEXT | NOT NULL, ГГГГ-ММ-ДД |
| expenses | comment | TEXT | DEFAULT '' |

Индексы: `idx_expenses_date (date)`, `idx_expenses_cat_date (category_id, date)`.

## Классы

- `DatabaseHelper` - открытие БД, `PRAGMA foreign_keys = ON`, создание схемы, заполнение категорий по умолчанию одной пакетной операцией.
- `SqliteExpenseRepository`, `SqliteCategoryRepository` - реализации интерфейсов из дня 3.
- Удаление категории выполняется в транзакции: расходы переносятся в «Прочее», затем категория удаляется.
