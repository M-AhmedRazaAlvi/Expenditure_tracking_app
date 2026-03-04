import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Components/CircularIndicator/CustomProgressIndicator.dart';
import '../../../Components/CommonWidget/CustomRightCircleShowDetailsCard/CustomRightCircleShowDetailsCard.dart';
import '../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../Components/FixedAdditionalCard/FixedAdditionalCard.dart';
import '../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../Services/BudgetGroupDataBaseHelper/BudgetItemDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../AddBudget/AddBudgetGroupButtonBottomSheet.dart';
import '../EditBudget/BudgetEditDeleteButtonBottomSheet.dart';

class TotalBudgetScreen extends StatefulWidget {
  const TotalBudgetScreen({super.key});

  @override
  State<TotalBudgetScreen> createState() => _TotalBudgetScreenState();
}

class _TotalBudgetScreenState extends State<TotalBudgetScreen> {
  final GlobalKey<ExpandableBudgetListState> _budgetListKey = GlobalKey();
  bool _isFirstBuild = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isFirstBuild) {
      final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);
      final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);

      Future.microtask(() {
        final total = addExpenseProvider.totalMonthlyExpense +
            settingUpProvider.totalSavings +
            settingUpProvider.totalRemainingDebtCombined +
            addExpenseProvider.sortTotalSpentAmount;

        addExpenseProvider.totalSpentBudget = total;

        // ✅ MOVE IT HERE
        addExpenseProvider.calculateTotalSpent(
          savings: settingUpProvider.totalSavings,
          debt: settingUpProvider.totalRemainingDebtCombined,
        );
      });

      _isFirstBuild = false;
    }
  }

  bool _isAscending = true;

  @override
  Widget build(BuildContext context) {
    final settingUpProvider = Provider.of<SettingUpProvider>(context);
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context);

    final double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
    final totalMonthlyExpense = addExpenseProvider.totalMonthlyExpense;
    final wants = settingUpProvider.totalSavings;
    final debt = settingUpProvider.totalRemainingDebtCombined;
    print("totalMonthlyExpense ========= $totalMonthlyExpense");
    print("wants ========= $wants");
    print("debt ========= $debt");
    print("addExpenseProvider.sortTotalSpentAmount ========= ${addExpenseProvider.sortTotalSpentAmount}");
    final totalSpent = totalMonthlyExpense + wants + debt + addExpenseProvider.sortTotalSpentAmount;
    final remaining = monthlyBudget - totalSpent;
    double essentialsPercent = (totalMonthlyExpense / monthlyBudget).clamp(0, 1);
    double wantsPercent = (wants / monthlyBudget).clamp(0, 1);
    double debtPercent = (debt / monthlyBudget).clamp(0, 1);
    double remainingPercent = (remaining / monthlyBudget).clamp(0, 1);

    final double progressValue = (totalSpent / monthlyBudget).clamp(0, 1);
    final leftLabel = '${(progressValue * 100).toStringAsFixed(1)}%';
    final rightLabel = '${((1 - progressValue) * 100).toStringAsFixed(1)}%';

    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(title: "Total Budget".tr()),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: appColor?.green6FF,
                ),
                padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
                child: Column(
                  children: [
                    SizedBox(height: 10.h),
                    CustomRightCircleShowDetailsCard(
                      percentages: [essentialsPercent, debtPercent, wantsPercent, remainingPercent],
                      colors: [
                        ColorConstants.blue8E0,
                        ColorConstants.red171,
                        ColorConstants.green83E,
                        ColorConstants.grey5DD,
                      ],
                      centerText: '',
                      centerValue: monthlyBudget.toStringAsFixed(0),
                      summaryData: [
                        {
                          "color": ColorConstants.blue8E0,
                          "label": "Essentials".tr(),
                          "value": totalMonthlyExpense.toStringAsFixed(0),
                        },
                        {
                          "color": ColorConstants.green83E,
                          "label": "Wants".tr(),
                          "value": wants.toStringAsFixed(0),
                        },
                        {
                          "color": ColorConstants.red171,
                          "label": "Debts".tr(),
                          "value": debt.toStringAsFixed(0),
                        },
                      ],
                    ),
                    Divider(color: ColorConstants.color5DD),
                    FixedAdditionalCard(
                      margin: EdgeInsets.zero,
                      bgColor: appColor?.green6FF,
                      elevation: 0,
                      liftText: "Spent".tr(),
                      rightText: "Remaining".tr(),
                      fixedAmount: totalSpent,
                      additionalAmount: remaining,
                      progressValue: progressValue,
                      valueProgressColor: ColorConstants.green83E,
                      valueProgressBgColor: ColorConstants.whiteColor,
                      leftPercentageLabel: leftLabel,
                      rightPercentageLabel: rightLabel,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () {
                      _budgetListKey.currentState?.sortBudgetsBySpent(ascending: _isAscending);
                      setState(() {
                        _isAscending = !_isAscending;
                      });
                    },
                    child: Row(
                      children: [
                        Icon(Icons.sort, color: ColorConstants.blue8E0),
                        const SizedBox(width: 6),
                        Text(
                          "Sort".tr(),
                          style: AppTextStyle().mediumText().copyWith(
                                color: ColorConstants.blue8E0,
                              ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      AddBudgetGroupButtonBottomSheet().showAddBudgetGroupButtonBottomSheet(context, () {
                        _budgetListKey.currentState?.loadBudgetData();
                      });
                    },
                    child: Icon(Icons.add, color: ColorConstants.blue8E0),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              ExpandableBudgetList(key: _budgetListKey),
            ],
          ),
        ),
      ),
    );
  }
}

class ExpandableBudgetList extends StatefulWidget {
  const ExpandableBudgetList({Key? key}) : super(key: key);

  @override
  ExpandableBudgetListState createState() => ExpandableBudgetListState();
}

class ExpandableBudgetListState extends State<ExpandableBudgetList> {
  List<BudgetCategory> budgets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBudgetData();
  }

  Future<void> loadBudgetData() async {
    setState(() {
      isLoading = true;
    });

    final items = await BudgetItemDatabaseHelper().getAllItems();
    Map<String, List<BudgetItemModel>> groupedByGroup = {};

    for (var item in items) {
      final groupName = item.groupName.isNotEmpty ? item.groupName : "No Group".tr();
      groupedByGroup.putIfAbsent(groupName, () => []).add(item);
    }

    List<BudgetCategory> tempBudgets = [];

    groupedByGroup.forEach((groupName, subItems) {
      double spentSum = subItems.fold(0, (sum, e) => sum + e.amount);
      double totalSum = subItems.fold(0, (sum, e) => sum + e.totalAmount);
      final color = (spentSum >= totalSum) ? ColorConstants.red444 : ColorConstants.green83E;

      List<Map<String, dynamic>> subs = subItems
          .map((e) => {
                "id": e.id,
                "category": e.category,
                "name": e.subcategory.isNotEmpty ? e.subcategory : e.category,
                "spent": e.amount.toInt(),
                "total": e.totalAmount.toInt(),
                "color": (e.amount >= e.totalAmount) ? ColorConstants.red444 : ColorConstants.green83E,
              })
          .toList();

      tempBudgets.add(BudgetCategory(
        groupName: groupName,
        spent: spentSum.toInt(),
        total: totalSum.toInt(),
        color: color,
        isExpanded: false,
        subItems: subs,
      ));
    });

    setState(() {
      budgets = tempBudgets;
      isLoading = false;
    });
  }

  void sortBudgetsBySpent({bool ascending = true}) {
    setState(() {
      budgets.sort((a, b) => ascending ? a.spent.compareTo(b.spent) : b.spent.compareTo(a.spent));
    });
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context);

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (budgets.isEmpty) {
      return const Center(child: Text("No budget data available."));
    }

    final double totalSpent = budgets.fold(0, (sum, item) => sum + item.spent);
    addExpenseProvider.sortTotalSpentAmount = totalSpent;

    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            CustomCardWidget(
              padding: EdgeInsets.symmetric(vertical: 12.sp, horizontal: 12.sp),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: budgets.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final item = budgets[index];
                  double progress = (item.spent / item.total).clamp(0.0, 1.0);
                  // bool hasMultipleSubItems = item.subItems.length > 1;
                  bool hasSubItems = item.subItems.isNotEmpty;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: hasSubItems
                            ? () {
                                setState(() {
                                  item.isExpanded = !item.isExpanded;
                                });
                              }
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2))),
                          ),
                          child: Row(
                            children: [
                              if (hasSubItems)
                                Icon(
                                  item.isExpanded ? Icons.keyboard_arrow_down : Icons.arrow_forward_ios,
                                  size: item.isExpanded ? 30 : 20,
                                  color: appColor?.grey151,
                                )
                              else
                                const SizedBox(width: 0),
                              if (!hasSubItems)
                                Icon(Icons.circle, size: 8, color: item.color)
                              else
                                const SizedBox(width: 0),
                              SizedBox(width: item.isExpanded ? 0 : 5),
                              Expanded(
                                flex: 2,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.groupName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyle().mediumText().copyWith(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: appColor?.grey151,
                                            ),
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      "${item.spent}",
                                      style:
                                          AppTextStyle().regularText().copyWith(fontSize: 12, color: appColor?.grey151),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 3,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: CustomProgressIndicator(
                                        padding: EdgeInsets.zero,
                                        minHeight: 8,
                                        value: progress,
                                        valueColor: item.color,
                                        bgColor: ColorConstants.color4F6,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      "${item.total}",
                                      style:
                                          AppTextStyle().regularText().copyWith(fontSize: 12, color: appColor?.grey151),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (item.isExpanded && item.subItems.isNotEmpty)
                        ...item.subItems.map((sub) {
                          double subProgress = (sub["spent"] / sub["total"]).clamp(0.0, 1.0);
                          Color subColor = sub["color"] ?? item.color;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6).add(const EdgeInsets.only(left: 30)),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.2))),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.circle, size: 6, color: subColor),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    flex: 1,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            sub["name"],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyle()
                                                .regularText()
                                                .copyWith(fontSize: 12, color: appColor?.grey151),
                                          ),
                                        ),
                                        Text(
                                          "${sub["spent"]}",
                                          style: AppTextStyle()
                                              .regularText()
                                              .copyWith(fontSize: 12, color: appColor?.grey151),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 2,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: CustomProgressIndicator(
                                            padding: EdgeInsets.zero,
                                            minHeight: 6,
                                            value: subProgress,
                                            valueColor: subColor,
                                            bgColor: ColorConstants.color4F6,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          "${sub["total"]}",
                                          style: AppTextStyle()
                                              .regularText()
                                              .copyWith(fontSize: 12, color: appColor?.grey151),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      final itemId = sub["id"];
                                      if (itemId != null) {
                                        BudgetEditDeleteButtonBottomSheet().showBudgetEditDeleteButtonBottomSheet(
                                          context,
                                          loadBudgetData,
                                          itemId,
                                        );
                                      } else {}
                                    },
                                    child: Icon(
                                      Icons.more_vert,
                                      color: appColor?.grey151,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BudgetCategory {
  final String groupName;
  final int spent;
  final int total;
  final Color color;
  bool isExpanded;
  final List<Map<String, dynamic>> subItems;

  BudgetCategory({
    required this.groupName,
    required this.spent,
    required this.total,
    required this.color,
    required this.isExpanded,
    required this.subItems,
  });
}
