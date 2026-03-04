import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../Model/ExpenseModel/AddExpenseModel.dart';
import '../../Services/ExpenseDatabaseHelper/AddExpenseDatabaseHelper.dart';
import '../../Services/SetupDatabaseHelper/IncomeDatabaseHelper.dart';

class BackupHelper {
  static const String defaultFileName = 'ExpenditureBackup.json';

  static Future<String> exportAllData() async {
    // Collect expenses
    final expenses = await AddExpenseDatabaseHelper().getExpenses();
    final expenseList = expenses.map((e) => e.toMap()).toList();

    // Collect incomes
    final incomes = await IncomeDatabaseHelper().getIncomeSources();

    final payload = <String, dynamic>{
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'expenses': expenseList,
      'incomes': incomes,
    };

    final bytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(payload));
    final filePath = await _saveToDownloads(bytes, defaultFileName);
    return filePath;
  }

  static Future<int> importAllData({String fileName = defaultFileName, bool clearExisting = false}) async {
    final file = await _getFromDownloads(fileName);
    if (!await file.exists()) {
      throw Exception(
          'Backup file not found. Please export first or place $fileName in your Downloads/Documents folder.');
    }

    final content = await file.readAsString();
    final Map<String, dynamic> data = jsonDecode(content);

    final expenses = (data['expenses'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final incomes = (data['incomes'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

    // Optionally clear existing data
    if (clearExisting) {
      // Only incomes helper exposes clear-all; for expenses we can iterate delete if needed.
      await IncomeDatabaseHelper().deleteAllIncomeSources();
      // For expenses, a simple approach: recreate DB by deleting file is risky; so skip clearing.
    }

    int inserted = 0;
    // Insert incomes (strip id to avoid PK conflicts)
    for (final inc in incomes) {
      final clean = Map<String, dynamic>.from(inc)..remove('id');
      await IncomeDatabaseHelper().addIncomeSource(clean);
      inserted++;
    }

    // Insert expenses (strip id to avoid PK conflicts)
    for (final exp in expenses) {
      try {
        final clean = Map<String, dynamic>.from(exp)..remove('id');
        final model = AddExpenseModel.fromMap(clean);
        await AddExpenseDatabaseHelper().insertExpense(model);
        inserted++;
      } catch (_) {
        // skip invalid rows
      }
    }

    return inserted;
  }

  static Future<String> _saveToDownloads(List<int> bytes, String fileName) async {
    final externalDir = await getExternalStorageDirectory();
    Directory targetDir;
    if (externalDir != null) {
      // Android path to Downloads
      targetDir = Directory("${externalDir.parent.parent.parent.parent.path}/Download");
    } else {
      // iOS/macOS fallback to app documents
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

  static Future<File> _getFromDownloads(String fileName) async {
    final externalDir = await getExternalStorageDirectory();
    if (externalDir != null) {
      final downloadsDir = Directory("${externalDir.parent.parent.parent.parent.path}/Download");
      return File("${downloadsDir.path}/$fileName");
    }
    final docs = await getApplicationDocumentsDirectory();
    return File("${docs.path}/$fileName");
  }
}
