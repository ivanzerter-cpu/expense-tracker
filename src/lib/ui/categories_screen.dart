import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import 'expense_controller.dart';

/// Управление категориями: добавление, переименование, удаление (ФТ-4).
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  Future<String?> _askName(BuildContext context, String title, [String initial = '']) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(
            controller: ctrl,
            autofocus: true,
            maxLength: 30,
            decoration: const InputDecoration(labelText: 'Название')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          FilledButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              child: const Text('Сохранить')),
        ],
      ),
    );
  }

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ExpenseController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Категории')),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Добавить категорию',
        onPressed: () async {
          final name = await _askName(context, 'Новая категория');
          if (name != null && context.mounted) {
            await _run(context, () => c.addCategory(name));
          }
        },
        child: const Icon(Icons.add),
      ),
      body: ListView(children: [
        for (final cat in c.categories)
          ListTile(
            title: Text(cat.name),
            trailing: cat.name == Category.otherName
                ? null
                : Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      tooltip: 'Переименовать',
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        final name = await _askName(context, 'Переименовать', cat.name);
                        if (name != null && context.mounted) {
                          await _run(context, () => c.renameCategory(cat.id!, name));
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Удалить',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text('Удалить «${cat.name}»?'),
                            content: const Text('Расходы категории будут перенесены в «Прочее».'),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Отмена')),
                              FilledButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Удалить')),
                            ],
                          ),
                        );
                        if (ok == true && context.mounted) {
                          await _run(context, () => c.deleteCategory(cat.id!));
                        }
                      },
                    ),
                  ]),
          ),
      ]),
    );
  }
}
