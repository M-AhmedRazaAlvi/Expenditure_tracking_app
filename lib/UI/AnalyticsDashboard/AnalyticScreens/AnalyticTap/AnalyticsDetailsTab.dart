import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:expenditure_tracking_app/Services/ExpenseDatabaseHelper/SubcategoryStatusHelper.dart';
import 'package:expenditure_tracking_app/Services/SetupDatabaseHelper/IncomeDatabaseHelper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../../Components/Text/TextStyle.dart';
import '../../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../../Utils/Constant/AssetImages.dart';
import '../../../../../Utils/Constant/ColorConstants.dart';
import '../../../../Components/FixedAdditionalCard/FixedAdditionalCard.dart';
import 'Widget/EditTotalExpenseBottomSheet.dart';
import 'Widget/TotalExpensesBottomSheet.dart';

class AnalyticsDetailsTab extends StatefulWidget {
  @override
  _AnalyticsDetailsTabState createState() => _AnalyticsDetailsTabState();
}

class _AnalyticsDetailsTabState extends State<AnalyticsDetailsTab> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.sp),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 5.h),
            margin: EdgeInsets.symmetric(horizontal: 15.w),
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
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Remaining".tr(),
                      style: AppTextStyle().regularText().copyWith(color: appColor?.grey563, fontSize: 12.sp),
                    ),
                    SizedBox(height: 5.h),
                    Builder(
                      builder: (context) {
                        final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
                        final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
                        double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
                        double totalMonthlyExpense = addExpenseProvider.totalMonthlyExpense;
                        double savings = settingUpProvider.totalSavings;
                        double remaining = (monthlyBudget - totalMonthlyExpense - savings).clamp(0, monthlyBudget);
                        return Text(
                          remaining.toStringAsFixed(0),
                          style: AppTextStyle()
                              .regularText()
                              .copyWith(color: appColor?.grey937, fontSize: 24.sp, fontWeight: FontWeight.w700),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 15.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // INCOME BUTTON
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: IncomeDatabaseHelper().getIncomeSources(),
                  builder: (context, snapshot) {
                    double totalIncome = 0.0;
                    if (snapshot.hasData) {
                      totalIncome = snapshot.data!.fold(0.0, (sum, e) => sum + (e['amount'] ?? 0));
                    }
                    return _tabButton(0, "Income".tr(), totalIncome.toStringAsFixed(0), appColor!);
                  },
                ),
                SizedBox(width: 10.w),
                // EXPENSES BUTTON
                Consumer<AddExpenseProvider>(
                  builder: (context, provider, child) {
                    return FutureBuilder<List<Map<String, dynamic>>>(
                      future: _getExpensesWithStatus(provider),
                      builder: (context, snapshot) {
                        double totalExpenses = 0.0;
                        if (snapshot.hasData) {
                          totalExpenses = snapshot.data!.fold(0.0, (sum, e) => sum + (e['amount'] ?? 0));
                        }
                        return _tabButton(1, "Expenses".tr(), totalExpenses.toStringAsFixed(0), appColor!);
                      },
                    );
                  },
                ),
                SizedBox(width: 10.w),
                // SAVINGS BUTTON
                Builder(
                  builder: (context) {
                    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
                    double totalSavings =
                        settingUpProvider.savingsList.fold(0.0, (sum, e) => sum + (e['currentAmount'] ?? 0.0));
                    return _tabButton(2, "Savings".tr(), totalSavings.toStringAsFixed(0), appColor!);
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
          IndexedStack(
            index: _selectedTab,
            children: [
              _buildIncomeTab(appColor!),
              _buildExpensesTab(appColor),
              _buildSavingsTab(appColor),
            ],
          )
        ],
      ),
    );
  }

  Widget _tabButton(int index, String label, String value, AppColors appColor) {
    bool isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
          decoration: BoxDecoration(
            color: isSelected ? ColorConstants.blue8E0 : appColor.cardColor,
            image: isSelected
                ? DecorationImage(
                    image: AssetImage(AssetsImages.image5),
                    fit: BoxFit.cover,
                  )
                : null,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isSelected ? ColorConstants.transparent : appColor.grey7EB,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyle().regularText().copyWith(
                      color: isSelected ? ColorConstants.whiteColor : appColor.blackColor,
                      fontSize: 12.sp,
                    ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: AppTextStyle().lightText().copyWith(
                    color: isSelected ? ColorConstants.whiteColor : appColor.blackColor,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomeTab(AppColors appColor) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: IncomeDatabaseHelper().getIncomeSources(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator());
        }
        final incomes = snapshot.data!;
        // If you want to split by type, add a 'type' field to your income table. For now, treat all as 'Fixed'.
        double fixedTotal = incomes.fold(0.0, (sum, e) => sum + (e['amount'] ?? 0));
        double additionalTotal = 0.0; // No data for 'additional' in schema
        double total = fixedTotal + additionalTotal;
        double fixedPercent = total == 0 ? 0 : (fixedTotal / total);
        double additionalPercent = total == 0 ? 0 : (additionalTotal / total);

        // Group by date
        Map<String, List<Map<String, dynamic>>> grouped = {};
        for (var income in incomes) {
          String date = income['date'] ?? '';
          grouped.putIfAbsent(date, () => []).add(income);
        }
        return Column(
          children: [
            FixedAdditionalCard(
              liftText: "Fixed".tr(),
              rightText: "Additional".tr(),
              fixedAmount: fixedTotal,
              additionalAmount: additionalTotal,
              progressValue: fixedPercent,
              leftPercentageLabel: "${(fixedPercent * 100).toStringAsFixed(0)}%",
              rightPercentageLabel: "${(additionalPercent * 100).toStringAsFixed(0)}%",
            ),
            SizedBox(height: 10.h),
            CustomCardWidget(
              margin: EdgeInsets.symmetric(horizontal: 15.w),
              child: Column(
                children: grouped.entries.toList().asMap().entries.map((entry) {
                  final int index = entry.key;
                  final date = entry.value.key;
                  final transactions = entry.value.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 8.h, bottom: 6.h),
                        child: Text(
                          date,
                          style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor.grey937),
                        ),
                      ),
                      ...transactions.map((income) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 6.h),
                          child: Row(
                            children: [
                              Container(
                                margin: EdgeInsetsDirectional.only(end: 10.w),
                                padding: EdgeInsets.all(12.sp),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: appColor.colorAFB,
                                ),
                                child: SizedBox(
                                  height: 20.h,
                                  width: 20.w,
                                  child: appAssetImage(
                                    AssetsImages.dollarIcon,
                                    double.infinity,
                                    double.infinity,
                                    svgColor: appColor.grey563,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  income['title'] ?? '',
                                  style:
                                      AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: appColor.grey937),
                                ),
                              ),
                              Text(
                                (income['amount'] ?? 0).toStringAsFixed(0),
                                style: AppTextStyle()
                                    .lightText()
                                    .copyWith(fontWeight: FontWeight.w600, color: appColor.grey937),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      if (index != grouped.length - 1) Divider(color: ColorConstants.grey7EB, thickness: 0.8),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildExpensesTab(AppColors appColor) {
    return Consumer<AddExpenseProvider>(
      builder: (context, provider, child) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: _getExpensesWithStatus(provider),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }
            final expensesWithStatus = snapshot.data!;
            double essentialsTotal = 0.0;
            double luxuryTotal = 0.0;
            double noneTotal = 0.0;
            for (var e in expensesWithStatus) {
              final status = e['status'] ?? 'None';
              final amount = e['amount'] ?? 0.0;
              if (status == 'Essential') {
                essentialsTotal += amount;
              } else if (status == 'Luxury') {
                luxuryTotal += amount;
              } else {
                noneTotal += amount;
              }
            }
            double total = essentialsTotal + luxuryTotal + noneTotal;
            double essentialsPercent = total == 0 ? 0 : (essentialsTotal / total);
            double luxuryPercent = total == 0 ? 0 : (luxuryTotal / total);
            double nonePercent = total == 0 ? 0 : (noneTotal / total);
            final Map<String, List<Map<String, dynamic>>> categoryGroups = {};
            for (var e in expensesWithStatus) {
              categoryGroups.putIfAbsent(e['category'], () => []).add(e);
            }
            final categoryEntries = categoryGroups.entries.toList();
            return Column(
              children: [
                FixedAdditionalCard(
                  liftText: "Essentials".tr(),
                  rightText: "Wants".tr(),
                  fixedAmount: essentialsTotal,
                  additionalAmount: luxuryTotal + noneTotal,
                  progressValue: essentialsPercent,
                  valueProgressColor: ColorConstants.blue8E0,
                  valueProgressBgColor: ColorConstants.red444,
                  leftPercentageLabel: "${(essentialsPercent * 100).toStringAsFixed(0)}%",
                  rightPercentageLabel: "${((luxuryPercent + nonePercent) * 100).toStringAsFixed(0)}%",
                ),
                categoryEntries.isEmpty
                    ? SizedBox()
                    : CustomCardWidget(
                        margin: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: categoryEntries.length,
                          itemBuilder: (context, index) {
                            final entry = categoryEntries[index];
                            final category = entry.key;
                            final catExpenses = entry.value;
                            final categoryTotal = catExpenses.fold(0.0, (sum, e) => sum + (e['amount'] ?? 0.0));
                            final categoryPercent = total > 0 ? (categoryTotal / total * 100).round() : 0;
                            final Map<String, double> subTotals = {};
                            for (var e in catExpenses) {
                              subTotals[e['subcategory']] = (subTotals[e['subcategory']] ?? 0) + (e['amount'] ?? 0.0);
                            }
                            final iconPath = _getCategoryIcon(category);
                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      TotalExpensesBottomSheet().showTotalExpensesBottomSheet(
                                        context,
                                        category,
                                        catExpenses,
                                      );
                                    },
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 40.w,
                                          child: Text(
                                            "$categoryPercent%",
                                            style: AppTextStyle()
                                                .mediumText()
                                                .copyWith(fontSize: 14.sp, color: appColor.grey937),
                                          ),
                                          //color: Colors.grey,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: appColor.colorAFB,
                                          ),
                                          padding: EdgeInsets.all(10.sp),
                                          child: SizedBox(
                                            height: 20.h,
                                            width: 20.w,
                                            child: appAssetImage(
                                              // iconPath,
                                              AssetsImages.dollarIcon,
                                              double.infinity,
                                              double.infinity,
                                              svgColor: appColor.grey563,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            category,
                                            style: AppTextStyle()
                                                .mediumText()
                                                .copyWith(fontSize: 14.sp, color: appColor.grey937),
                                          ),
                                        ),
                                        Text(
                                          categoryTotal.toStringAsFixed(0),
                                          style: AppTextStyle()
                                              .mediumText()
                                              .copyWith(fontSize: 14.sp, color: appColor.grey937),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Subcategories
                                  ...subTotals.entries
                                      .where((sub) => catExpenses.any((e) => e['subcategory'] == sub.key))
                                      .map((sub) {
                                    final expenseItem = catExpenses.firstWhere((e) => e['subcategory'] == sub.key);
                                    final subPercent = total > 0 ? (sub.value / total * 100).round() : 0;
                                    return GestureDetector(
                                      onTap: () {
                                        print("jbcjbcj----------------------");

                                        EditTotalExpenseBottomSheet().showEditTotalExpenseBottomSheet(
                                          context,
                                          expenseItem,
                                        );
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.only(top: 10, bottom: 2),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 40.w,
                                              child: Text(
                                                "$subPercent%",
                                                style: AppTextStyle().mediumText().copyWith(
                                                    fontSize: 12.sp,
                                                    color: subPercent <= 10 ? appColor.red444 : appColor.blue8E0),
                                              ),
                                              //color: Colors.grey,
                                            ),
                                            Expanded(
                                              child: Text(
                                                sub.key,
                                                style: AppTextStyle()
                                                    .regularText()
                                                    .copyWith(fontSize: 12.sp, color: appColor.grey937),
                                              ),
                                            ),
                                            Text(
                                              sub.value.toStringAsFixed(0),
                                              style: AppTextStyle()
                                                  .regularText()
                                                  .copyWith(fontSize: 12.sp, color: appColor.grey937),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),

                                  if (index != categoryEntries.length - 1)
                                    Divider(color: ColorConstants.grey7EB, thickness: 0.8),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ],
            );
          },
        );
      },
    );
  }

  String? _getCategoryIcon(String category) {
    const iconMap = {
      'Travel': 'assets/icons/tickets.svg',
      'Children': 'assets/icons/familyIcon.svg',
      'Charity': 'assets/icons/starMoon.svg',
    };
    return iconMap[category] ?? 'assets/icons/no_image.png';
  }

  Future<List<Map<String, dynamic>>> _getExpensesWithStatus(AddExpenseProvider provider) async {
    final expenses = provider.currentMonthExpenses; // direct provider se le lo
    List<Map<String, dynamic>> result = [];

    for (var e in expenses) {
      String? status = await SubcategoryStatusHelper.getSubcategoryStatus(e.category, e.subcategory);
      result.add({
        'id': e.id,
        'category': e.category,
        'subcategory': e.subcategory,
        'amount': e.amount,
        'status': status ?? 'None',
        'date': e.date != null ? DateFormat('d/M/yyyy').format(e.date) : '',
      });
    }
    return result;
  }

  Widget _buildSavingsTab(AppColors appColor) {
    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
    final savingsGoals = settingUpProvider.savingsList;
    double deposit = 0.0;
    double withdraw = 0.0; // No explicit withdraw logic given, left at 0
    for (var saving in savingsGoals) {
      deposit += (saving["currentAmount"] is num) ? saving["currentAmount"].toDouble() : 0.0;
    }
    double total = deposit + withdraw;
    double depositPercent = total > 0 ? deposit / total : 1.0;
    double withdrawPercent = total > 0 ? withdraw / total : 0.0;

    return Column(
      children: [
        FixedAdditionalCard(
          liftText: "Deposit".tr(),
          rightText: "Withdraw".tr(),
          fixedAmount: deposit,
          additionalAmount: withdraw,
          progressValue: depositPercent,
          valueProgressColor: ColorConstants.green83E,
          valueProgressBgColor: ColorConstants.red444,
          leftPercentageLabel: "${(depositPercent * 100).toStringAsFixed(0)}%",
          rightPercentageLabel: "${(withdrawPercent * 100).toStringAsFixed(0)}%",
        ),
        SizedBox(
          height: 12.w,
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: savingsGoals.length,
          separatorBuilder: (context, index) => SizedBox(),
          itemBuilder: (context, index) {
            final item = savingsGoals[index];
            final String title = item["title"] ?? "";
            final double currentAmount = (item["currentAmount"] is num) ? item["currentAmount"].toDouble() : 0.0;
            final double goalAmount = (item["goalAmount"] is num) ? item["goalAmount"].toDouble() : 0.0;
            String startDateStr = "";
            String endDateStr = "";
            try {
              if (item["startDate"] != null) {
                final DateTime start = DateTime.parse(item["startDate"]);
                startDateStr = DateFormat('MMM yy').format(start);
              }
              if (item["endDate"] != null) {
                final DateTime end = DateTime.parse(item["endDate"]);
                endDateStr = DateFormat('MMM yy').format(end);
              }
            } catch (_) {}

            final double progress = goalAmount > 0 ? (currentAmount / goalAmount).clamp(0.0, 1.0) : 0.0;
            final int percent = (progress * 100).round();
            final bool isCompleted = percent >= 100;

            final Color barColor = isCompleted ? ColorConstants.red444 : ColorConstants.blue8E0;
            final String message =
                isCompleted ? "You're 100% to your target!" : "You're $percent% to your target! Keep saving!";
            final Color messageBg = isCompleted ? const Color(0xFFFFE5E5) : const Color(0xFFE6F6EC);
            final Color messageText = isCompleted ? ColorConstants.red444 : appColor.grey828;

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: CustomCardWidget(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyle().mediumText().copyWith(fontSize: 16.sp, color: appColor.blackColor),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          startDateStr,
                          style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor.grey151),
                        ),
                        Text(
                          endDateStr,
                          style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor.grey151),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 8.h,
                      backgroundColor: const Color(0xFFF1F1F1),
                      valueColor: AlwaysStoppedAnimation<Color>(barColor),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          currentAmount.toStringAsFixed(0),
                          style: AppTextStyle()
                              .mediumText()
                              .copyWith(fontSize: 16.sp, color: barColor, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          "($percent% Completed)",
                          style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor.grey563),
                        ),
                        Text(
                          goalAmount.toStringAsFixed(0),
                          style: AppTextStyle()
                              .mediumText()
                              .copyWith(fontSize: 16.sp, color: appColor.grey151, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 8.w),
                      decoration: BoxDecoration(
                        color: messageBg,
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Text(
                        message,
                        style: AppTextStyle().regularText().copyWith(fontSize: 10.sp, color: messageText),
                        textAlign: TextAlign.left,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
