import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/csv_exporter.dart';
import 'data/sqlite_repositories.dart';
import 'services/category_service.dart';
import 'services/expense_service.dart';
import 'services/report_service.dart';
import 'ui/expense_controller.dart';
import 'ui/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final expenseRepo = SqliteExpenseRepository();
  final categoryRepo = SqliteCategoryRepository();
  final controller = ExpenseController(
    ExpenseService(expenseRepo, categoryRepo),
    CategoryService(categoryRepo, expenseRepo),
    ReportService(expenseRepo, categoryRepo),
    CsvExporter(),
  )..load();

  runApp(ChangeNotifierProvider.value(
    value: controller,
    child: const ExpenseTrackerApp(),
  ));
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Трекер расходов',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomeScreen(),
    );
  }
}
