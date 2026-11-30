# День 3. Архитектура программного модуля

## Слои

| Слой | Состав | Ответственность |
|---|---|---|
| UI | Экраны Flutter (день 6) | Отображение и обработка нажатий |
| Бизнес-логика | `ExpenseService`, `CategoryService`, `ReportService`, `Validator` | Правила учёта, проверка ввода, отчёт |
| Данные | `ExpenseRepository`, `CategoryRepository` (интерфейсы) | Хранение: в памяти (день 3), SQLite (дни 4-5) |

Сервисы зависят только от интерфейсов репозиториев (принцип инверсии зависимостей), поэтому хранилище меняется без изменения сервисов.

## Диаграмма классов

```mermaid
classDiagram
    class Expense {
      int? id
      int amountKop
      int categoryId
      DateTime date
      String comment
      toMap()
      fromMap()
    }
    class Category {
      int? id
      String name
      bool isDefault
    }
    class Validator {
      parseAmount(String) int
      checkDate(DateTime)
      checkName(String) String
    }
    class ExpenseService {
      add()
      edit()
      delete()
      list(from, to, categoryId)
    }
    class CategoryService {
      add()
      rename()
      delete()
    }
    class ReportService {
      buildReport(from, to) Report
    }
    class ExpenseRepository {
      <<interface>>
    }
    class CategoryRepository {
      <<interface>>
    }
    Expense --> Category : categoryId
    ExpenseService --> ExpenseRepository
    ExpenseService --> CategoryRepository
    ExpenseService --> Validator
    CategoryService --> CategoryRepository
    CategoryService --> ExpenseRepository
    ReportService --> ExpenseRepository
    ReportService --> CategoryRepository
```

## Диаграмма последовательности: добавление расхода (С-1)

```mermaid
sequenceDiagram
    actor U as Пользователь
    participant F as ExpenseFormScreen
    participant S as ExpenseService
    participant V as Validator
    participant C as CategoryRepository
    participant R as ExpenseRepository
    U->>F: сумма, категория, дата, «Сохранить»
    F->>S: add(amountText, categoryId, date)
    S->>V: parseAmount("250,50")
    V-->>S: 25050 коп.
    S->>C: getById(categoryId)
    C-->>S: Category
    S->>R: insert(Expense)
    R-->>S: id
    S-->>F: Expense
    F-->>U: запись в списке
```

## Структура кода

```
src/lib/
├── models/      expense.dart, category.dart
├── services/    validator.dart, exceptions.dart, expense_service.dart,
│                category_service.dart, report_service.dart
└── data/        repositories.dart, memory_repository.dart
```
