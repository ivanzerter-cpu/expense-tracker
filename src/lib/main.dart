import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/csv_exporter.dart';
import 'data/demo_data.dart';
import 'data/sqlite_repositories.dart';
import 'services/category_service.dart';
import 'services/expense_service.dart';
import 'services/report_service.dart';
import 'ui/expense_controller.dart';
import 'ui/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final expenseRepo = SqliteExpenseRepository();
  final categoryRepo = SqliteCategoryRepository();
  final controller = ExpenseController(
    ExpenseService(expenseRepo, categoryRepo),
    CategoryService(categoryRepo, expenseRepo),
    ReportService(expenseRepo, categoryRepo),
    CsvExporter(),
  );
  // Интерфейс показывается сразу, база открывается и читается в фоне
  // (пока идёт загрузка, экраны показывают индикатор). Раньше runApp ждал
  // загрузку БД, и при нажатиях во время чёрного экрана возникал ANR (BUG-08).
  controller.loading = true;
  runApp(ChangeNotifierProvider.value(
    value: controller,
    child: const ExpenseTrackerApp(),
  ));

  if (DemoData.enabled) {
    await DemoData.seed(controller.expenses, controller.categoriesService);
    final now = DateTime.now();
    controller.from = now.subtract(const Duration(days: 29));
    controller.to = now;
  }
  await controller.load();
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
