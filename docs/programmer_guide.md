# Руководство программиста

## Технологии

Flutter 3.50, Dart 3.14; `sqflite`, `path`, `path_provider`, `provider`, `fl_chart`, `intl`.

## Структура

```
src/
├── pubspec.yaml
├── lib/
│   ├── main.dart            точка входа, сборка зависимостей
│   ├── models/              Expense, Category
│   ├── services/            Validator, ExpenseService, CategoryService, ReportService
│   ├── data/                интерфейсы репозиториев, SQLite, память, экспорт CSV
│   └── ui/                  экраны и ExpenseController
└── test/                    unit-тесты
```

Зависимости направлены сверху вниз: `ui` -> `services` -> `data` (через интерфейсы). Сервисы не знают про SQLite, поэтому тестируются с репозиториями в памяти.

## Сборка

```
cd src
flutter create . --platforms android   # один раз: создаёт android/
flutter pub get
flutter run                            # отладка на эмуляторе
flutter build apk --release            # релизный APK
```

## Тесты

```
cd src
flutter test
```

## База данных

Файл `expenses.db`, таблицы `categories` и `expenses`, индексы по дате. Версия схемы задаётся в `DatabaseHelper._version`; при изменении схемы нужно увеличить версию и добавить `onUpgrade`.

## Расширение

Новое хранилище подключается реализацией `ExpenseRepository` и `CategoryRepository` и передачей её в сервисы в `main.dart`.
