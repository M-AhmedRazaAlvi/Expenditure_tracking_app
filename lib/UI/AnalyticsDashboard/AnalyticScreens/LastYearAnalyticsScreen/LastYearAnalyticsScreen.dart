import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/CommonWidget/CustomCardWidget.dart';
import '../../../../Components/CommonWidget/CustomNoDataWidget.dart';
import '../../../../Components/CommonWidget/CustomRightCircleShowDetailsCard/CustomShowDetailsCard.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../Provider/SettingUpProvider/IncomeProvider/IncomeProvider.dart';
import '../../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/ColorConstants.dart';

class LastYearAnalyticsScreen extends StatelessWidget {
  const LastYearAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    final now = DateTime.now();
    final years = List.generate(5, (i) => DateTime(now.year - 1 - i));
    return SafeArea(
      child: Consumer3<AddExpenseProvider, SettingUpProvider, IncomeProvider>(
        builder: (context, addExpenseProvider, settingUpProvider, incomeProvider, _) {
          return FutureBuilder<List<double>>(
            future: Future.wait(years.map((y) => incomeProvider.getIncomeForYear(y.year))),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(child: Center(child: CircularProgressIndicator())),
                  ],
                );
              }
              final incomes = snapshot.data!;
              // Check if all incomes are zero
              final allZero = incomes.every((income) => income == 0.0);
              if (allZero) {
                return Center(child: buildCustomCardWidget(appColor, "Last Year Analytics".tr()));
              }
              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
                      child: Column(
                        children: List.generate(years.length, (index) {
                          final yearDate = years[index];
                          final income = incomes[index];
                          // Expenses
                          final expenses =
                              addExpenseProvider.expenses.where((e) => e.date.year == yearDate.year).toList();
                          double totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
                          // Savings
                          double savings = 0.0;
                          for (int m = 1; m <= 12; m++) {
                            savings += settingUpProvider.getSavingsForMonth(DateTime(yearDate.year, m));
                          }
                          // Remaining
                          double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                          double remaining =
                              (monthlyBudget * 12 - totalExpenses - savings).clamp(0, monthlyBudget * 12);
                          double total = totalExpenses + savings + remaining;
                          double remainingPercent = total > 0 ? (remaining / total) : 0;
                          double expensePercent = total > 0 ? (totalExpenses / total) : 0;
                          double savingsPercent = total > 0 ? (savings / total) : 0;
                          final yearName = 'Year ${yearDate.year}';
                          // Only show if any value is non-zero
                          if (income == 0.0 && totalExpenses == 0.0 && savings == 0.0 && remaining == 0.0) {
                            return SizedBox.shrink();
                          }
                          return Padding(
                            padding: EdgeInsets.only(bottom: 15.h),
                            child: CustomShowDetailsCard(
                              title: yearName,
                              percentages: [remainingPercent, expensePercent, savingsPercent],
                              colors: [
                                ColorConstants.green83E,
                                ColorConstants.red171,
                                ColorConstants.blue8E0,
                              ],
                              centerText: 'Income'.tr(),
                              centerValue: income.toStringAsFixed(0),
                              summaryData: [
                                {
                                  "color": ColorConstants.green83E,
                                  "label": "Remaining".tr(),
                                  "value": remaining.toStringAsFixed(0)
                                },
                                {
                                  "color": ColorConstants.red171,
                                  "label": "Expenses".tr(),
                                  "value": totalExpenses.toStringAsFixed(0)
                                },
                                {
                                  "color": ColorConstants.blue8E0,
                                  "label": "Savings".tr(),
                                  "value": savings.toStringAsFixed(0)
                                },
                              ],
                              dateWidget: Align(
                                  alignment: Alignment.centerRight,
                                  child: Icon(Icons.arrow_forward_ios, size: 14.sp, color: appColor?.grey280)),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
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
