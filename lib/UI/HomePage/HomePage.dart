import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:expenditure_tracking_app/Components/Text/FormattedAmountWidget.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Model/ExpenseModel/AddExpenseModel.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../Components/AppImages/AppAssetsImage.dart';
import '../../Components/Button/CustomTextButtonWidget.dart';
import '../../Components/CircularIndicator/CustomProgressIndicator.dart';
import '../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../Provider/AppExitProvider/AppExitProvider.dart';
import '../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../Utils/Constant/AppColors/AppColors.dart';
import '../../Utils/Constant/AssetImages.dart';
import '../../Utils/Constant/RouteConstant.dart';
import '../ExpenseDetails/AddExpenseBottomSheet.dart';
import 'Widget/HomeHeader.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AddExpenseProvider>(context, listen: false).loadExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    final appExitProvider = Provider.of<AppExitProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          HomeHeader(),
          Consumer<SettingUpProvider>(builder: (context, settingUpProvider, _) {
            return Container(
              padding: EdgeInsets.all(15.sp),
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                  color: appColor?.cardColor,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30.r),
                  )),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _summaryCard("Balance".tr(), double.parse(settingUpProvider.amountController.text),
                          appColor!.blue8E0, true, () {
                        Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.balanceScreen, (route) => true);
                      }, appColor),
                      SizedBox(width: 5.w),
                      _summaryCard("Savings".tr(), settingUpProvider.totalSavings, Colors.white, false, () {
                        Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.savingsScreen, (route) => true);
                      }, appColor),
                      SizedBox(width: 5.w),
                      _summaryCard("Debt".tr(), settingUpProvider.totalRemainingDebtCombined, Colors.white, false, () {
                        Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.debtsScreen, (route) => true);
                      }, appColor),
                    ],
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: 10.h),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15.w),
                    child: Column(
                      children: [
                        _buildMonthlyBudget(context, appColor),
                        SizedBox(height: 15.h),
                        _buildExpenseList(appColor)
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
          SafeArea(child: _buildAddExpense(context, appColor)),
        ],
      ),
    );
  }

  Widget _buildExpenseList(AppColors? appColor) {
    return Consumer<AddExpenseProvider>(
      builder: (context, addExpenseProvider, child) {
        List<AddExpenseModel> expenses = addExpenseProvider.expenses;

        if (expenses.isEmpty) {
          return Visibility(
            visible: true,
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: appColor?.green6FF,
                image: DecorationImage(
                  image: AssetImage(AssetsImages.image3),
                  colorFilter: context.watch<ThemeProvider>().isDarkMode
                      ? ColorFilter.mode(appColor!.green6FF, BlendMode.srcATop)
                      : null,
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 42.h,
                    width: 42.w,
                    child: appAssetImage(
                      AssetsImages.bellIcon,
                      double.infinity,
                      double.infinity,
                    ),
                  ),
                  Text(
                    "Don’t Forget to Log Your Expenses!".tr(),
                    style: AppTextStyle().mediumText().copyWith(color: appColor?.blackColor),
                  ),
                  Text(
                    "Stay on top of your budget by tracking your expenses daily. Small habits lead to big savings!"
                        .tr(),
                    style: AppTextStyle().lightText().copyWith(fontSize: 12.sp, color: appColor?.blackColor),
                  ),
                ],
              ),
            ),
          );
        }
        Map<String, List<AddExpenseModel>> groupedExpenses = {};
        for (var expense in expenses) {
          String dateKey = DateFormat('yyyy-MM-dd').format(expense.date);
          if (!groupedExpenses.containsKey(dateKey)) {
            groupedExpenses[dateKey] = [];
          }
          groupedExpenses[dateKey]!.add(expense);
        }

        List<String> sortedDates = groupedExpenses.keys.toList()..sort((a, b) => a.compareTo(b));
        return CustomCardWidget(
          elevation: 0,
          bgColor: appColor?.cardColor,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: sortedDates.length,
            itemBuilder: (context, index) {
              String dateKey = sortedDates[index];
              List<AddExpenseModel> dailyExpenses = groupedExpenses[dateKey]!;
              double totalAmount = dailyExpenses.fold(
                0.0,
                (sum, item) => sum + (item.amount ?? 0.0),
              );
              DateTime date = DateTime.parse(dateKey);
              String formattedDate = DateFormat('EEEE d MMM yyyy').format(date);
              return Column(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            formattedDate,
                            style: AppTextStyle().lightText().copyWith(
                                  fontSize: 14.sp,
                                  color: appColor?.grey828,
                                ),
                          ),
                          Text(
                            totalAmount.toStringAsFixed(0),
                            style: AppTextStyle().mediumText().copyWith(
                                  fontSize: 14.sp,
                                  color: appColor?.blackColor,
                                ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      ...dailyExpenses.map((expense) {
                        return InkWell(
                          onTap: () {
                            AddExpenseBottomSheet().showAddExpenseBottomSheet(context, true, expenseToEdit: expense);
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 5.h),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: appColor?.colorAFB,
                                  child: SizedBox(
                                    height: 20.h,
                                    width: 20.w,
                                    child: appAssetImage(expense.iconPath, double.infinity, double.infinity,
                                        imageColor: appColor?.grey563),
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    "${expense.category} / ${expense.subcategory}",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle()
                                        .regularText()
                                        .copyWith(fontSize: 14.sp, color: appColor?.grey937),
                                  ),
                                ),
                                Text(
                                  "${expense.amount.toStringAsFixed(0)}",
                                  style: AppTextStyle()
                                      .mediumText()
                                      .copyWith(fontSize: 14.sp, color: appColor?.blackColor),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                  if (index != sortedDates.length - 1) Divider(color: ColorConstants.grey7EB, thickness: 0.8),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMonthlyBudget(BuildContext context, AppColors? appColor) {
    return Consumer2<AddExpenseProvider, SettingUpProvider>(
      builder: (context, addExpenseProvider, settingUpProvider, child) {
        double monthlyBudget = double.tryParse(settingUpProvider.amountController.text) ?? 0.0;
        double totalMonthlyExpense = addExpenseProvider.totalMonthlyExpense;
        double savings = settingUpProvider.totalSavings;
        double remaining = (monthlyBudget - totalMonthlyExpense - savings).clamp(0, monthlyBudget);

        double percentSpent = (monthlyBudget > 0) ? (totalMonthlyExpense / monthlyBudget).clamp(0, double.infinity) : 0;
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: appColor?.green6FF,
            image: DecorationImage(
              image: AssetImage(AssetsImages.image3),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                  context.watch<ThemeProvider>().isDarkMode ? appColor!.green6FF : Colors.transparent,
                  BlendMode.srcOver),
            ),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () {
                  /// show selected month data
                },
                child: Row(
                  children: [
                    Text(DateFormat('MMMM yyyy').format(DateTime.now()),
                        style: AppTextStyle().mediumText().copyWith(color: appColor?.blackColor)),
                    Icon(Icons.arrow_forward_ios, size: 14.sp, color: appColor?.hintColor),
                  ],
                ),
              ),
              SizedBox(height: 15.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _budgetInfo("Remaining".tr(), remaining.toStringAsFixed(0), appColor),
                  Container(height: 45.h, width: 1.w, color: ColorConstants.hintColor),
                  _budgetInfo("Expenses".tr(), totalMonthlyExpense.toStringAsFixed(0), appColor),
                  Container(height: 45.h, width: 1.w, color: ColorConstants.hintColor),
                  _budgetInfo("Savings".tr(), savings.toStringAsFixed(0), appColor),
                ],
              ),
              SizedBox(height: 20.h),
              InkWell(
                onTap: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.totalBudgetScreen, (route) => true);
                },
                child: Container(
                  padding: EdgeInsets.all(12.sp),
                  decoration: BoxDecoration(color: appColor?.cardColor, borderRadius: BorderRadius.circular(16.sp)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Budget".tr(),
                        style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.blackColor),
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("Spent".tr(),
                              style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: appColor?.blackColor)),
                          Text("${(percentSpent * 100).toStringAsFixed(0)}%",
                              style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: appColor?.blackColor)),
                          Text("Budget".tr(),
                              style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: appColor?.blackColor)),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            totalMonthlyExpense.toStringAsFixed(0),
                            style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: appColor?.blackColor),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(top: 3.h),
                              child: CustomProgressIndicator(
                                value: percentSpent,
                                valueColor: percentSpent <= 0.5
                                    ? ColorConstants.blue8E0
                                    : percentSpent <= 1
                                        ? Colors.green
                                        : Colors.red,
                              ),
                            ),
                          ),
                          Text(
                            monthlyBudget.toStringAsFixed(0),
                            style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: appColor?.blackColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryCard(
      String title, num value, Color bgColor, bool isHighlighted, Function() onTap, AppColors? appColor) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
          decoration: BoxDecoration(
            color: isHighlighted ? bgColor : ColorConstants.transparent,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isHighlighted ? ColorConstants.transparent : appColor!.grey7EB,
            ),
            image: isHighlighted
                ? DecorationImage(
                    image: AssetImage(AssetsImages.image5),
                    fit: BoxFit.cover,
                  )
                : null, // No image when not highlighted
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle().regularText().copyWith(
                          fontSize: 12.sp,
                          color: isHighlighted ? ColorConstants.whiteColor : appColor?.blackColor,
                        ),
                  ),
                  SizedBox(width: 10.w),
                  CircleAvatar(
                    backgroundColor: isHighlighted ? appColor?.whiteColor : ColorConstants.blue8E0,
                    radius: 12.r,
                    child: Icon(
                      Icons.north_east,
                      size: 12.sp,
                      color: isHighlighted ? ColorConstants.blue8E0 : ColorConstants?.whiteColor,
                    ),
                  ),
                ],
              ),
              FormattedAmountWidget(
                amount: value,
                fontSize: 24.sp,
                textColor: isHighlighted ? ColorConstants.whiteColor : appColor?.blackColor,
                fontWeight: FontWeight.w700,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _budgetInfo(String title, String value, AppColors? appColor) {
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            style: AppTextStyle().regularText().copyWith(
                  fontSize: 12.sp,
                  color: appColor?.grey563,
                ),
          ),
          SizedBox(height: 5.h),
          Text(
            value,
            style: AppTextStyle().mediumText().copyWith(fontSize: 18.sp, color: appColor?.blackColor),
          ),
        ],
      ),
    );
  }

  Padding _buildAddExpense(BuildContext context, AppColors? appColor) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.sp),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 15.w),
              child: CustomTextButtonWidget(
                text: "0.00",
                textColor: ColorConstants.grey5DB,
                borderColor: ColorConstants.grey5DB,
                bgColor: appColor?.colorAFB,
                onPressed: () {},
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: CustomTextButtonWidget(
              text: "Add Expense".tr(),
              textColor: appColor?.grey054,
              borderColor: ColorConstants.grey5DB,
              bgColor: appColor?.colorAFB,
              onPressed: () {
                AddExpenseBottomSheet().showAddExpenseBottomSheet(context, false);
              },
              child: Icon(
                Icons.keyboard_arrow_down_sharp,
                color: appColor?.grey054,
              ),
            ),
          ),
          Expanded(
              flex: 1,
              child: CircleAvatar(
                radius: 20,
                backgroundColor: appColor?.blue8E0,
                child: Icon(
                  Icons.done_outlined,
                  color: ColorConstants.whiteColor,
                ),
              )),
        ],
      ),
    );
  }
}
