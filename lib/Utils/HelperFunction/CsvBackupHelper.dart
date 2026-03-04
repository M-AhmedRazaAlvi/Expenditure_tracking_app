import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../Services/ExpenseDatabaseHelper/AddExpenseDatabaseHelper.dart';
import '../../Services/SetupDatabaseHelper/IncomeDatabaseHelper.dart';

class CsvBackupHelper {
  static const String defaultFileName = 'ExpenditureBackup.csv';

  // Single CSV with two columns: section, json
  static Future<String> exportToCsv() async {
    final rows = <List<String>>[];
    rows.add(['section', 'json']);

    // incomes
    final incomes = await IncomeDatabaseHelper().getIncomeSources();
    for (final inc in incomes) {
      rows.add(['income', jsonEncode(inc)]);
    }

    // expenses
    final expenses = await AddExpenseDatabaseHelper().getExpenses();
    for (final exp in expenses) {
      rows.add(['expense', jsonEncode(exp.toMap())]);
    }

    final csv = _toCsv(rows);
    final path = await _saveToDownloads(utf8.encode(csv), defaultFileName);
    return path;
  }

  static Future<int> importFromDownloads({String fileName = defaultFileName, bool clearExisting = false}) async {
    final externalDir = await getExternalStorageDirectory();
    File file;
    if (externalDir != null) {
      final downloadsDir = Directory("${externalDir.parent.parent.parent.parent.path}/Download");
      file = File("${downloadsDir.path}/$fileName");
    } else {
      final docs = await getApplicationDocumentsDirectory();
      file = File("${docs.path}/$fileName");
    }
    if (!await file.exists()) {
      throw Exception('CSV file not found: ${file.path}');
    }
    final content = await file.readAsString();
    final rows = _fromCsv(content);
    if (rows.isEmpty) return 0;
    // Expect header: section,json
    int inserted = 0;

    // Optionally clear incomes
    if (clearExisting) {
      await IncomeDatabaseHelper().deleteAllIncomeSources();
      // For expenses we keep existing; duplicates can be handled by user
    }

    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 2) continue;
      final section = (row[0] ?? '').toString();
      final jsonStr = (row[1] ?? '').toString();
      if (section.isEmpty || jsonStr.isEmpty) continue;
      try {
        final Map<String, dynamic> data = jsonDecode(jsonStr);
        data.remove('id');
        if (section == 'income') {
          await IncomeDatabaseHelper().addIncomeSource(data);
          inserted++;
        } else if (section == 'expense') {
          // Not inserting expenses here to avoid model import. Use JSON BackupHelper import for full fidelity.
        }
      } catch (_) {
        // skip row
      }
    }
    return inserted;
  }

  static String _toCsv(List<List<String>> rows) {
    final buffer = StringBuffer();
    for (final row in rows) {
      buffer.writeln(row.map(_escapeCsv).join(','));
    }
    return buffer.toString();
  }

  static List<List<String>> _fromCsv(String content) {
    final lines = content.split(RegExp(r'\r?\n')).where((l) => l.isNotEmpty);
    return lines.map((line) => _parseCsvLine(line)).toList();
  }

  static String _escapeCsv(String field) {
    final needsQuotes = field.contains(',') || field.contains('"') || field.contains('\n');
    var out = field.replaceAll('"', '""');
    return needsQuotes ? '"$out"' : out;
  }

  static List<String> _parseCsvLine(String line) {
    final result = <String>[];
    final sb = StringBuffer();
    bool inQuotes = false;
    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      if (inQuotes) {
        if (char == '"') {
          if (i + 1 < line.length && line[i + 1] == '"') {
            sb.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          sb.write(char);
        }
      } else {
        if (char == ',') {
          result.add(sb.toString());
          sb.clear();
        } else if (char == '"') {
          inQuotes = true;
        } else {
          sb.write(char);
        }
      }
    }
    result.add(sb.toString());
    return result;
  }

  static Future<String> _saveToDownloads(List<int> bytes, String fileName) async {
    final externalDir = await getExternalStorageDirectory();
    Directory targetDir;
    if (externalDir != null) {
      targetDir = Directory("${externalDir.parent.parent.parent.parent.path}/Download");
    } else {
      final docs = await getApplicationDocumentsDirectory();
      targetDir = docs;
    }
    if (!targetDir.existsSync()) {
      targetDir.createSync(recursive: true);
    }
    final file = File("${targetDir.path}/$fileName");
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}
