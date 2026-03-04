import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/CommonWidget/CustomCardWidget.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Model/ExpenseModel/AddExpenseModel.dart';
import '../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/AssetImages.dart';

class LifeStyleWidget extends StatelessWidget {
  const LifeStyleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    final expenses = Provider.of<AddExpenseProvider>(context).currentMonthExpenses;
    // Sum expenses for each category
    final Map<String, double> categoryTotals = {};
    for (var e in expenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }
    // Sort categories by total spent, descending
    final sortedCategories = categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final usedCategories = sortedCategories.where((e) => e.value > 0).toList();
    return CustomCardWidget(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Lifestyle Categories".tr(),
            style: AppTextStyle().mediumText().copyWith(fontSize: 14.sp, color: appColor?.grey828),
          ),
          SizedBox(height: 10.h),
          if (usedCategories.isEmpty)
            Text(
              "No lifestyle category spending this month.".tr(),
              style: AppTextStyle().regularText().copyWith(color: appColor?.grey563),
            ),
          ListView.builder(
            itemCount: usedCategories.length,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final entry = usedCategories[index];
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
              String iconPath = expenseForCategory.iconPath;
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 6.h),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: appColor?.colorAFB),
                      padding: EdgeInsets.all(10.sp),
                      child: SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child: appAssetImage(iconPath, double.infinity, double.infinity, svgColor: appColor?.grey563),
                      ),
                    ),
                    SizedBox(width: 10.sp),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: AppTextStyle().regularText().copyWith(color: appColor?.grey937),
                      ),
                    ),
                    Text(
                      entry.value.toStringAsFixed(0),
                      style: AppTextStyle().regularText().copyWith(color: appColor?.grey937),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
