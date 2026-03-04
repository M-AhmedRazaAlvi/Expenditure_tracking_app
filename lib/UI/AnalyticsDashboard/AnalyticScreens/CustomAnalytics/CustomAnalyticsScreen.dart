import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../../../Components/Text/TextStyle.dart';
import '../../../../../Utils/Constant/ColorConstants.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../Components/CommonWidget/CustomBarChart.dart';
import '../../../../Components/CommonWidget/CustomRightCircleShowDetailsCard/CustomShowDetailsCard.dart';
import '../../../../Components/SummaryCard/BudgetSummaryCard.dart';
import '../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../../Services/ExpenseDatabaseHelper/SubcategoryStatusHelper.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';

class CustomAnalyticsScreen extends StatefulWidget {
  @override
  State<CustomAnalyticsScreen> createState() => _CustomAnalyticsScreenState();
}

class _CustomAnalyticsScreenState extends State<CustomAnalyticsScreen> {
  DateTime? startDate;
  DateTime? endDate;
  bool isExpenseSelected = false;

  List<DateTime> _getDateRange() {
    if (startDate == null || endDate == null) return [];
    List<DateTime> days = [];
    DateTime current = startDate!;
    while (!current.isAfter(endDate!)) {
      days.add(current);
      current = current.add(Duration(days: 1));
    }
    return days;
  }

  List<T> _filterByDate<T>(List<T> items, DateTime Function(T) getDate) {
    if (startDate == null || endDate == null) return items;
    return items.where((item) {
      final date = getDate(item);
      return !date.isBefore(startDate!) && !date.isAfter(endDate!);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    final allExpenses = Provider.of<AddExpenseProvider>(context).expenses;
    final filteredExpenses = _filterByDate(allExpenses, (e) => e.date);
    final settingUpProvider = Provider.of<SettingUpProvider>(context);
    // If no date range selected, show prompt
    final noRange = startDate == null || endDate == null;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Text("Date Range".tr(), style: AppTextStyle().regularText().copyWith(color: appColor?.grey054)),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: GestureDetector(
              onTap: () => _showDateRangeBottomSheet(context, appColor),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                margin: EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: appColor?.cardColor,
                  border: Border.all(color: appColor!.grey7EB),
                  borderRadius: BorderRadius.circular(12.sp),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      startDate == null || endDate == null
                          ? "Select Date Range".tr()
                          : "${DateFormat.yMMMd().format(startDate!)} - ${DateFormat.yMMMd().format(endDate!)}",
                      style: AppTextStyle().regularText().copyWith(color: appColor.grey085),
                    ),
                    Icon(Icons.keyboard_arrow_down_sharp, color: appColor.grey2B3),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Expanded(
            child: noRange
                ? Center(child: Text("Please select a date range to view analytics.".tr()))
                : filteredExpenses.isEmpty
                    ? Center(child: Text("No data available for the selected date range.".tr()))
                    : SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 15.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Summary Overview
                              Builder(
                                builder: (context) {
                                  double total = filteredExpenses.fold(0.0, (sum, e) => sum + e.amount);
                                  double dailyAvg = 0.0;
                                  double weeklyAvg = 0.0;
                                  double monthlyAvg = 0.0;
                                  final days = _getDateRange();
                                  if (days.isNotEmpty) {
                                    dailyAvg = total / days.length;
                                    weeklyAvg = total / (days.length / 7);
                                    monthlyAvg = total / (days.length / 30);
                                  }
                                  return CustomShowDetailsCard(
                                    title: "Summary Overview".tr(),
                                    percentages: [1.0],
                                    colors: [ColorConstants.blue8E0],
                                    centerText: 'Total'.tr(),
                                    centerValue: total.toStringAsFixed(0),
                                    summaryData: [
                                      {
                                        "color": ColorConstants.blue8E0,
                                        "label": "Total Spent",
                                        "value": total.toStringAsFixed(0)
                                      },
                                      {
                                        "color": ColorConstants.green83E,
                                        "label": "Daily Avg",
                                        "value": dailyAvg.toStringAsFixed(0)
                                      },
                                      {
                                        "color": ColorConstants.red171,
                                        "label": "Weekly Avg",
                                        "value": weeklyAvg.toStringAsFixed(0)
                                      },
                                      {
                                        "color": ColorConstants.grey563,
                                        "label": "Monthly Avg",
                                        "value": monthlyAvg.toStringAsFixed(0)
                                      },
                                    ],
                                  );
                                },
                              ),
                              SizedBox(height: 15.h),
                              // Spending Breakdown
                              Builder(
                                builder: (context) {
                                  final Map<String, double> categoryTotals = {};
                                  for (var e in filteredExpenses) {
                                    categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
                                  }
                                  final sorted = categoryTotals.entries.toList()
                                    ..sort((a, b) => b.value.compareTo(a.value));
                                  final top = sorted.take(5).toList();
                                  final total = top.fold(0.0, (sum, e) => sum + e.value);
                                  final List<double> percentages =
                                      top.map((e) => total > 0 ? e.value / total : 0.0).toList();
                                  final List<Color> colors = [
                                    ColorConstants.green83E,
                                    ColorConstants.blue8E0,
                                    ColorConstants.red171,
                                    ColorConstants.grey563,
                                    ColorConstants.grey7EB
                                  ];
                                  final List<Map<String, dynamic>> summaryData = [];
                                  for (int i = 0; i < top.length; i++) {
                                    summaryData.add({
                                      "color": colors[i % colors.length],
                                      "label": top[i].key,
                                      "value": top[i].value.toStringAsFixed(0),
                                    });
                                  }
                                  return CustomShowDetailsCard(
                                    title: "Spending Breakdown".tr(),
                                    percentages: percentages,
                                    colors: colors.take(top.length).toList(),
                                    centerText: '',
                                    centerValue: total.toStringAsFixed(0),
                                    summaryData: summaryData,
                                  );
                                },
                              ),
                              SizedBox(height: 10.h),
                              // Spending Style
                              FutureBuilder<Map<String, double>>(
                                future: () async {
                                  Map<String, double> styleTotals = {"Essential": 0.0, "Luxury": 0.0, "None": 0.0};
                                  for (var expense in filteredExpenses) {
                                    final status = await SubcategoryStatusHelper.getSubcategoryStatus(
                                            expense.category, expense.subcategory) ??
                                        "None";
                                    styleTotals[status] = (styleTotals[status] ?? 0) + expense.amount;
                                  }
                                  return styleTotals;
                                }(),
                                builder: (context, snapshot) {
                                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                                  final styleTotals = snapshot.data!;
                                  final total = styleTotals.values.fold(0.0, (a, b) => a + b);
                                  final List<double> percentages = [];
                                  final List<Color> colors = [
                                    ColorConstants.green83E,
                                    ColorConstants.red171,
                                    ColorConstants.blue8E0
                                  ];
                                  final List<Map<String, dynamic>> summaryData = [];
                                  final styleOrder = ["Essential", "Luxury", "None"];
                                  for (int i = 0; i < styleOrder.length; i++) {
                                    final style = styleOrder[i];
                                    final value = styleTotals[style] ?? 0.0;
                                    if (value > 0) {
                                      percentages.add(total > 0 ? value / total : 0.0);
                                      summaryData.add({
                                        "color": colors[i % colors.length],
                                        "label": style.tr(),
                                        "value": value.toStringAsFixed(0),
                                      });
                                    }
                                  }
                                  return CustomShowDetailsCard(
                                    title: "Spending Style".tr(),
                                    percentages: percentages,
                                    colors: colors.take(summaryData.length).toList(),
                                    centerText: '',
                                    centerValue: total.toStringAsFixed(0),
                                    summaryData: summaryData,
                                  );
                                },
                              ),
                              SizedBox(height: 10.h),
                              // Spending Average
                              Builder(
                                builder: (context) {
                                  final days = _getDateRange();
                                  double total = filteredExpenses.fold(0.0, (sum, e) => sum + e.amount);
                                  double dailyAvg = 0.0;
                                  double weeklyAvg = 0.0;
                                  double monthlyAvg = 0.0;
                                  if (days.isNotEmpty) {
                                    dailyAvg = total / days.length;
                                    weeklyAvg = total / (days.length / 7);
                                    monthlyAvg = total / (days.length / 30);
                                  }
                                  return BudgetSummaryCard(
                                    title: "Spending Average".tr(),
                                    budgetData: [
                                      {"title": "Daily Average".tr(), "amount": dailyAvg.toStringAsFixed(0)},
                                      {"title": "Weekly Average".tr(), "amount": weeklyAvg.toStringAsFixed(0)},
                                      {"title": "Monthly Average".tr(), "amount": monthlyAvg.toStringAsFixed(0)},
                                    ],
                                  );
                                },
                              ),
                              SizedBox(height: 10.h),
                              // Total Budget
                              Builder(
                                builder: (context) {
                                  // For demo: use total spent as spent, and a fixed budget (or get from provider if available)
                                  double totalSpent = filteredExpenses.fold(0.0, (sum, e) => sum + e.amount);
                                  double budget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                                  double remaining = (budget - totalSpent).clamp(0, budget);
                                  double percentAllocated = budget > 0 ? (totalSpent / budget) * 100 : 0;
                                  if (budget == 0) {
                                    return CustomShowDetailsCard(
                                      title: "Total Budget".tr(),
                                      percentages: [1.0],
                                      colors: [ColorConstants.grey563],
                                      centerText: '',
                                      centerValue: '0',
                                      summaryData: [
                                        {
                                          "color": ColorConstants.grey563,
                                          "label": "No budget set for this range".tr(),
                                          "value": ''
                                        },
                                      ],
                                    );
                                  }
                                  return BudgetSummaryCard(
                                    title: "Total Budget".tr(),
                                    budgetData: [
                                      {"title": "Total Budget".tr(), "amount": budget.toStringAsFixed(0)},
                                      {"title": "Spent From Budget".tr(), "amount": totalSpent.toStringAsFixed(0)},
                                      {
                                        "title": "Allocated Budget".tr(),
                                        "amount": "${percentAllocated.toStringAsFixed(0)}%"
                                      },
                                    ],
                                  );
                                },
                              ),
                              SizedBox(height: 10.h),
                              // Savings Goals
                              Builder(
                                builder: (context) {
                                  // If you track savings by date, filter them here. For demo, use all.
                                  final savingsList = settingUpProvider.savingsList;
                                  double deposit = 0.0;
                                  double withdraw = 0.0;
                                  for (var saving in savingsList) {
                                    // If savings have a date, filter by date range
                                    // For now, just sum all
                                    deposit +=
                                        (saving["currentAmount"] is num) ? saving["currentAmount"].toDouble() : 0.0;
                                    // If you track withdrawals, add logic here
                                  }
                                  double total = deposit + withdraw;
                                  if (total == 0) {
                                    return CustomShowDetailsCard(
                                      title: "Savings Goals".tr(),
                                      percentages: [1.0],
                                      colors: [ColorConstants.grey563],
                                      centerText: '',
                                      centerValue: '0',
                                      summaryData: [
                                        {
                                          "color": ColorConstants.grey563,
                                          "label": "No savings data for this range".tr(),
                                          "value": ''
                                        },
                                      ],
                                    );
                                  }
                                  List<double> percentages = [
                                    total > 0 ? deposit / total : 0.0,
                                    total > 0 ? withdraw / total : 0.0,
                                  ];
                                  List<Color> colors = [ColorConstants.green83E, ColorConstants.red171];
                                  List<Map<String, dynamic>> summaryData = [
                                    {
                                      "color": ColorConstants.green83E,
                                      "label": "Deposit".tr(),
                                      "value": deposit.toStringAsFixed(0)
                                    },
                                    {
                                      "color": ColorConstants.red171,
                                      "label": "Withdraw".tr(),
                                      "value": withdraw.toStringAsFixed(0)
                                    },
                                  ];
                                  return CustomShowDetailsCard(
                                    title: "Savings Goals".tr(),
                                    percentages: percentages,
                                    colors: colors,
                                    centerText: '',
                                    centerValue: total.toStringAsFixed(0),
                                    summaryData: summaryData,
                                  );
                                },
                              ),
                              SizedBox(height: 10.h),
                              // Avg Week Days
                              Builder(
                                builder: (context) {
                                  List<double> spendingByDay = List.filled(7, 0.0);
                                  for (var expense in filteredExpenses) {
                                    int weekday = expense.date.weekday % 7; // Sunday=0, Monday=1, ..., Saturday=6
                                    spendingByDay[weekday] += expense.amount;
                                  }
                                  double max = spendingByDay.reduce((a, b) => a > b ? a : b);
                                  List<double> spendingPercentages =
                                      max > 0 ? spendingByDay.map((e) => (e / max) * 100).toList() : spendingByDay;
                                  final weekDays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
                                  if (max == 0) {
                                    return CustomShowDetailsCard(
                                      title: "Avg Week -> Days".tr(),
                                      percentages: [1.0],
                                      colors: [ColorConstants.grey563],
                                      centerText: '',
                                      centerValue: '0',
                                      summaryData: [
                                        {
                                          "color": ColorConstants.grey563,
                                          "label": "No daily spending data available for this range.".tr(),
                                          "value": ''
                                        },
                                      ],
                                    );
                                  }
                                  return CustomBarChart(
                                    isSubTitle: true,
                                    title: "Avg Week -> Days".tr(),
                                    subTitle:
                                        "This chart shows your daily spending pattern for the selected range.".tr(),
                                    monthDayList: weekDays,
                                    spendingPercentages: spendingPercentages,
                                    maxY: 100,
                                    tooltipColor: ColorConstants.whiteColor,
                                    textColor: appColor!.blackColor,
                                  );
                                },
                              ),
                              SizedBox(
                                height: 20.h,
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

  void _showDateRangeBottomSheet(BuildContext context, AppColors appColor) {
    DateTime tempStart = startDate ?? DateTime.now();
    DateTime tempEnd = endDate ?? DateTime.now().add(Duration(days: 7));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              child: Container(
                height: MediaQuery.of(context).size.height * 0.9,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  color: ColorConstants.whiteColor,
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: CloseBottomSheetWidget(title: "Select Date Range".tr()),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Choose Report".tr(),
                                      style: AppTextStyle()
                                          .mediumText()
                                          .copyWith(color: appColor.color91A, fontSize: 14.sp),
                                    ),
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Text(
                                              "General Summary".tr(),
                                              style: AppTextStyle()
                                                  .lightText()
                                                  .copyWith(fontSize: 12.sp, color: appColor.grey054),
                                            )),
                                            Radio<bool>(
                                              value: false,
                                              groupValue: isExpenseSelected,
                                              onChanged: (value) {
                                                setModalState(() => isExpenseSelected = value!);
                                              },
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Text(
                                              "Expense".tr(),
                                              style: AppTextStyle()
                                                  .lightText()
                                                  .copyWith(fontSize: 12.sp, color: appColor.grey054),
                                            )),
                                            Radio<bool>(
                                              value: true,
                                              groupValue: isExpenseSelected,
                                              onChanged: (value) {
                                                setModalState(() => isExpenseSelected = value!);
                                              },
                                            ),
                                          ],
                                        ),
                                        Visibility(
                                            visible: isExpenseSelected,
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Choose Expense".tr(),
                                                  style: AppTextStyle().regularText().copyWith(color: appColor.grey054),
                                                ),
                                                SizedBox(height: 6.h),
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.pop(context);
                                                    // Future.delayed(Duration.zero, () {
                                                    //   SelectCategoryBottomSheet()
                                                    //       .showSelectCategoryBottomSheet(context, "Select Category");
                                                    // });
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                        borderRadius: BorderRadius.circular(12.sp),
                                                        color: appColor.cardColor,
                                                        border: Border.all(
                                                          color: ColorConstants.grey5DD,
                                                        )),
                                                    child: InputDecorator(
                                                      decoration: InputDecoration(
                                                        border: InputBorder.none,
                                                        suffixIcon: Icon(Icons.keyboard_arrow_down_sharp,
                                                            color: appColor.blackColor),
                                                      ),
                                                      child: Padding(
                                                        padding: EdgeInsetsDirectional.only(start: 12.sp, top: 4.sp),
                                                        child: Text(
                                                          "Travel / Tickets",
                                                          style: AppTextStyle()
                                                              .regularText()
                                                              .copyWith(color: appColor.grey054),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ))
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                margin: EdgeInsets.all(12.sp),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.all(Radius.circular(12.r)),
                                    border: Border.all(color: ColorConstants.color5DD)),
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(8.r),
                                                border: Border.all(color: ColorConstants.color5DD)),
                                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                            child: Text(
                                              "${DateFormat.yMMMd().format(tempStart)}",
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 5.sp),
                                            child: Text(
                                              "--",
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(8.r),
                                                border: Border.all(color: ColorConstants.color5DD)),
                                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                            child: Text(
                                              "${DateFormat.yMMMd().format(tempEnd)}",
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    TableCalendar(
                                      focusedDay: tempStart,
                                      firstDay: DateTime(2020),
                                      lastDay: DateTime(2030),
                                      weekNumbersVisible: false,
                                      rangeStartDay: tempStart,
                                      rangeEndDay: tempEnd,
                                      calendarFormat: CalendarFormat.month,
                                      rangeSelectionMode: RangeSelectionMode.toggledOn,
                                      onRangeSelected: (start, end, focusedDay) {
                                        setModalState(() {
                                          tempStart = start ?? tempStart;
                                          tempEnd = end ?? tempEnd;
                                        });
                                      },
                                      calendarStyle: CalendarStyle(
                                        rangeHighlightColor: Colors.blue.withOpacity(0.3),
                                        todayDecoration: BoxDecoration(
                                          color: Colors.blue,
                                          shape: BoxShape.circle,
                                        ),
                                        selectedDecoration: BoxDecoration(
                                          color: Colors.blueAccent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      headerStyle: HeaderStyle(
                                        formatButtonVisible: false,
                                        titleCentered: true,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(vertical: 12.h),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: CustomTextButtonWidget(
                                              text: "Cancel".tr(),
                                              borderColor: ColorConstants.color5DD,
                                              bgColor: ColorConstants.whiteColor,
                                              textColor: ColorConstants.blackColor,
                                              onPressed: () => Navigator.pop(context),
                                            ),
                                          ),
                                          SizedBox(width: 10.w),
                                          Expanded(
                                            child: CustomTextButtonWidget(
                                              text: "Apply".tr(),
                                              bgColor: ColorConstants.blue8E0,
                                              onPressed: () {
                                                setState(() {
                                                  startDate = tempStart;
                                                  endDate = tempEnd;
                                                });
                                                Navigator.pop(context);
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
