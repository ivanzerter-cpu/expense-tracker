import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../services/exceptions.dart';
import '../services/validator.dart';
import 'expense_controller.dart';

/// Форма добавления и редактирования расхода (ФТ-1, ФТ-2).
class ExpenseFormScreen extends StatefulWidget {
  final Expense? expense;
  const ExpenseFormScreen({super.key, this.expense});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _commentCtrl;
  int? _categoryId;
  late DateTime _date;
  bool _saving = false;

  bool get _isEdit => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _amountCtrl = TextEditingController(
        text: e == null
            ? ''
            : '${e.amountKop ~/ 100},${(e.amountKop % 100).toString().padLeft(2, '0')}');
    _commentCtrl = TextEditingController(text: e?.comment ?? '');
    _categoryId = e?.categoryId;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  String? _amountValidator(String? v) {
    try {
      Validator.parseAmount(v ?? '');
      return null;
    } on ValidationException catch (e) {
      return e.message;
    }
  }

  void _showError(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg)));

  Future<void> _save() async {
    // Защита от двойного нажатия (BUG-04).
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final c = context.read<ExpenseController>();
    try {
      if (_isEdit) {
        await c.edit(widget.expense!.id!, _amountCtrl.text, _categoryId!, _date,
            comment: _commentCtrl.text);
      } else {
        await c.add(_amountCtrl.text, _categoryId!, _date,
            comment: _commentCtrl.text);
      }
      if (mounted) Navigator.pop(context);
    } on ValidationException catch (e) {
      _showError(e.message);
    } on DataException catch (e) {
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить расход?'),
        content: const Text('Запись будет удалена без возможности восстановления.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Удалить')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<ExpenseController>().delete(widget.expense!.id!);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Расход удалён')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<ExpenseController>().categories;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Изменить расход' : 'Новый расход')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(
            controller: _amountCtrl,
            decoration: const InputDecoration(labelText: 'Сумма, руб.', hintText: '250,50'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: _amountValidator,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: _categoryId,
            decoration: const InputDecoration(labelText: 'Категория'),
            items: [
              for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name)),
            ],
            onChanged: (v) => setState(() => _categoryId = v),
            validator: (v) => v == null ? 'Выберите категорию' : null,
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Дата'),
            subtitle: Text(DateFormat('dd.MM.yyyy').format(_date)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now());
              if (d != null) setState(() => _date = d);
            },
          ),
          TextFormField(
            controller: _commentCtrl,
            decoration: const InputDecoration(labelText: 'Комментарий (необязательно)'),
            maxLength: 100,
          ),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Сохранение...' : 'Сохранить')),
          if (_isEdit) ...[
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _delete, child: const Text('Удалить')),
          ],
        ]),
      ),
    );
  }
}
