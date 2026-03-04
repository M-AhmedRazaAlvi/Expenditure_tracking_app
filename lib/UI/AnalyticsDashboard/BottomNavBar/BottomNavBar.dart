import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Provider/AppBottomNavProvider/AppBottomNavProvider.dart';
import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../Provider/SettingUpProvider/IncomeProvider/IncomeProvider.dart';
import '../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/HelperFunction/PdfExportHelper.dart';
import '../AnalyticScreens/AnalyticsDashboardScreen.dart';
import '../AnalyticScreens/CustomAnalytics/CustomAnalyticsScreen.dart';
import '../AnalyticScreens/FinancialFacts/FinancialFactsScreen.dart';
import '../AnalyticScreens/LastMonthAnalytics/LastMonthAnalyticsScreen.dart';
import '../AnalyticScreens/LastYearAnalyticsScreen/LastYearAnalyticsScreen.dart';

class AppBottomNavBar extends StatefulWidget {
  @override
  _AppBottomNavBarState createState() => _AppBottomNavBarState();
}

class _AppBottomNavBarState extends State<AppBottomNavBar> {
  final List<Widget> screens = [
    AnalyticsDashboardScreen(),
    LastMonthAnalyticsScreen(),
    LastYearAnalyticsScreen(),
    CustomAnalyticsScreen(),
    FinancialFactsScreen(),
  ];

  final PageStorageBucket bucket = PageStorageBucket();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AppBottomNavProvider>(context, listen: false);
      provider.setCurrentBottomTabIndex(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppBottomNavProvider>(builder: (context, appBottomNavProvider, _) {
      var tapIndex = appBottomNavProvider.currentBottomTabIndex;
      final appColor = Theme.of(context).extension<AppColors>();
      return Scaffold(
        backgroundColor: appColor?.colorAFB,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: appColor?.colorAFB,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, size: 14.sp, color: appColor?.grey937),
            onPressed: () => Navigator.of(context).pop(),
          ),
          centerTitle: true,
          title: Text(
            tapIndex == 3
                ? "Custom Analytics"
                : tapIndex == 4
                    ? "Financial Facts"
                    : "Analytics",
            style: AppTextStyle().regularText().copyWith(
                  fontWeight: FontWeight.w600,
                  color: appColor?.grey937,
                ),
          ),
          actions: [
            Container(
              margin: EdgeInsetsDirectional.only(end: 12.w),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: appColor!.grey7EB)),
              child: IconButton(
                icon: Icon(Icons.file_download_outlined, color: appColor.grey563),
                onPressed: () async {
                  String title = "Analytics Report";
                  List<Map<String, String>> data = [];
                  final now = DateTime.now();
                  if (tapIndex == 0) {
                    title = "This Month Analytics - Complete Data";
                    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
                    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
                    final incomeProvider = Provider.of<IncomeProvider>(context, listen: false);
                    double income = incomeProvider.totalIncome;
                    double expenses = addExpenseProvider.totalMonthlyExpense;
                    double savings = settingUpProvider.totalSavings;
                    double budget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                    double remaining = (budget - expenses - savings).clamp(0, budget);
                    double totalAmount = remaining + expenses + savings;
                    double previousExpense = addExpenseProvider.totalPreviousMonthExpense;
                    double expenseChange = previousExpense > 0
                        ? ((expenses - previousExpense) / previousExpense) * 100
                        : (expenses > 0 ? 100 : 0);
                    double incomeChange = incomeProvider.incomePercentageChange;
                    double savingsChange = settingUpProvider.savingsPercentageChange;
                    double remainingChange = settingUpProvider.remainingPercentageChange;
                    double dailyAverage = addExpenseProvider.dailyAverage;
                    double weeklyAverage = addExpenseProvider.weeklyAverage;
                    double monthlyAverage = addExpenseProvider.monthlyAverage;
                    Map<String, double> categoryTotals = {};
                    for (var expense in addExpenseProvider.currentMonthExpenses) {
                      categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
                    }
                    var sortedCategories = categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                    Map<String, double> styleTotals = {"Essential": 0.0, "Luxury": 0.0, "None": 0.0};
                    for (var expense in addExpenseProvider.currentMonthExpenses) {
                      styleTotals["Essential"] =
                          styleTotals["Essential"]! + expense.amount * 0.6; // Example distribution
                      styleTotals["Luxury"] = styleTotals["Luxury"]! + expense.amount * 0.3;
                      styleTotals["None"] = styleTotals["None"]! + expense.amount * 0.1;
                    }
                    List<double> spendingByDay = List.filled(7, 0.0);
                    for (var expense in addExpenseProvider.currentMonthExpenses) {
                      int weekday = expense.date.weekday % 7;
                      spendingByDay[weekday] += expense.amount;
                    }

                    data = [
                      {"label": "=== REPORT INFORMATION ===", "value": ""},
                      {"label": "Report Date", "value": "${now.day}/${now.month}/${now.year}"},
                      {"label": "Period", "value": "Current Month"},
                      {"label": "Generated At", "value": "${now.hour}:${now.minute.toString().padLeft(2, '0')}"},
                      {"label": "", "value": ""},
                      {"label": "=== BASIC FINANCIAL OVERVIEW ===", "value": ""},
                      {"label": "Total Income", "value": "\$${income.toStringAsFixed(2)}"},
                      {"label": "Total Expenses", "value": "\$${expenses.toStringAsFixed(2)}"},
                      {"label": "Total Savings", "value": "\$${savings.toStringAsFixed(2)}"},
                      {"label": "Remaining Budget", "value": "\$${remaining.toStringAsFixed(2)}"},
                      {"label": "Total Budget", "value": "\$${budget.toStringAsFixed(2)}"},
                      {"label": "Total Amount", "value": "\$${totalAmount.toStringAsFixed(2)}"},
                      {"label": "", "value": ""},
                      {"label": "=== PERCENTAGE BREAKDOWN ===", "value": ""},
                      {
                        "label": "Remaining Percentage",
                        "value": "${totalAmount > 0 ? ((remaining / totalAmount) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {
                        "label": "Expense Percentage",
                        "value": "${totalAmount > 0 ? ((expenses / totalAmount) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {
                        "label": "Savings Percentage",
                        "value": "${totalAmount > 0 ? ((savings / totalAmount) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {
                        "label": "Expense-Budget Ratio",
                        "value": "${budget > 0 ? ((expenses / budget) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {
                        "label": "Savings-Income Ratio",
                        "value": "${income > 0 ? ((savings / income) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {"label": "", "value": ""},
                      {"label": "=== CHANGE IN MONTH ===", "value": ""},
                      {"label": "Income Change", "value": "${incomeChange.toStringAsFixed(1)}%"},
                      {"label": "Expense Change", "value": "${expenseChange.toStringAsFixed(1)}%"},
                      {"label": "Savings Change", "value": "${savingsChange.toStringAsFixed(1)}%"},
                      {"label": "Remaining Change", "value": "${remainingChange.toStringAsFixed(1)}%"},
                      {"label": "", "value": ""},
                      {"label": "=== SPENDING AVERAGES ===", "value": ""},
                      {"label": "Daily Average", "value": "\$${dailyAverage.toStringAsFixed(2)}"},
                      {"label": "Weekly Average", "value": "\$${weeklyAverage.toStringAsFixed(2)}"},
                      {"label": "Monthly Average", "value": "\$${monthlyAverage.toStringAsFixed(2)}"},
                      {"label": "", "value": ""},
                      {"label": "=== TOP SPENDING CATEGORIES ===", "value": ""},
                    ];

                    for (int i = 0; i < sortedCategories.take(5).length; i++) {
                      var category = sortedCategories[i];
                      data.add(
                          {"label": "${i + 1}. ${category.key}", "value": "\$${category.value.toStringAsFixed(2)}"});
                    }

                    data.addAll([
                      {"label": "", "value": ""},
                      {"label": "=== SPENDING STYLE BREAKDOWN ===", "value": ""},
                      {"label": "Essential Spending", "value": "\$${styleTotals['Essential']!.toStringAsFixed(2)}"},
                      {"label": "Luxury Spending", "value": "\$${styleTotals['Luxury']!.toStringAsFixed(2)}"},
                      {"label": "Other Spending", "value": "\$${styleTotals['None']!.toStringAsFixed(2)}"},
                      {"label": "", "value": ""},
                      {"label": "=== WEEKLY SPENDING PATTERN ===", "value": ""},
                      {"label": "Sunday", "value": "\$${spendingByDay[0].toStringAsFixed(2)}"},
                      {"label": "Monday", "value": "\$${spendingByDay[1].toStringAsFixed(2)}"},
                      {"label": "Tuesday", "value": "\$${spendingByDay[2].toStringAsFixed(2)}"},
                      {"label": "Wednesday", "value": "\$${spendingByDay[3].toStringAsFixed(2)}"},
                      {"label": "Thursday", "value": "\$${spendingByDay[4].toStringAsFixed(2)}"},
                      {"label": "Friday", "value": "\$${spendingByDay[5].toStringAsFixed(2)}"},
                      {"label": "Saturday", "value": "\$${spendingByDay[6].toStringAsFixed(2)}"},
                    ]);
                  } else if (tapIndex == 1) {
                    title = "Last Month Analytics - Complete Data";
                    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
                    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
                    final months = [
                      DateTime(now.year, now.month - 1),
                      DateTime(now.year, now.month - 2),
                    ];

                    data = [
                      {"label": "=== REPORT INFORMATION ===", "value": ""},
                      {"label": "Report Date", "value": "${now.day}/${now.month}/${now.year}"},
                      {"label": "Period", "value": "Last 2 Months Analysis"},
                      {"label": "Generated At", "value": "${now.hour}:${now.minute.toString().padLeft(2, '0')}"},
                      {"label": "", "value": ""},
                    ];

                    for (int i = 0; i < months.length; i++) {
                      final month = months[i];
                      final monthName = "${month.month}/${month.year}";
                      final expenses = addExpenseProvider.expenses
                          .where((e) => e.date.year == month.year && e.date.month == month.month)
                          .toList();
                      double totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
                      double savings = settingUpProvider.getSavingsForMonth(month);
                      double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                      double remaining = (monthlyBudget - totalExpenses - savings).clamp(0, monthlyBudget);
                      double total = totalExpenses + savings + remaining;
                      double remainingPercent = total > 0 ? (remaining / total) : 0;
                      double expensePercent = total > 0 ? (totalExpenses / total) : 0;
                      double savingsPercent = total > 0 ? (savings / total) : 0;
                      double avgPerDay =
                          expenses.isNotEmpty ? (totalExpenses / DateTime(month.year, month.month + 1, 0).day) : 0.0;

                      data.addAll([
                        {"label": "=== MONTH ${i + 1}: $monthName ===", "value": ""},
                        {"label": "Total Expenses", "value": "\$${totalExpenses.toStringAsFixed(2)}"},
                        {"label": "Savings", "value": "\$${savings.toStringAsFixed(2)}"},
                        {"label": "Remaining", "value": "\$${remaining.toStringAsFixed(2)}"},
                        {"label": "Budget", "value": "\$${monthlyBudget.toStringAsFixed(2)}"},
                        {"label": "Total Amount", "value": "\$${total.toStringAsFixed(2)}"},
                        {"label": "Expense Items Count", "value": "${expenses.length}"},
                        {"label": "Average Per Day", "value": "\$${avgPerDay.toStringAsFixed(2)}"},
                        {"label": "Remaining %", "value": "${(remainingPercent * 100).toStringAsFixed(1)}%"},
                        {"label": "Expense %", "value": "${(expensePercent * 100).toStringAsFixed(1)}%"},
                        {"label": "Savings %", "value": "${(savingsPercent * 100).toStringAsFixed(1)}%"},
                        {"label": "", "value": ""},
                      ]);
                    }
                  } else if (tapIndex == 2) {
                    title = "Last Year Analytics - Complete Data";
                    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
                    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
                    final years = List.generate(5, (i) => DateTime(now.year - 1 - i));
                    data = [
                      {"label": "=== REPORT INFORMATION ===", "value": ""},
                      {"label": "Report Date", "value": "${now.day}/${now.month}/${now.year}"},
                      {"label": "Period", "value": "Last 5 Years Analysis"},
                      {"label": "Generated At", "value": "${now.hour}:${now.minute.toString().padLeft(2, '0')}"},
                      {"label": "", "value": ""},
                    ];

                    for (int i = 0; i < years.length; i++) {
                      final yearDate = years[i];
                      final year = yearDate.year;
                      final expenses = addExpenseProvider.expenses.where((e) => e.date.year == year).toList();
                      double totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
                      double savings = 0.0;
                      for (int m = 1; m <= 12; m++) {
                        savings += settingUpProvider.getSavingsForMonth(DateTime(year, m));
                      }
                      double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                      double yearlyBudget = monthlyBudget * 12;
                      double remaining = (yearlyBudget - totalExpenses - savings).clamp(0, yearlyBudget);
                      double total = totalExpenses + savings + remaining;
                      double remainingPercent = total > 0 ? (remaining / total) : 0;
                      double expensePercent = total > 0 ? (totalExpenses / total) : 0;
                      double savingsPercent = total > 0 ? (savings / total) : 0;
                      double avgPerMonth = totalExpenses / 12;
                      double avgPerDay = totalExpenses / 365;
                      double budgetUsedPercent = yearlyBudget > 0 ? ((totalExpenses / yearlyBudget) * 100) : 0;

                      data.addAll([
                        {"label": "=== YEAR ${i + 1}: $year ===", "value": ""},
                        {"label": "Total Expenses", "value": "\$${totalExpenses.toStringAsFixed(2)}"},
                        {"label": "Total Savings", "value": "\$${savings.toStringAsFixed(2)}"},
                        {"label": "Remaining", "value": "\$${remaining.toStringAsFixed(2)}"},
                        {"label": "Yearly Budget", "value": "\$${yearlyBudget.toStringAsFixed(2)}"},
                        {"label": "Total Amount", "value": "\$${total.toStringAsFixed(2)}"},
                        {"label": "Total Transactions", "value": "${expenses.length}"},
                        {"label": "Average Per Month", "value": "\$${avgPerMonth.toStringAsFixed(2)}"},
                        {"label": "Average Per Day", "value": "\$${avgPerDay.toStringAsFixed(2)}"},
                        {"label": "Budget Used %", "value": "${budgetUsedPercent.toStringAsFixed(1)}%"},
                        {"label": "Remaining %", "value": "${(remainingPercent * 100).toStringAsFixed(1)}%"},
                        {"label": "Expense %", "value": "${(expensePercent * 100).toStringAsFixed(1)}%"},
                        {"label": "Savings %", "value": "${(savingsPercent * 100).toStringAsFixed(1)}%"},
                        {"label": "", "value": ""},
                      ]);
                    }
                  } else if (tapIndex == 3) {
                    title = "Custom Analytics - Complete Data";
                    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
                    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
                    double totalExpenses = addExpenseProvider.expenses.fold(0.0, (sum, e) => sum + e.amount);
                    int totalTransactions = addExpenseProvider.expenses.length;
                    double averageTransaction = totalTransactions > 0 ? (totalExpenses / totalTransactions) : 0.0;
                    Map<String, double> categoryTotals = {};
                    for (var expense in addExpenseProvider.expenses) {
                      categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
                    }
                    var sortedCategories = categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                    Map<String, double> monthlyTotals = {};
                    for (var expense in addExpenseProvider.expenses) {
                      final key = "${expense.date.year}-${expense.date.month.toString().padLeft(2, '0')}";
                      monthlyTotals[key] = (monthlyTotals[key] ?? 0) + expense.amount;
                    }
                    var sortedMonths = monthlyTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

                    data = [
                      {"label": "=== REPORT INFORMATION ===", "value": ""},
                      {"label": "Report Date", "value": "${now.day}/${now.month}/${now.year}"},
                      {"label": "Period", "value": "All Time Data (Custom Range)"},
                      {"label": "Generated At", "value": "${now.hour}:${now.minute.toString().padLeft(2, '0')}"},
                      {"label": "", "value": ""},
                      {"label": "=== OVERALL SUMMARY ===", "value": ""},
                      {"label": "Total Expenses", "value": "\$${totalExpenses.toStringAsFixed(2)}"},
                      {"label": "Total Transactions", "value": "$totalTransactions"},
                      {"label": "Average Transaction", "value": "\$${averageTransaction.toStringAsFixed(2)}"},
                      {"label": "", "value": ""},
                      {"label": "=== TOP SPENDING CATEGORIES ===", "value": ""},
                    ];
                    for (int i = 0; i < sortedCategories.take(10).length; i++) {
                      var category = sortedCategories[i];
                      data.add(
                          {"label": "${i + 1}. ${category.key}", "value": "\$${category.value.toStringAsFixed(2)}"});
                    }

                    data.addAll([
                      {"label": "", "value": ""},
                      {"label": "=== TOP SPENDING MONTHS ===", "value": ""},
                    ]);
                    for (int i = 0; i < sortedMonths.take(10).length; i++) {
                      var month = sortedMonths[i];
                      data.add({"label": "${i + 1}. ${month.key}", "value": "\$${month.value.toStringAsFixed(2)}"});
                    }

                    data.addAll([
                      {"label": "", "value": ""},
                      {"label": "=== SAVINGS GOALS DATA ===", "value": ""},
                    ]);
                    double totalSavings = 0.0;
                    for (var saving in settingUpProvider.savingsList) {
                      totalSavings += (saving["currentAmount"] is num) ? saving["currentAmount"].toDouble() : 0.0;
                    }
                    data.addAll([
                      {"label": "Total Savings Amount", "value": "\$${totalSavings.toStringAsFixed(2)}"},
                      {"label": "Number of Savings Goals", "value": "${settingUpProvider.savingsList.length}"},
                      {"label": "", "value": ""},
                      {"label": "Note", "value": "Configure custom date range for detailed analysis"},
                    ]);
                  } else if (tapIndex == 4) {
                    title = "Financial Facts - Complete Data";
                    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
                    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
                    final incomeProvider = Provider.of<IncomeProvider>(context, listen: false);
                    double totalIncome = incomeProvider.totalIncome;
                    double totalExpenses = addExpenseProvider.totalMonthlyExpense;
                    double totalSavings = settingUpProvider.totalSavings;
                    double netWorth = totalIncome - totalExpenses;
                    double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                    double remaining = (monthlyBudget - totalExpenses - totalSavings).clamp(0, monthlyBudget);
                    final Map<String, double> categoryTotals = {};
                    for (var e in addExpenseProvider.currentMonthExpenses) {
                      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
                    }
                    double totalLifestyleSpending = categoryTotals.values.fold(0.0, (sum, value) => sum + value);
                    var leastUsed = categoryTotals.entries.where((e) => e.value > 0).toList()
                      ..sort((a, b) => a.value.compareTo(b.value));
                    final Map<String, double> monthTotals = {};
                    for (var e in addExpenseProvider.expenses) {
                      final key = "${e.date.year}-${e.date.month.toString().padLeft(2, '0')}";
                      monthTotals[key] = (monthTotals[key] ?? 0) + e.amount;
                    }
                    var sortedMonths = monthTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                    List<double> spendingByDay = List.filled(7, 0.0);
                    for (var expense in addExpenseProvider.currentMonthExpenses) {
                      int weekday = expense.date.weekday % 7;
                      spendingByDay[weekday] += expense.amount;
                    }
                    List<double> spendingByMonth = List.filled(12, 0.0);
                    final yearExpenses = addExpenseProvider.expenses.where((e) => e.date.year == now.year).toList();
                    for (var expense in yearExpenses) {
                      int month = expense.date.month;
                      spendingByMonth[month - 1] += expense.amount;
                    }
                    data = [
                      {"label": "=== REPORT INFORMATION ===", "value": ""},
                      {"label": "Report Date", "value": "${now.day}/${now.month}/${now.year}"},
                      {"label": "Period", "value": "Financial Overview & Facts"},
                      {"label": "Generated At", "value": "${now.hour}:${now.minute.toString().padLeft(2, '0')}"},
                      {"label": "", "value": ""},
                      {"label": "=== FINANCIAL OVERVIEW ===", "value": ""},
                      {"label": "Total Income", "value": "\$${totalIncome.toStringAsFixed(2)}"},
                      {"label": "Total Expenses", "value": "\$${totalExpenses.toStringAsFixed(2)}"},
                      {"label": "Total Savings", "value": "\$${totalSavings.toStringAsFixed(2)}"},
                      {"label": "Net Worth", "value": "\$${netWorth.toStringAsFixed(2)}"},
                      {"label": "Remaining Budget", "value": "\$${remaining.toStringAsFixed(2)}"},
                      {"label": "Monthly Budget", "value": "\$${monthlyBudget.toStringAsFixed(2)}"},
                      {"label": "", "value": ""},
                      {"label": "=== FINANCIAL RATIOS ===", "value": ""},
                      {
                        "label": "Expense-Income Ratio",
                        "value": "${totalIncome > 0 ? ((totalExpenses / totalIncome) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {
                        "label": "Savings Rate",
                        "value": "${totalIncome > 0 ? ((totalSavings / totalIncome) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {
                        "label": "Budget Utilization",
                        "value":
                            "${monthlyBudget > 0 ? ((totalExpenses / monthlyBudget) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {"label": "", "value": ""},
                      {"label": "=== LIFESTYLE SPENDING ===", "value": ""},
                      {
                        "label": "Income Suitable for Lifestyle",
                        "value": "\$${totalLifestyleSpending.toStringAsFixed(2)}"
                      },
                      {
                        "label": "Lifestyle vs Income Ratio",
                        "value":
                            "${totalIncome > 0 ? ((totalLifestyleSpending / totalIncome) * 100).toStringAsFixed(1) : '0'}%"
                      },
                      {"label": "", "value": ""},
                      {"label": "=== LEAST USED EXPENSE ITEMS ===", "value": ""},
                    ];
                    for (int i = 0; i < leastUsed.take(5).length; i++) {
                      var item = leastUsed[i];
                      data.add({"label": "${i + 1}. ${item.key}", "value": "\$${item.value.toStringAsFixed(2)}"});
                    }
                    data.addAll([
                      {"label": "", "value": ""},
                      {"label": "=== MOST SPENT MONTHS ===", "value": ""},
                    ]);
                    for (int i = 0; i < sortedMonths.take(5).length; i++) {
                      var month = sortedMonths[i];
                      data.add({"label": "${i + 1}. ${month.key}", "value": "\$${month.value.toStringAsFixed(2)}"});
                    }
                    data.addAll([
                      {"label": "", "value": ""},
                      {"label": "=== DAILY SPENDING PATTERN ===", "value": ""},
                      {"label": "Sunday", "value": "\$${spendingByDay[0].toStringAsFixed(2)}"},
                      {"label": "Monday", "value": "\$${spendingByDay[1].toStringAsFixed(2)}"},
                      {"label": "Tuesday", "value": "\$${spendingByDay[2].toStringAsFixed(2)}"},
                      {"label": "Wednesday", "value": "\$${spendingByDay[3].toStringAsFixed(2)}"},
                      {"label": "Thursday", "value": "\$${spendingByDay[4].toStringAsFixed(2)}"},
                      {"label": "Friday", "value": "\$${spendingByDay[5].toStringAsFixed(2)}"},
                      {"label": "Saturday", "value": "\$${spendingByDay[6].toStringAsFixed(2)}"},
                      {"label": "", "value": ""},
                      {"label": "=== MONTHLY SPENDING PATTERN (${now.year}) ===", "value": ""},
                      {"label": "January", "value": "\$${spendingByMonth[0].toStringAsFixed(2)}"},
                      {"label": "February", "value": "\$${spendingByMonth[1].toStringAsFixed(2)}"},
                      {"label": "March", "value": "\$${spendingByMonth[2].toStringAsFixed(2)}"},
                      {"label": "April", "value": "\$${spendingByMonth[3].toStringAsFixed(2)}"},
                      {"label": "May", "value": "\$${spendingByMonth[4].toStringAsFixed(2)}"},
                      {"label": "June", "value": "\$${spendingByMonth[5].toStringAsFixed(2)}"},
                      {"label": "July", "value": "\$${spendingByMonth[6].toStringAsFixed(2)}"},
                      {"label": "August", "value": "\$${spendingByMonth[7].toStringAsFixed(2)}"},
                      {"label": "September", "value": "\$${spendingByMonth[8].toStringAsFixed(2)}"},
                      {"label": "October", "value": "\$${spendingByMonth[9].toStringAsFixed(2)}"},
                      {"label": "November", "value": "\$${spendingByMonth[10].toStringAsFixed(2)}"},
                      {"label": "December", "value": "\$${spendingByMonth[11].toStringAsFixed(2)}"},
                    ]);
                  }
                  final pdfBytes = await PdfExportHelper.generateAnalyticsPdf(title: title, data: data);
                  final filePath = await PdfExportHelper.savePdf(
                      pdfBytes, '${title.replaceAll(' ', '_')}_${now.day}_${now.month}_${now.year}.pdf');
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('PDF saved to: $filePath'),
                      duration: Duration(seconds: 3),
                      action: SnackBarAction(
                        label: 'OK',
                        onPressed: () {},
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        body: PageStorage(
          child: screens[appBottomNavProvider.currentBottomTabIndex],
          bucket: bucket,
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            height: 55.h,
            child: BottomAppBar(
              elevation: 10,
              color: appColor.colorAFB,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround, // ✅ Ensure spacing
                children: [
                  _bottomNavItem(appColor, context, 0, AssetsImages.monthIcon, "This Month", appBottomNavProvider),
                  _bottomNavItem(appColor, context, 1, AssetsImages.lastMonthIcon, "Last Months", appBottomNavProvider),
                  _bottomNavItem(appColor, context, 2, AssetsImages.lastYear, "Last Years", appBottomNavProvider),
                  _bottomNavItem(appColor, context, 3, AssetsImages.custom, "Custom", appBottomNavProvider),
                  _bottomNavItem(appColor, context, 4, AssetsImages.facts, "Financial", appBottomNavProvider),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _bottomNavItem(AppColors appColor, BuildContext context, int index, String icon, String label,
      AppBottomNavProvider appBottomNavProvider) {
    bool isSelected = appBottomNavProvider.currentBottomTabIndex == index;

    return InkWell(
      onTap: () {
        appBottomNavProvider.setCurrentBottomTabIndex(index);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        children: [
          SvgPicture.asset(
            icon,
            color: isSelected ? ColorConstants.blue8E0 : appColor.grey151,
            height: 18.sp,
            width: 18.sp,
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyle().regularText().copyWith(
                  color: isSelected ? ColorConstants.blue8E0 : appColor.grey151,
                  fontSize: 9.sp,
                ),
          ),
        ],
      ),
    );
  }
}
