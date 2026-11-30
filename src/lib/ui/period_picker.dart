import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'expense_controller.dart';

/// Кнопка выбора периода (диапазон дат), общая для списка и отчёта.
class PeriodButton extends StatelessWidget {
  const PeriodButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ExpenseController>();
    final f = DateFormat('dd.MM.yyyy');
    return TextButton.icon(
      icon: const Icon(Icons.date_range),
      label: Text('${f.format(c.from)} - ${f.format(c.to)}'),
      onPressed: () async {
        final r = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
          initialDateRange: DateTimeRange(
              start: c.from,
              end: c.to.isAfter(DateTime.now()) ? DateTime.now() : c.to),
        );
        if (r != null) await c.setPeriod(r.start, r.end);
      },
    );
  }
}
