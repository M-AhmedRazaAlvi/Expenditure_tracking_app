import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/Text/FormattedAmountWidget.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';

class BudgetSummaryCard extends StatelessWidget {
  final String title;
  final List<Map<String, String>> budgetData;

  const BudgetSummaryCard({
    super.key,
    required this.title,
    required this.budgetData,
  });

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return Card(
      color: appColor?.cardColor,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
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
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: budgetData.map((data) {
                return _buildStatCard(appColor!, data["title"]!, data["amount"]!,
                    data["title"] == "Allocated Budget".tr() ? true : false);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 **Single Budget Stat Card**
  Widget _buildStatCard(AppColors appColor, String title, String amount, bool percentage) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 6.w),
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
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: AppTextStyle().regularText().copyWith(fontSize: 9.sp, color: appColor.grey563),
          ),
          percentage
              ? Text(
                  amount,
                  style: AppTextStyle()
                      .regularText()
                      .copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700, color: appColor.grey937),
                )
              : FormattedAmountWidget(
                  amount: double.parse(amount),
                  fontSize: 18.sp,
                  textColor: appColor.grey937,
                  fontWeight: FontWeight.w700,
                ),
        ],
      ),
    );
  }
}
