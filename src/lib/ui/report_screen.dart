import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/exceptions.dart';
import '../services/money_format.dart';
import 'expense_controller.dart';
import 'period_picker.dart';

/// Отчёт за период: итог, суммы и доли по категориям, круговая диаграмма (ФТ-5, ФТ-6).
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  static const _colors = [
    Colors.teal, Colors.orange, Colors.indigo, Colors.pink,
    Colors.green, Colors.brown, Colors.cyan, Colors.purple,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ExpenseController>();
    final r = c.report;
    return Scaffold(
      appBar: AppBar(title: const Text('Отчёт'), actions: const [PeriodButton()]),
      body: r == null || r.isEmpty
          ? const Center(child: Text('Нет расходов за выбранный период'))
          : ListView(padding: const EdgeInsets.all(16), children: [
              SizedBox(
                height: 220,
                child: PieChart(PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    for (var i = 0; i < r.items.length; i++)
                      PieChartSectionData(
                        value: r.items[i].sumKop.toDouble(),
                        color: _colors[i % _colors.length],
                        // Подписи только у секторов от 5 %, иначе они налезают друг на друга.
                        title: r.items[i].percent >= 5
                            ? '${r.items[i].percent.toStringAsFixed(0)}%'
                            : '',
                        radius: 70,
                        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                  ],
                )),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < r.items.length; i++)
                ListTile(
                  leading: CircleAvatar(backgroundColor: _colors[i % _colors.length], radius: 8),
                  title: Text(r.items[i].category),
                  trailing: Text(
                      '${MoneyFormat.format(r.items[i].sumKop)}   ${r.items[i].percent.toStringAsFixed(1).replaceAll('.', ',')} %'),
                ),
              const Divider(),
              ListTile(
                title: const Text('Итого', style: TextStyle(fontWeight: FontWeight.bold)),
                trailing: Text(MoneyFormat.format(r.totalKop),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.file_download),
                label: const Text('Экспорт в CSV'),
                onPressed: () async {
                  final m = ScaffoldMessenger.of(context);
                  try {
                    final path = await c.exportCsv();
                    m.showSnackBar(SnackBar(content: Text('Файл сохранён: $path')));
                  } on DataException catch (e) {
                    m.showSnackBar(SnackBar(content: Text(e.message)));
                  }
                },
              ),
            ]),
    );
  }
}
