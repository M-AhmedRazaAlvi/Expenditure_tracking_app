import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import '../Text/TextStyle.dart';

class CustomColumnText extends StatelessWidget {
  final String title;
  final String percentage;
  final bool? isPositive;

  const CustomColumnText({
    super.key,
    required this.title,
    required this.percentage,
    this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return Column(
      children: [
        Text(
          title,
          style: AppTextStyle().regularText().copyWith(
                fontSize: 12.sp,
                color: appColor?.grey563,
              ),
        ),
        SizedBox(height: 4.h),
        Row(
          children: [
            Text(
              percentage,
              style: AppTextStyle().regularText().copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: isPositive == true ? ColorConstants.green399 : ColorConstants.red444,
                  ),
            ),
            Icon(
              isPositive == true ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 14.sp,
              color: isPositive == true ? ColorConstants.green399 : ColorConstants.red444,
            ),
          ],
        ),
      ],
    );
  }
}
