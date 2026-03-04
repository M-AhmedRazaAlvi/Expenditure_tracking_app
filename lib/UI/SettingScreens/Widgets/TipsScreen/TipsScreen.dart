import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/CommonWidget/CustomCardWidget.dart';
import '../../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/AssetImages.dart';

class TipsScreen extends StatelessWidget {
  TipsScreen({super.key});

  final List<Map<String, String>> tipsList = [
    {
      "title": "Track Every Expense, No Matter How Small".tr(),
      "subtitle": "Small purchases add up quickly.".tr(),
    },
    {
      "title": "Set Budget Categories".tr(),
      "subtitle": "Organize your spending into categories.".tr(),
    },
    {
      "title": "Use Daily Reminders".tr(),
      "subtitle": "Make tracking a habit!".tr(),
    },
    {
      "title": "Review Your Spending Weekly".tr(),
      "subtitle": "Take a few minutes each week to review your expenses.".tr(),
    },
    {
      "title": "Identify Unnecessary Expenses".tr(),
      "subtitle": "Look at your transaction history—are there subscriptions?".tr(),
    },
    {
      "title": "Use Visual Insights".tr(),
      "subtitle": "Graphs and charts make it easier to see spending patterns.".tr(),
    },
    {
      "title": "Plan for Future Expenses".tr(),
      "subtitle": "Unexpected expenses happen.".tr(),
    },
    {
      "title": "Set Financial Goals".tr(),
      "subtitle": "Whether it’s saving for a trip".tr(),
    },
    {
      "title": "Stay Consistent".tr(),
      "subtitle": "The key to financial success is consistency.".tr(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(
        title: "Tips".tr(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
                decoration: BoxDecoration(
                  color: appColor?.whiteColor,
                  borderRadius: BorderRadius.circular(12.r),
                  image: DecorationImage(
                    image: AssetImage(AssetsImages.image1),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                        context.watch<ThemeProvider>().isDarkMode ? appColor!.green6FF : Colors.transparent,
                        BlendMode.srcOver),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 60.h,
                      width: 60.w,
                      child: appAssetImage(
                        AssetsImages.personWork,
                        double.infinity,
                        double.infinity,
                      ),
                    ),
                    SizedBox(width: 15.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Tips for Smart Expense Tracking".tr(),
                            style: AppTextStyle()
                                .regularText()
                                .copyWith(fontSize: 14.sp, fontWeight: FontWeight.w600, color: appColor?.grey828),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            "Tips for Better Financial Management".tr(),
                            style: AppTextStyle().lightText().copyWith(fontSize: 11.sp, color: appColor?.grey828),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              Expanded(
                child: ListView.builder(
                  itemCount: tipsList.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 10.h),
                      child: CustomCardWidget(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tipsList[index]["title"]!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: appColor?.grey828),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              tipsList[index]["subtitle"]!,
                              style: AppTextStyle().lightText().copyWith(fontSize: 12.sp, color: appColor?.grey828),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
