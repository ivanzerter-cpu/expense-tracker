import 'package:flutter/material.dart';

import 'categories_screen.dart';
import 'expense_list_screen.dart';
import 'report_screen.dart';

/// Главный экран с нижней панелью навигации: Расходы, Отчёт, Категории.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _pages = [
    ExpenseListScreen(),
    ReportScreen(),
    CategoriesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Расходы'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Отчёт'),
          NavigationDestination(icon: Icon(Icons.label), label: 'Категории'),
        ],
      ),
    );
  }
}
