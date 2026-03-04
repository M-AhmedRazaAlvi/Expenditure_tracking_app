import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/CommonWidget/CustomRightCircleShowDetailsCard/CustomShowDetailsCard.dart';
import '../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../Provider/SettingUpProvider/IncomeProvider/IncomeProvider.dart';
import '../../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/ColorConstants.dart';

class LastMonthAnalyticsScreen extends StatelessWidget {
  const LastMonthAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    final now = DateTime.now();
    final months = [
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month - 2),
    ];
    return SafeArea(
      child: Consumer3<AddExpenseProvider, SettingUpProvider, IncomeProvider>(
        builder: (context, addExpenseProvider, settingUpProvider, incomeProvider, _) {
          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
                  child: ListView.builder(
                    itemCount: months.length,
                    itemBuilder: (context, index) {
                      final month = months[index];
                      // Expenses
                      final expenses = addExpenseProvider.expenses
                          .where((e) => e.date.year == month.year && e.date.month == month.month)
                          .toList();
                      double totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
                      // Savings
                      double savings = settingUpProvider.getSavingsForMonth(month);
                      // Remaining
                      double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                      double remaining = (monthlyBudget - totalExpenses - savings).clamp(0, monthlyBudget);
                      // Center value: income (if available)
                      double income = 0.0; // Placeholder, update if you add per-month income logic
                      double total = totalExpenses + savings + remaining;
                      double remainingPercent = total > 0 ? (remaining / total) : 0;
                      double expensePercent = total > 0 ? (totalExpenses / total) : 0;
                      double savingsPercent = total > 0 ? (savings / total) : 0;
                      final monthName = DateFormat('MMMM yyyy').format(month);
                      return Padding(
                        padding: EdgeInsets.only(bottom: 15.h),
                        child: CustomShowDetailsCard(
                          title: monthName,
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
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
