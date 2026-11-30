import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/money_format.dart';
import 'expense_controller.dart';
import 'expense_form_screen.dart';
import 'period_picker.dart';

/// Список расходов за период с фильтром по категории и итогом (ФТ-3).
class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ExpenseController>();
    final dateFmt = DateFormat('dd.MM');
    return Scaffold(
      appBar: AppBar(title: const Text('Расходы'), actions: const [PeriodButton()]),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Добавить расход',
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ExpenseFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DropdownButton<int?>(
            isExpanded: true,
            value: c.categoryFilter,
            items: [
              const DropdownMenuItem(value: null, child: Text('Все категории')),
              for (final cat in c.categories)
                DropdownMenuItem(value: cat.id, child: Text(cat.name)),
            ],
            onChanged: c.setCategoryFilter,
          ),
        ),
        Expanded(
          child: c.loading
              ? const Center(child: CircularProgressIndicator())
              : c.items.isEmpty
                  ? const Center(
                      child: Text('Расходов за период нет.\nНажмите «+», чтобы добавить.',
                          textAlign: TextAlign.center))
                  : ListView.builder(
                      // Отступ снизу, чтобы последнюю запись не закрывала кнопка «+».
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: c.items.length,
                      itemBuilder: (_, i) {
                        final e = c.items[i];
                        return ListTile(
                          leading: Text(dateFmt.format(e.date)),
                          title: Text(c.categoryName(e.categoryId)),
                          subtitle: e.comment.isEmpty
                              ? null
                              : Text(e.comment,
                                  maxLines: 1, overflow: TextOverflow.ellipsis), // BUG-05
                          trailing: Text(MoneyFormat.format(e.amountKop),
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => ExpenseFormScreen(expense: e))),
                        );
                      },
                    ),
        ),
      ]),
      // Итог в нижней панели: кнопка «+» располагается над ним и не перекрывает сумму (BUG-06).
      bottomNavigationBar: ListTile(
        tileColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        title: const Text('Итого'),
        trailing: Text(MoneyFormat.format(c.total),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }
}
