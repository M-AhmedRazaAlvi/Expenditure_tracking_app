import 'package:flutter/material.dart';

import '../../../Services/SetupDatabaseHelper/IncomeDatabaseHelper.dart';

class IncomeProvider with ChangeNotifier {
  double totalIncome = 0;
  double previousMonthIncome = 0;
  double incomePercentageChange = 0;

  Future<void> fetchIncomes() async {
    final now = DateTime.now();
    final currentMonthKey = "${now.year}-${now.month.toString().padLeft(2, '0')}";
    final prevMonth = DateTime(now.year, now.month - 1);
    final prevMonthKey = "${prevMonth.year}-${prevMonth.month.toString().padLeft(2, '0')}";

    final allIncomes = await IncomeDatabaseHelper().getIncomeSources();

    double currentSum = 0;
    double prevSum = 0;

    for (var income in allIncomes) {
      final dateParts = (income['date'] as String).split('/');
      final parsedDate = DateTime(
        int.parse(dateParts[2]),
        int.parse(dateParts[1]),
        int.parse(dateParts[0]),
      );

      final key = "${parsedDate.year}-${parsedDate.month.toString().padLeft(2, '0')}";
      if (key == currentMonthKey) {
        currentSum += (income['amount'] as num).toDouble();
      } else if (key == prevMonthKey) {
        prevSum += (income['amount'] as num).toDouble();
      }
    }

    totalIncome = currentSum;
    previousMonthIncome = prevSum;

    if (previousMonthIncome > 0) {
      incomePercentageChange = ((totalIncome - previousMonthIncome) / previousMonthIncome) * 100;
    } else if (totalIncome > 0) {
      incomePercentageChange = 100;
    } else {
      incomePercentageChange = 0;
    }

    notifyListeners();
  }

  Future<double> getIncomeForYear(int year) async {
    final allIncomes = await IncomeDatabaseHelper().getIncomeSources();
    double sum = 0.0;
    for (var income in allIncomes) {
      // Support both dd/MM/yyyy and yyyy-MM-dd formats
      DateTime? parsedDate;
      try {
        if ((income['date'] as String).contains('/')) {
          final dateParts = (income['date'] as String).split('/');
          parsedDate = DateTime(
            int.parse(dateParts[2]),
            int.parse(dateParts[1]),
            int.parse(dateParts[0]),
          );
        } else {
          parsedDate = DateTime.parse(income['date']);
        }
      } catch (_) {}
      if (parsedDate != null && parsedDate.year == year) {
        sum += (income['amount'] as num).toDouble();
      }
    }
    return sum;
  }
}
