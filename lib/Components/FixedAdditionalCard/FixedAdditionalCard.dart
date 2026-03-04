import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import '../CircularIndicator/CustomProgressIndicator.dart';
import '../CommonWidget/CustomCardWidget.dart';
import '../Text/TextStyle.dart';

class FixedAdditionalCard extends StatelessWidget {
  final String liftText;
  final String rightText;
  final double fixedAmount;
  final double additionalAmount;
  final double progressValue;
  final String leftPercentageLabel;
  final String rightPercentageLabel;
  final Color? valueProgressColor;
  final Color? valueProgressBgColor;
  final Color? bgColor;
  final double? elevation;
  final EdgeInsets? margin;

  const FixedAdditionalCard({
    Key? key,
    required this.liftText,
    required this.rightText,
    required this.fixedAmount,
    required this.additionalAmount,
    required this.progressValue,
    required this.leftPercentageLabel,
    required this.rightPercentageLabel,
    this.valueProgressBgColor,
    this.valueProgressColor,
    this.bgColor,
    this.elevation,
    this.margin,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return CustomCardWidget(
      bgColor: bgColor,
      elevation: elevation,
      margin: margin ?? EdgeInsets.symmetric(horizontal: 15.sp),
      padding: EdgeInsets.symmetric(vertical: 8.sp, horizontal: 15.sp),
      radius: 16.r,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(liftText, style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey151)),
              Text(rightText, style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey151)),
            ],
          ),
          SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("${fixedAmount.toStringAsFixed(0)}",
                  style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey151)),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomProgressIndicator(
                        value: progressValue,
                        valueColor: valueProgressColor ?? ColorConstants.green83E,
                        bgColor: valueProgressBgColor ?? ColorConstants.blue8E0,
                      ),
                      SizedBox(height: 2),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.sp),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(leftPercentageLabel,
                                style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: appColor?.grey151)),
                            Text(rightPercentageLabel,
                                style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: appColor?.grey151)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Text("${additionalAmount.toStringAsFixed(0)}",
                  style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey151)),
            ],
          ),
        ],
      ),
    );
  }
}
