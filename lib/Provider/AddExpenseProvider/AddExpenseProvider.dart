import 'package:flutter/material.dart';

import '../../../Model/ExpenseModel/AddExpenseModel.dart';
import '../../../Services/ExpenseDatabaseHelper/AddExpenseDatabaseHelper.dart';

class AddExpenseProvider extends ChangeNotifier {
  double _totalSpentBudget = 0.0;

  double get totalSpentBudget => _totalSpentBudget;
  set totalSpentBudget(double value) {
    print("⚠️ totalSpentBudget is being updated to $value");
    _totalSpentBudget = value;
    notifyListeners();
  }

  List<AddExpenseModel> _expenses = [];

  List<AddExpenseModel> get expenses => _expenses;

  double sortTotalSpentAmount = 0;

  Future<void> loadExpenses() async {
    _expenses = await AddExpenseDatabaseHelper().getExpenses();
    notifyListeners();
  }

  Future<void> addExpense(AddExpenseModel expense) async {
    await AddExpenseDatabaseHelper().insertExpense(expense);
    await loadExpenses();
  }

  double get totalMonthlyExpense {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  void refreshTotalSpentBudget({
    required double savings,
    required double debt,
  }) {
    totalSpentBudget = totalMonthlyExpense + savings + debt + sortTotalSpentAmount;
  }

  double get totalPreviousMonthExpense {
    final now = DateTime.now();
    final prevMonth = now.month == 1 ? 12 : now.month - 1;
    final prevYear = now.month == 1 ? now.year - 1 : now.year;

    return _expenses
        .where((e) => e.date.month == prevMonth && e.date.year == prevYear)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  void calculateTotalSpent({
    required double savings,
    required double debt,
  }) {
    totalSpentBudget = totalMonthlyExpense + savings + debt + sortTotalSpentAmount;
  }

  Future<void> updateExpense(AddExpenseModel updatedExpense) async {
    await AddExpenseDatabaseHelper().updateExpense(updatedExpense.id!, updatedExpense);
    await loadExpenses();
  }

  Future<void> deleteExpense(int id) async {
    await AddExpenseDatabaseHelper().deleteExpense(id);
    await loadExpenses();
  }

  Future<void> deleteExpenseById(int id) async {
    await AddExpenseDatabaseHelper().deleteExpense(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> updateExpenseById(int id, Map<String, dynamic> newItem) async {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index != -1) {
      final oldExpense = _expenses[index];
      final updatedExpense = AddExpenseModel(
        id: id,
        category: oldExpense.category,
        subcategory: oldExpense.subcategory,
        iconPath: oldExpense.iconPath,
        amount: newItem['amount'],
        date: newItem['date'] is DateTime
            ? newItem['date']
            : (newItem['date'] != null ? DateTime.tryParse(newItem['date'].toString()) : oldExpense.date),
      );
      await AddExpenseDatabaseHelper().updateExpense(id, updatedExpense);
      _expenses[index] = updatedExpense;
      notifyListeners();
    }
  }

  List<AddExpenseModel> get currentMonthExpenses {
    final now = DateTime.now();
    return _expenses.where((expense) => expense.date.month == now.month && expense.date.year == now.year).toList();
  }

  List<AddExpenseModel> get previousMonthExpenses {
    final now = DateTime.now();
    final previousMonth = (now.month == 1) ? 12 : now.month - 1;
    final year = (now.month == 1) ? now.year - 1 : now.year;

    return _expenses.where((expense) => expense.date.month == previousMonth && expense.date.year == year).toList();
  }

  double getTotalByCategory(String category) {
    return currentMonthExpenses
        .where((expense) => expense.category == category)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double getTotalExcludingCategory(String excludedCategory) {
    return currentMonthExpenses
        .where((expense) => expense.category != excludedCategory)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  /// ✅ Daily average: total / number of unique days with expenses
  double get dailyAverage {
    final uniqueDates = currentMonthExpenses.map((e) => e.date.toLocal().day).toSet();
    int daysCount = uniqueDates.length;
    if (daysCount == 0) return 0.0;
    return totalMonthlyExpense / daysCount;
  }

  /// ✅ Weekly average: total / 4 weeks (assumption)
  double get weeklyAverage {
    return totalMonthlyExpense / 4;
  }

  /// ✅ Monthly average is same as total
  double get monthlyAverage {
    return totalMonthlyExpense;
  }

// double get totalMonthlyExpense {
//   return currentMonthExpenses.fold(
//     0.0,
//         (sum, item) => sum + item.amount,
//   );
// }
//
}
