// Замер скорости выборки за месяц на 10 000 записей: без индекса и с индексом.
// Запуск на эмуляторе/устройстве: flutter test integration_test/perf_test.dart -d <device>
import 'dart:math';

import 'package:expense_tracker/data/db_schema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('выборка месяца из 10 000 записей', (tester) async {
    final db = await openDatabase(inMemoryDatabasePath);
    await db.execute(DbSchema.createCategories);
    await db.execute(DbSchema.createExpenses);
    for (var i = 1; i <= 6; i++) {
      await db.insert('categories', {'name': 'c$i'});
    }
    final rnd = Random(42);
    final start = DateTime(2025, 1, 1);
    final batch = db.batch();
    for (var i = 0; i < 10000; i++) {
      final d = start.add(Duration(days: rnd.nextInt(700)));
      batch.insert('expenses', {
        'amount_kop': 100 + rnd.nextInt(500000),
        'category_id': 1 + rnd.nextInt(6),
        'date': d.toIso8601String().substring(0, 10),
      });
    }
    await batch.commit(noResult: true);

    Future<double> measure() async {
      const runs = 50;
      final sw = Stopwatch()..start();
      var rows = 0;
      for (var r = 0; r < runs; r++) {
        rows = (await db.query('expenses',
                where: 'date BETWEEN ? AND ?',
                whereArgs: ['2026-11-01', '2026-11-30'],
                orderBy: 'date DESC, id DESC'))
            .length;
      }
      sw.stop();
      // ignore: avoid_print
      print('rows=$rows');
      return sw.elapsedMicroseconds / runs / 1000;
    }

    final without = await measure();
    for (final sql in DbSchema.indexes) {
      await db.execute(sql);
    }
    final withIndex = await measure();
    // ignore: avoid_print
    print('PERF без индекса: ${without.toStringAsFixed(2)} мс, '
        'с индексом: ${withIndex.toStringAsFixed(2)} мс');
    await db.close();
  });
}
