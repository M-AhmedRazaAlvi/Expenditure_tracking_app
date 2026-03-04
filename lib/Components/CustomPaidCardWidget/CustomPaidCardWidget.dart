import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/ColorConstants.dart';
import '../CircularIndicator/CustomProgressIndicator.dart';
import '../Text/TextStyle.dart';

class CustomPaidCardWidget extends StatelessWidget {
  final String name;
  final String date;
  final String status;
  final double paidAmount;
  final double totalAmount;
  final double progressValue;
  final Color color;
  final IconData? paidIcon;
  final bool showDivider;

  const CustomPaidCardWidget({
    Key? key,
    required this.name,
    required this.date,
    required this.status,
    required this.paidAmount,
    required this.totalAmount,
    required this.progressValue,
    this.paidIcon,
    this.color = const Color(0xFF27AE60),
    this.showDivider = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        color: ColorConstants.whiteColor,
        borderRadius: BorderRadius.circular(12.sp),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: color.withOpacity(0.1),
                      child: Icon(paidIcon ?? Icons.north_east_rounded, color: color),
                      radius: 18.r,
                    ),
                    SizedBox(width: 8.sp),
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: ColorConstants.grey937),
                      ),
                    ),
                    SizedBox(width: 5.sp),
                    Icon(Icons.circle, size: 6.sp, color: ColorConstants.grey2A2),
                    SizedBox(width: 5.sp),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 4.sp),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8.sp),
                      ),
                      child: Text(
                        status,
                        style: AppTextStyle().regularText().copyWith(color: color.withOpacity(0.8), fontSize: 12.sp),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                date,
                style: AppTextStyle().lightText().copyWith(
                      color: ColorConstants.grey280,
                      fontSize: 12.sp,
                    ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                "Paid".tr(),
                style: AppTextStyle().lightText().copyWith(fontSize: 12.sp, color: ColorConstants.grey151),
              ),
              SizedBox(width: 5.sp),
              Text(
                paidAmount.toStringAsFixed(0),
                style: AppTextStyle().regularText().copyWith(
                      color: ColorConstants.blue8E0,
                      fontSize: 14.sp,
                    ),
              ),
              SizedBox(width: 5.sp),
              Expanded(
                child: CustomProgressIndicator(value: progressValue),
              ),
              SizedBox(width: 5.sp),
              Text(
                totalAmount.toStringAsFixed(0),
                style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: ColorConstants.grey151),
              ),
              SizedBox(width: 5.sp),
              Text(
                "Total".tr(),
                style: AppTextStyle().lightText().copyWith(fontSize: 12.sp, color: ColorConstants.grey151),
              ),
            ],
          ),
          if (showDivider) SizedBox(height: 10.sp),
          if (showDivider) Divider(),
        ],
      ),
    );
  }
}
