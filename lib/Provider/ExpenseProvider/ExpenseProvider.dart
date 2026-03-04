import 'package:flutter/material.dart';

class ExpenseProvider extends ChangeNotifier {
  int expenseHeaderTabIndex = 0;
  bool selectRecurringIncome = false;
  bool selectAllAccountWithoutExcluded = false;
  int? selectRecurringIncomeTime;

  setExpenseHeaderTabIndex(int value) {
    expenseHeaderTabIndex = value;
    notifyListeners();
  }

  setSelectRecurringIncome() {
    selectRecurringIncome = !selectRecurringIncome;
    notifyListeners();
  }

  setSelectAllAccountWithoutExcluded() {
    selectAllAccountWithoutExcluded = !selectAllAccountWithoutExcluded;
    notifyListeners();
  }

  setSelectRecurringIncomeTime(int value) {
    selectRecurringIncomeTime = value;
    notifyListeners();
  }
}
