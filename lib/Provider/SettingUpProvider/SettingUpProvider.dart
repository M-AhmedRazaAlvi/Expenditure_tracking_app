import 'package:flutter/material.dart';

import '../../Services/BalanceDatabaseHelper/BalanceDatabaseHelper.dart';
import '../../Services/SetupDatabaseHelper/CurrentBalanceDatabaseHelper.dart';

class SettingUpProvider with ChangeNotifier {
  final TextEditingController amountController = TextEditingController();

  bool _isReminderOn = false;
  String _selectedSalaryDay = "1";
  String _selectedDateType = "Gregorian";
  TimeOfDay _selectedTime = TimeOfDay(hour: 9, minute: 0);

  List<Map<String, dynamic>> _savingsList = [];
  List<Map<String, dynamic>> _debtLoans = [];

  Map<String, double> _monthlySavings = {};

  // ==================== BALANCE =========================

  Future<void> loadInitialBalance() async {
    final balance = await CurrentBalanceDatabaseHelper().getBalance();
    if (balance != null) {
      amountController.text = balance;
    }
  }

  Future<void> saveBalance() async {
    final amount = amountController.text.trim();
    await CurrentBalanceDatabaseHelper().insertBalance(amount);
    notifyListeners();
  }

  double get currentAmount {
    return double.tryParse(amountController.text) ?? 0.0;
  }

  Future<double> getCurrentAmount() async {
    final balance = await CurrentBalanceDatabaseHelper().getBalance();
    return double.tryParse(balance ?? '0') ?? 0.0;
  }

  Future<void> setCurrentAmount(double value) async {
    amountController.text = value.toString();
    await CurrentBalanceDatabaseHelper().insertBalance(value.toString());
    notifyListeners();
  }

  // ==================== REMINDER =========================

  bool get isReminderOn => _isReminderOn;

  String get selectedSalaryDay => _selectedSalaryDay;

  String get selectedDateType => _selectedDateType;

  TimeOfDay get selectedTime => _selectedTime;

  void toggleReminder() {
    _isReminderOn = !_isReminderOn;
    notifyListeners();
  }

  void setReminder(bool value) {
    _isReminderOn = value;
    notifyListeners();
  }

  void setSalaryDay(String newDay) {
    _selectedSalaryDay = newDay;
    notifyListeners();
  }

  void setDateType(String newDateType) {
    _selectedDateType = newDateType;
    notifyListeners();
  }

  void setTime(TimeOfDay newTime) {
    _selectedTime = newTime;
    notifyListeners();
  }

  // ==================== SAVINGS =========================

  List<Map<String, dynamic>> get savingsList => _savingsList;

  void setSavingsList(List<Map<String, dynamic>> savings) {
    _savingsList = savings;
    notifyListeners();
  }

  double get totalSavings {
    return _savingsList.fold(0.0, (sum, item) => sum + (item['currentAmount'] ?? 0.0));
  }

  // =========== Monthly Savings Map (Optional) ===========

  void setMonthlySavingsFor(String monthKey, double amount) {
    _monthlySavings[monthKey] = amount;
    notifyListeners();
  }

  double getSavingsForMonth(DateTime date) {
    final key = "${date.year}-${date.month.toString().padLeft(2, '0')}";
    return _monthlySavings[key] ?? 0.0;
  }

  double get previousMonthSavings {
    final now = DateTime.now();
    final prevMonth = DateTime(now.year, now.month - 1);
    return getSavingsForMonth(prevMonth);
  }

  double get savingsPercentageChange {
    final current = totalSavings;
    final previous = previousMonthSavings;

    if (previous > 0) {
      return ((current - previous) / previous) * 100;
    } else if (current > 0) {
      return 100;
    }
    return 0;
  }

  String get savingsPercentageFormatted {
    final change = savingsPercentageChange;
    return (change <= 0 ? "-" : "") + change.toStringAsFixed(0) + "%";
  }

  // ==================== DEBT / LOANS =========================

  List<Map<String, dynamic>> get debtLoans => _debtLoans;

  void setDebtLoans(List<Map<String, dynamic>> debtLoans) {
    _debtLoans = debtLoans;
    notifyListeners();
  }

  void addDebtLoan(Map<String, dynamic> newDebtLoan) {
    _debtLoans.add(newDebtLoan);
    notifyListeners();
  }

  void clearAllDebtLoans() {
    _debtLoans.clear();
    notifyListeners();
  }

  double get totalRemainingDebtToPay {
    return _debtLoans.where((debt) => debt['type'] == 'borrow').fold(0.0, (sum, debt) {
      final totalAmount = (debt['totalAmount'] ?? 0).toDouble();
      final amountPaid = (debt['amountPaid'] ?? 0).toDouble();
      return sum + (totalAmount - amountPaid);
    });
  }

  double get totalRemainingDebtToCollect {
    return _debtLoans.where((debt) => debt['type'] == 'lend').fold(0.0, (sum, debt) {
      final totalAmount = (debt['totalAmount'] ?? 0).toDouble();
      final amountPaid = (debt['amountPaid'] ?? 0).toDouble();
      return sum + (totalAmount - amountPaid);
    });
  }

  double get totalRemainingDebtCombined {
    return totalRemainingDebtToPay + totalRemainingDebtToCollect;
  }

  //////
////////
//
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  ///
  /// code for Remaining
  Map<String, double> _monthlyRemaining = {};

  void setMonthlyRemainingFor(String monthKey, double amount) {
    _monthlyRemaining[monthKey] = amount;
    //notifyListeners();
  }

  double getRemainingForMonth(DateTime date) {
    final key = "${date.year}-${date.month.toString().padLeft(2, '0')}";
    return _monthlyRemaining[key] ?? 0.0;
  }

  double get currentMonthRemaining {
    final now = DateTime.now();
    return getRemainingForMonth(now);
  }

  double get previousMonthRemaining {
    final now = DateTime.now();
    final prevMonth = DateTime(now.year, now.month - 1);
    return getRemainingForMonth(prevMonth);
  }

  double get remainingPercentageChange {
    final current = currentMonthRemaining;
    final previous = previousMonthRemaining;

    if (previous > 0) {
      return ((current - previous) / previous) * 100;
    } else if (current > 0) {
      return 100;
    }
    return 0;
  }

  String get remainingPercentageFormatted {
    final change = remainingPercentageChange;
    return (change <= 0 ? "-" : "") + change.toStringAsFixed(0) + "%";
  }

  String _fixedIncome = '0';

  String get fixedIncome => _fixedIncome;

  Future<void> loadFixedIncome() async {
    _fixedIncome = await BalanceDatabaseHelper().getFixedIncome();
    notifyListeners();
  }

  Future<void> updateFixedIncome(String newAmount) async {
    _fixedIncome = newAmount;
    await BalanceDatabaseHelper().saveFixedIncome(newAmount);
    notifyListeners();
  }
}
