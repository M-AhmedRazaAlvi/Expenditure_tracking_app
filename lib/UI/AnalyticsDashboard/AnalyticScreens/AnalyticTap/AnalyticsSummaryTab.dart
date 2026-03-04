import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:expenditure_tracking_app/Provider/SettingUpProvider/IncomeProvider/IncomeProvider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../Components/Text/TextStyle.dart';
import '../../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../../../../Services/ExpenseDatabaseHelper/SubcategoryStatusHelper.dart';
import '../../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../../Utils/Constant/AssetImages.dart';
import '../../../../../Utils/Constant/ColorConstants.dart';
import '../../../../Components/CommonWidget/CustomBarChart.dart';
import '../../../../Components/CommonWidget/CustomColumnText.dart';
import '../../../../Components/CommonWidget/CustomNoDataWidget.dart';
import '../../../../Components/CommonWidget/CustomRightCircleShowDetailsCard/CustomShowDetailsCard.dart';
import '../../../../Components/SummaryCard/BudgetSummaryCard.dart';

final Map<String, Color> styleColorMap = {
  "Essential": ColorConstants.green83E,
  "Luxury": ColorConstants.red171,
  "None": ColorConstants.blue8E0,
};

class AnalyticsSummaryTab extends StatefulWidget {
  const AnalyticsSummaryTab({super.key});

  @override
  State<AnalyticsSummaryTab> createState() => _AnalyticsSummaryTabState();
}

class _AnalyticsSummaryTabState extends State<AnalyticsSummaryTab> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
      final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
      final incomeProvider = Provider.of<IncomeProvider>(context, listen: false);

      // Load expenses, then update total spent budget
      addExpenseProvider.loadExpenses().then((_) {
        addExpenseProvider.refreshTotalSpentBudget(
          savings: settingUpProvider.totalSavings,
          debt: settingUpProvider.totalRemainingDebtCombined,
        );
        // Optional: Update UI if needed
        setState(() {});
      });

      // Fetch incomes
      incomeProvider.fetchIncomes();
    });
  }

  @override
  Widget build(BuildContext context) {
    final incomeProvider = Provider.of<IncomeProvider>(context);
    String incomeChangeStr = (incomeProvider.incomePercentageChange <= 0 ? "" : "") +
        incomeProvider.incomePercentageChange.toStringAsFixed(0) +
        "%";
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context);
    final settingUpProvider = Provider.of<SettingUpProvider>(context);
    double currentExpense = addExpenseProvider.totalMonthlyExpense;
    double previousExpense = addExpenseProvider.totalPreviousMonthExpense;
    double expenseChange = 0;
    if (previousExpense > 0) {
      expenseChange = ((currentExpense - previousExpense) / previousExpense) * 100;
    } else if (currentExpense > 0) {
      expenseChange = 100;
    }
    String expenseChangeStr = (expenseChange <= 0 ? "" : "") + expenseChange.toStringAsFixed(0) + "%";
    double totalMonthlyExpense = addExpenseProvider.totalMonthlyExpense;
    double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
    double savings = settingUpProvider.totalSavings;
    double remaining = (monthlyBudget - totalMonthlyExpense - savings).clamp(0, monthlyBudget);
    final now = DateTime.now();
    final key = "${now.year}-${now.month.toString().padLeft(2, '0')}";
    settingUpProvider.setMonthlyRemainingFor(key, remaining);
    String remainingChangeStr = settingUpProvider.remainingPercentageFormatted;
    String savingsChangeStr = settingUpProvider.savingsPercentageFormatted;
    double TotalAmount = remaining + totalMonthlyExpense + savings;
    double remainingPercentage = TotalAmount > 0 ? (remaining / TotalAmount) : 0;
    double expensePercentage = TotalAmount > 0 ? (totalMonthlyExpense / TotalAmount) : 0;
    double savingsPercentage = TotalAmount > 0 ? (savings / TotalAmount) : 0;
    final appColor = Theme.of(context).extension<AppColors>();
    return Padding(
      padding: EdgeInsets.all(16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            decoration: BoxDecoration(
              color: appColor?.green6FF,
              image: DecorationImage(
                image: AssetImage(AssetsImages.image3),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                    context.watch<ThemeProvider>().isDarkMode ? appColor!.green6FF : Colors.transparent,
                    BlendMode.srcOver),
              ),
              borderRadius: BorderRadius.circular(12.sp),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Change in Month".tr(),
                  style: AppTextStyle().regularText().copyWith(
                        fontWeight: FontWeight.w600,
                        color: appColor?.grey828,
                      ),
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomColumnText(
                        title: "Income".tr(),
                        percentage: incomeChangeStr,
                        isPositive: incomeProvider.incomePercentageChange >= 0),
                    _divider(),
                    CustomColumnText(
                        title: "Expense".tr(), percentage: expenseChangeStr, isPositive: expenseChange >= 0),
                    _divider(),
                    CustomColumnText(
                        title: "Saving".tr(),
                        percentage: savingsChangeStr,
                        isPositive: settingUpProvider.savingsPercentageChange >= 0),
                    _divider(),
                    CustomColumnText(
                        title: "Remaining".tr(),
                        percentage: remainingChangeStr,
                        isPositive: settingUpProvider.remainingPercentageChange >= 0),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              (remaining == 0 && totalMonthlyExpense == 0 && savings == 0)
                  ? buildCustomCardWidget(appColor!, "Summary Overview".tr())
                  : CustomShowDetailsCard(
                      title: "Summary Overview".tr(),
                      percentages: [
                        remainingPercentage,
                        expensePercentage,
                        savingsPercentage,
                      ],
                      colors: [
                        ColorConstants.green83E,
                        ColorConstants.red171,
                        ColorConstants.blue8E0,
                      ],
                      centerText: 'Income'.tr(),
                      centerValue: incomeProvider.totalIncome.toStringAsFixed(0),
                      summaryData: [
                        {
                          "color": ColorConstants.green83E,
                          "label": "Remaining".tr(),
                          "value": remaining.toStringAsFixed(0),
                        },
                        {
                          "color": ColorConstants.red171,
                          "label": "Expenses".tr(),
                          "value": totalMonthlyExpense.toStringAsFixed(0),
                        },
                        {
                          "color": ColorConstants.blue8E0,
                          "label": "Savings".tr(),
                          "value": savings.toStringAsFixed(0),
                        },
                      ],
                    ),
              FutureBuilder<Widget>(
                future: buildSpendingBreakdownWidget(context, appColor),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  return snapshot.data!;
                },
              ),
              FutureBuilder<Map<String, double>>(
                future: getSpendingByStyle(context),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final styleTotals = snapshot.data!;
                  final total = styleTotals.values.fold(0.0, (a, b) => a + b);

                  if (total == 0) {
                    return buildCustomCardWidget(appColor, "Spending Style".tr());
                  }

                  final List<double> percentages = [];
                  final List<Color> colors = [];
                  final List<Map<String, dynamic>> summaryData = [];

                  styleTotals.forEach((style, value) {
                    if (value > 0) {
                      percentages.add(total > 0 ? value / total : 0.0);
                      colors.add(styleColorMap[style] ?? ColorConstants.grey563);
                      summaryData.add({
                        "color": styleColorMap[style] ?? ColorConstants.grey563,
                        "label": style.tr(),
                        "value": value.toStringAsFixed(0),
                      });
                    }
                  });

                  return CustomShowDetailsCard(
                    title: "Spending Style".tr(),
                    percentages: percentages,
                    colors: colors,
                    centerText: '',
                    centerValue: total.toStringAsFixed(0),
                    summaryData: summaryData,
                  );
                },
              ),
              buildSpendingAverageWidget(context, appColor),
              SizedBox(
                height: 10.h,
              ),
              buildTotalBudgetWidget(context, appColor),
              SizedBox(
                height: 10.h,
              ),
              FutureBuilder<Map<String, dynamic>>(
                future: getBudgetDistribution(context),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  final data = snapshot.data!;
                  final percentages = data["percentages"] as List<double>;
                  final centerValue = data["centerValue"] ?? "0";

                  // Empty condition: no data to show
                  if (percentages.isEmpty || centerValue == "0" || centerValue == "0.0") {
                    return buildCustomCardWidget(appColor, "Budget Distribution".tr());
                  }

                  return CustomShowDetailsCard(
                    title: "Budget Distribution".tr(),
                    percentages: percentages,
                    colors: data["colors"],
                    centerText: 'Budget'.tr(),
                    centerValue: centerValue,
                    summaryData: data["summaryData"],
                  );
                },
              ),
              Builder(
                builder: (context) {
                  final savingsData = getSavingsGoals(context);
                  final percentages = savingsData["percentages"] as List<double>;
                  final centerValue = savingsData["centerValue"] ?? "0";

                  if (percentages.isEmpty || centerValue == "0" || centerValue == "0.0") {
                    return buildCustomCardWidget(appColor, "Savings Goals".tr());
                  }

                  return CustomShowDetailsCard(
                    title: "Savings Goals".tr(),
                    percentages: percentages,
                    colors: savingsData["colors"],
                    centerText: '',
                    centerValue: centerValue,
                    summaryData: savingsData["summaryData"],
                  );
                },
              ),
              CustomBarChart(
                title: "Daily Spending based on week days".tr(),
                monthDayList: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"],
                spendingPercentages: getWeeklySpendingByDay(context),
                maxY: 100,
                tooltipColor: ColorConstants.whiteColor,
                textColor: ColorConstants.blackColor,
              ),
              SizedBox(
                height: 20.h,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildTotalBudgetWidget(BuildContext context, AppColors? appColor) {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context);
    final settingUpProvider = Provider.of<SettingUpProvider>(context);

    final double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
    final List expenses = addExpenseProvider.expenses;
    if (expenses.isEmpty || monthlyBudget == 0.0) {
      return buildCustomCardWidget(appColor, "Total Budget".tr());
    }

    final double totalSpentBudget = addExpenseProvider.totalSpentBudget;
    final double remainingBudget = (monthlyBudget - totalSpentBudget).clamp(0, monthlyBudget);
    final double allocatedPercent = monthlyBudget > 0 ? (totalSpentBudget / monthlyBudget) * 100 : 0;
    return BudgetSummaryCard(
      title: "Total Budget".tr(),
      budgetData: [
        {"title": "Total Budget".tr(), "amount": totalSpentBudget.toStringAsFixed(0)},
        {"title": "Spent From Budget".tr(), "amount": remainingBudget.toStringAsFixed(0)},
        {"title": "Allocated Budget".tr(), "amount": "${allocatedPercent.toStringAsFixed(0)}%"},
      ],
    );
  }

  Future<Widget> buildSpendingBreakdownWidget(BuildContext context, AppColors? appColor) async {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
    final categoryTotals = <String, double>{};
    final noneTotal = <String, double>{};
    for (var expense in addExpenseProvider.currentMonthExpenses) {
      categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    // Calculate 'None' style total
    double noneAmount = 0.0;
    for (var expense in addExpenseProvider.currentMonthExpenses) {
      final status =
          await SubcategoryStatusHelper.getSubcategoryStatus(expense.category, expense.subcategory) ?? "None";
      if (status == "None") {
        noneAmount += expense.amount;
      }
    }

    if (categoryTotals.isEmpty && noneAmount == 0.0) {
      return buildCustomCardWidget(appColor, "Spending Breakdown".tr());
    }
    final sortedEntries = categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final topCategories = sortedEntries.take(4).toList();
    final others = sortedEntries.skip(4).toList();
    final total = categoryTotals.values.fold(0.0, (sum, value) => sum + value) + noneAmount;
    final allColors = [
      ColorConstants.green83E,
      ColorConstants.blue8E0,
      ColorConstants.grey7EB,
      ColorConstants.grey5DB,
      ColorConstants.grey3AF,
      ColorConstants.red171,
      ColorConstants.colorAFB,
    ];

    List<Map<String, dynamic>> summaryData = [];
    List<double> percentages = [];
    List<Color> colors = [];

    for (int i = 0; i < topCategories.length; i++) {
      final entry = topCategories[i];
      final percentage = total > 0 ? entry.value / total : 0.0;

      summaryData.add({
        "color": allColors[i % allColors.length],
        "label": entry.key,
        "value": entry.value.toStringAsFixed(0),
      });

      percentages.add(percentage);
      colors.add(allColors[i % allColors.length]);
    }
    if (noneAmount > 0) {
      final percentage = total > 0 ? noneAmount / total : 0.0;
      summaryData.add({
        "color": styleColorMap["None"] ?? ColorConstants.grey563,
        "label": "None".tr(),
        "value": noneAmount.toStringAsFixed(0),
      });
      percentages.add(percentage);
      colors.add(styleColorMap["None"] ?? ColorConstants.grey563);
    }
    if (others.isNotEmpty) {
      final othersTotal = others.fold(0.0, (sum, e) => sum + e.value);
      final percentage = total > 0 ? othersTotal / total : 0.0;

      summaryData.add({
        "color": allColors[summaryData.length % allColors.length],
        "label": "Others".tr(),
        "value": othersTotal.toStringAsFixed(0),
      });

      percentages.add(percentage);
      colors.add(allColors[summaryData.length % allColors.length]);
    }

    return CustomShowDetailsCard(
      title: "Spending Breakdown".tr(),
      percentages: percentages,
      colors: colors,
      centerText: "",
      centerValue: total.toStringAsFixed(0),
      summaryData: summaryData,
    );
  }

  Widget buildSpendingAverageWidget(BuildContext context, AppColors? appColor) {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context);
    final isDataEmpty = addExpenseProvider.dailyAverage == 0.0 &&
        addExpenseProvider.weeklyAverage == 0.0 &&
        addExpenseProvider.monthlyAverage == 0.0;

    if (isDataEmpty) {
      return buildCustomCardWidget(appColor, "Spending Average".tr());
    }

    return BudgetSummaryCard(
      title: "Spending Average".tr(),
      budgetData: [
        {
          "title": "Daily Average".tr(),
          "amount": addExpenseProvider.dailyAverage.toStringAsFixed(0),
        },
        {
          "title": "Weekly Average".tr(),
          "amount": addExpenseProvider.weeklyAverage.toStringAsFixed(0),
        },
        {
          "title": "Monthly Average".tr(),
          "amount": addExpenseProvider.monthlyAverage.toStringAsFixed(0),
        },
      ],
    );
  }

  CustomCardWidget buildCustomCardWidget(AppColors? appColor, String title) {
    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle().regularText().copyWith(
                  fontWeight: FontWeight.w600,
                  color: appColor?.grey828,
                ),
          ),
          CustomNoDataWidget(),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 30.h,
      width: 1.w,
      color: ColorConstants.grey3AF,
    );
  }

  Future<Map<String, double>> getSpendingByStyle(BuildContext context) async {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
    final expenses = addExpenseProvider.expenses;
    Map<String, double> styleTotals = {
      "Essential": 0.0,
      "Luxury": 0.0,
      "None": 0.0,
    };

    for (var expense in expenses) {
      final status =
          await SubcategoryStatusHelper.getSubcategoryStatus(expense.category, expense.subcategory) ?? "None";
      styleTotals[status] = (styleTotals[status] ?? 0) + expense.amount;
    }
    return styleTotals;
  }

  List<double> getWeeklySpendingByDay(BuildContext context) {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
    final expenses = addExpenseProvider.currentMonthExpenses;
    // Sunday = 0, Monday = 1, ..., Saturday = 6
    List<double> spendingByDay = List.filled(7, 0.0);
    for (var expense in expenses) {
      int weekday = expense.date.weekday % 7;
      spendingByDay[weekday] += expense.amount;
    }
    // Normalize to percentage of max for the chart
    double max = spendingByDay.reduce((a, b) => a > b ? a : b);
    if (max > 0) {
      return spendingByDay.map((e) => (e / max) * 100).toList();
    } else {
      return spendingByDay;
    }
  }

  Future<Map<String, dynamic>> getBudgetDistribution(BuildContext context) async {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
    final expenses = addExpenseProvider.currentMonthExpenses;
    double essential = 0.0;
    double luxury = 0.0;
    double none = 0.0;
    for (var expense in expenses) {
      final status =
          await SubcategoryStatusHelper.getSubcategoryStatus(expense.category, expense.subcategory) ?? "None";
      if (status == "Essential") {
        essential += expense.amount;
      } else if (status == "Luxury") {
        luxury += expense.amount;
      } else {
        none += expense.amount;
      }
    }
    double total = essential + luxury + none;
    List<Map<String, dynamic>> summaryData = [
      {
        "color": ColorConstants.green83E,
        "label": "Essential".tr(),
        "value": essential.toStringAsFixed(0),
      },
      {
        "color": ColorConstants.red171,
        "label": "Luxury".tr(),
        "value": luxury.toStringAsFixed(0),
      },
      {
        "color": ColorConstants.blue8E0,
        "label": "None/Other".tr(),
        "value": none.toStringAsFixed(0),
      },
    ];
    List<double> percentages = [
      total > 0 ? essential / total : 0.0,
      total > 0 ? luxury / total : 0.0,
      total > 0 ? none / total : 0.0,
    ];
    List<Color> colors = [
      ColorConstants.green83E,
      ColorConstants.red171,
      ColorConstants.blue8E0,
    ];
    return {
      "percentages": percentages,
      "colors": colors,
      "summaryData": summaryData,
      "centerValue": total.toStringAsFixed(0),
    };
  }

  Map<String, dynamic> getSavingsGoals(BuildContext context) {
    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
    double deposit = 0.0;
    double withdraw = 0.0;
    for (var saving in settingUpProvider.savingsList) {
      deposit += (saving["currentAmount"] is num) ? saving["currentAmount"].toDouble() : 0.0;
      // If you track withdrawals, add logic here
      // withdraw += ...
    }
    double total = deposit + withdraw;
    List<Map<String, dynamic>> summaryData = [
      {
        "color": ColorConstants.green83E,
        "label": "Deposit".tr(),
        "value": deposit.toStringAsFixed(0),
      },
      {
        "color": ColorConstants.red171,
        "label": "Withdraw".tr(),
        "value": withdraw.toStringAsFixed(0),
      },
    ];
    List<double> percentages = [
      total > 0 ? deposit / total : 0.0,
      total > 0 ? withdraw / total : 0.0,
    ];
    List<Color> colors = [
      ColorConstants.green83E,
      ColorConstants.red171,
    ];
    return {
      "percentages": percentages,
      "colors": colors,
      "summaryData": summaryData,
      "centerValue": total.toStringAsFixed(0),
    };
  }
}
