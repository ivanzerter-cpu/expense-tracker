import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/expense.dart';
import '../services/exceptions.dart';

/// Экспорт расходов за период в CSV-файл (ФТ-8).
class CsvExporter {
  static const header = 'Дата;Категория;Сумма;Комментарий';

  /// Экранирование поля по RFC 4180: кавычки удваиваются, поле с ; " или
  /// переводом строки берётся в кавычки (BUG-03).
  static String escape(String value) {
    if (!value.contains(RegExp(r'[;"\r\n]'))) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  /// Текст CSV (отдельно от записи в файл, чтобы его можно было проверить тестом).
  static String build(List<Expense> items, Map<int, String> categories) {
    final sb = StringBuffer()..writeln(header);
    for (final e in items) {
      final sum = (e.amountKop / 100).toStringAsFixed(2).replaceAll('.', ',');
      sb.writeln([
        Expense.dateKey(e.date),
        escape(categories[e.categoryId] ?? ''),
        sum,
        escape(e.comment),
      ].join(';'));
    }
    return sb.toString();
  }

  Future<File> export(List<Expense> items, Map<int, String> categories,
      DateTime from, DateTime to) async {
    if (items.isEmpty) {
      throw DataException('Нет расходов за выбранный период');
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/expenses_'
        '${Expense.dateKey(from)}_${Expense.dateKey(to)}.csv');
    IOSink? sink;
    try {
      sink = file.openWrite(encoding: utf8);
      sink.write('﻿'); // BOM, чтобы Excel открыл кириллицу
      sink.write(build(items, categories));
      await sink.flush();
      return file;
    } on FileSystemException catch (e) {
      throw DataException('Не удалось записать файл: ${e.osError?.message ?? e.message}');
    } finally {
      await sink?.close(); // ресурс закрывается всегда
    }
  }
}
