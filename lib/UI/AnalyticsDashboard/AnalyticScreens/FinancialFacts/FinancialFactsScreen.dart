import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../Components/Text/TextStyle.dart';
import '../../../../../Utils/Constant/ColorConstants.dart';
import '../../../../Components/CommonWidget/CustomBarChart.dart';
import '../../../../Components/CommonWidget/CustomNoDataWidget.dart';
import '../../../../Components/CommonWidget/CustomRightCircleShowDetailsCard/CustomShowDetailsCard.dart';
import '../../../../Model/ExpenseModel/AddExpenseModel.dart';
import '../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../../../Services/ExpenseDatabaseHelper/SubcategoryStatusHelper.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/AssetImages.dart';
import 'LifeStyleWidget.dart';

class FinancialFactsScreen extends StatefulWidget {
  @override
  State<FinancialFactsScreen> createState() => _FinancialFactsScreenState();
}

class _FinancialFactsScreenState extends State<FinancialFactsScreen> {
  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    final expenses = Provider.of<AddExpenseProvider>(context).currentMonthExpenses;
    // Calculate total lifestyle spending (sum of all categories with spending this month)
    final Map<String, double> categoryTotals = {};
    for (var e in expenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }
    final totalLifestyleSpending = categoryTotals.values.fold(0.0, (sum, value) => sum + value);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lifestyle Spending Card
          Container(
            margin: EdgeInsets.only(top: 10.h),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: appColor?.whiteColor,
              image: DecorationImage(
                image: AssetImage(AssetsImages.image1),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                    context.watch<ThemeProvider>().isDarkMode ? appColor!.green6FF : Colors.transparent,
                    BlendMode.srcOver),
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              children: [
                Center(
                  child: Text(
                    "The income suitable for your lifestyle".tr(),
                    style: AppTextStyle().mediumText().copyWith(color: appColor?.grey828, fontSize: 14.sp),
                  ),
                ),
                Center(
                  child: Text(
                    totalLifestyleSpending.toStringAsFixed(0),
                    style: AppTextStyle().regularText().copyWith(color: appColor?.grey828, fontSize: 36.sp),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 15.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LifeStyleWidget(),
                    SizedBox(height: 10),
                    Builder(
                      builder: (context) {
                        final addExpenseProvider = Provider.of<AddExpenseProvider>(context);
                        final settingUpProvider = Provider.of<SettingUpProvider>(context);

                        double totalMonthlyExpense = addExpenseProvider.totalMonthlyExpense;
                        double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                        double savings = settingUpProvider.totalSavings;
                        double remaining = (monthlyBudget - totalMonthlyExpense - savings).clamp(0, monthlyBudget);
                        double total = remaining + totalMonthlyExpense + savings;

                        if (total == 0) {
                          return buildCustomCardWidget(appColor, "Summary Overview".tr());
                        }

                        double remainingPercentage = total > 0 ? (remaining / total) : 0;
                        double expensePercentage = total > 0 ? (totalMonthlyExpense / total) : 0;
                        double savingsPercentage = total > 0 ? (savings / total) : 0;

                        return CustomShowDetailsCard(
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
                          centerText: 'Total'.tr(),
                          centerValue: total.toStringAsFixed(0),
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
                        );
                      },
                    ),

                    // Least used expense items (dynamic)
                    Builder(
                      builder: (context) {
                        final expenses = Provider.of<AddExpenseProvider>(context).currentMonthExpenses;
                        final Map<String, double> categoryTotals = {};
                        for (var e in expenses) {
                          categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
                        }
                        // Get categories with > 0 spending, sorted ascending (least used first)
                        final leastUsed = categoryTotals.entries.where((e) => e.value > 0).toList()
                          ..sort((a, b) => a.value.compareTo(b.value));
                        final showItems = leastUsed.take(3).toList();
                        if (showItems.isEmpty) {
                          return buildCustomCardWidget(appColor, "Least used expense items".tr());
                        }
                        final total = showItems.fold(0.0, (sum, e) => sum + e.value);
                        final List<double> percentages =
                            showItems.map((e) => total > 0 ? e.value / total : 0.0).toList();
                        final List<Color> colors = [
                          ColorConstants.green83E,
                          ColorConstants.red171,
                          ColorConstants.blue8E0
                        ];
                        final List<Map<String, dynamic>> summaryData = [];
                        for (int i = 0; i < showItems.length; i++) {
                          final entry = showItems[i];
                          // Find the first expense in this category to get its iconPath
                          final expenseForCategory = expenses.firstWhere(
                            (e) => e.category == entry.key,
                            orElse: () => AddExpenseModel(
                              category: entry.key,
                              subcategory: '',
                              iconPath: AssetsImages.dollarIcon,
                              amount: 0.0,
                              date: DateTime.now(),
                            ),
                          );
                          summaryData.add({
                            "color": colors[i % colors.length],
                            "label": entry.key,
                            "value": entry.value.toStringAsFixed(0),
                            "iconPath": expenseForCategory.iconPath,
                          });
                        }
                        return CustomShowDetailsCard(
                          title: "Least used expense items".tr(),
                          percentages: percentages,
                          colors: colors.take(showItems.length).toList(),
                          centerText: '',
                          centerValue: total.toStringAsFixed(0),
                          summaryData: summaryData,
                        );
                      },
                    ),
                    // Spending Style (dynamic, like AnalyticsSummaryTab)
                    FutureBuilder<Map<String, double>>(
                      future: () async {
                        final expenses = Provider.of<AddExpenseProvider>(context, listen: false).currentMonthExpenses;
                        Map<String, double> styleTotals = {
                          "Essential": 0.0,
                          "Luxury": 0.0,
                          "None": 0.0,
                        };
                        for (var expense in expenses) {
                          final status = await SubcategoryStatusHelper.getSubcategoryStatus(
                                expense.category,
                                expense.subcategory,
                              ) ??
                              "None";
                          styleTotals[status] = (styleTotals[status] ?? 0) + expense.amount;
                        }
                        return styleTotals;
                      }(),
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
                        final styleColorMap = {
                          "Essential": ColorConstants.green83E,
                          "Luxury": ColorConstants.red171,
                          "None": ColorConstants.blue8E0,
                        };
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
                    SizedBox(
                      height: 10.h,
                    ),
                    // Most Spent Months (dynamic)
                    Builder(
                      builder: (context) {
                        final expenses = Provider.of<AddExpenseProvider>(context).expenses;
                        // Group expenses by month-year
                        final Map<String, double> monthTotals = {};
                        for (var e in expenses) {
                          final key = "${e.date.year}-${e.date.month.toString().padLeft(2, '0')}";
                          monthTotals[key] = (monthTotals[key] ?? 0) + e.amount;
                        }
                        // Sort months by total spent, descending
                        final sortedMonths = monthTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                        final showMonths = sortedMonths.take(3).toList();
                        if (showMonths.isEmpty) {
                          return buildCustomCardWidget(appColor, "Most Spent Months".tr());
                        }
                        return CustomCardWidget(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Most Spent Months".tr(),
                                style: AppTextStyle().regularText().copyWith(
                                    color: Theme.of(context).extension<AppColors>()?.grey828, fontSize: 12.sp),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: showMonths.map((entry) {
                                  final parts = entry.key.split('-');
                                  final year = parts[0];
                                  final month = int.parse(parts[1]);
                                  final monthName = [
                                    '',
                                    'January',
                                    'February',
                                    'March',
                                    'April',
                                    'May',
                                    'June',
                                    'July',
                                    'August',
                                    'September',
                                    'October',
                                    'November',
                                    'December'
                                  ][month];
                                  return _buildStatCard("$monthName $year", entry.value.toStringAsFixed(0),
                                      Theme.of(context).extension<AppColors>()!);
                                }).toList(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    SizedBox(
                      height: 30.h,
                    ),
                    // Average Spending On Daily Basis (dynamic)
                    Builder(
                      builder: (context) {
                        final expenses = Provider.of<AddExpenseProvider>(context).currentMonthExpenses;
                        // Sunday = 0, Monday = 1, ..., Saturday = 6
                        List<double> spendingByDay = List.filled(7, 0.0);
                        for (var expense in expenses) {
                          int weekday = expense.date.weekday % 7; // Sunday=0, Monday=1, ..., Saturday=6
                          spendingByDay[weekday] += expense.amount;
                        }
                        // Normalize to percentage of max for the chart
                        double max = spendingByDay.reduce((a, b) => a > b ? a : b);
                        List<double> spendingPercentages =
                            max > 0 ? spendingByDay.map((e) => (e / max) * 100).toList() : spendingByDay;
                        final weekDays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
                        if (max == 0) {
                          return buildCustomCardWidget(appColor, "Average Spending On Daily Basis".tr());
                        }
                        return CustomBarChart(
                          title: "Average Spending On Daily Basis".tr(),
                          subTitle: "This chart shows your daily spending pattern for the current month.".tr(),
                          monthDayList: weekDays,
                          spendingPercentages: spendingPercentages,
                          maxY: 100,
                          tooltipColor: ColorConstants.whiteColor,
                          textColor: ColorConstants.blackColor,
                        );
                      },
                    ),
                    SizedBox(
                      height: 30.h,
                    ),
                    // Average Spending On Monthly Basis (dynamic)
                    Builder(
                      builder: (context) {
                        final expenses = Provider.of<AddExpenseProvider>(context).expenses;
                        final now = DateTime.now();
                        // Only consider expenses from the current year
                        final yearExpenses = expenses.where((e) => e.date.year == now.year).toList();
                        List<double> spendingByMonth = List.filled(12, 0.0);
                        for (var expense in yearExpenses) {
                          int month = expense.date.month; // 1-12
                          spendingByMonth[month - 1] += expense.amount;
                        }
                        // Normalize to percentage of max for the chart
                        double max = spendingByMonth.reduce((a, b) => a > b ? a : b);
                        List<double> spendingPercentages =
                            max > 0 ? spendingByMonth.map((e) => (e / max) * 100).toList() : spendingByMonth;
                        final monthNames = [
                          "Jan",
                          "Feb",
                          "Mar",
                          "Apr",
                          "May",
                          "Jun",
                          "Jul",
                          "Aug",
                          "Sep",
                          "Oct",
                          "Nov",
                          "Dec"
                        ];
                        if (max == 0) {
                          return buildCustomCardWidget(appColor, "Average Spending On Monthly Basis".tr());
                        }
                        return CustomBarChart(
                          title: "Average Spending On Monthly Basis".tr(),
                          subTitle: "This chart shows your monthly spending pattern for the current year.".tr(),
                          monthDayList: monthNames,
                          spendingPercentages: spendingPercentages,
                          maxY: 110,
                          barWidth: 8,
                          tooltipColor: ColorConstants.whiteColor,
                          textColor: ColorConstants.blackColor,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String amount, AppColors appColor) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 10.w),
      decoration: BoxDecoration(
        color: appColor.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: appColor.grey7EB),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: ColorConstants.blue8E0),
          ),
          Text(amount,
              style: AppTextStyle()
                  .regularText()
                  .copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700, color: appColor.grey937)),
        ],
      ),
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
}
