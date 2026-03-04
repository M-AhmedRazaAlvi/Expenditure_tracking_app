import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../Text/TextStyle.dart';

class CustomAddIconWidget extends StatelessWidget {
  final String text;

  final Function() onTap;
  final Widget IconWidget;
  final Color? bgColor;
  final Color? textColor;

  const CustomAddIconWidget(
      {super.key, required this.text, required this.onTap, required this.IconWidget, this.bgColor, this.textColor});

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>();

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.sp),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.sp),
            color: bgColor ?? appColors?.whiteColor,
            border: Border.all(color: appColors!.grey5DD)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: AppTextStyle().regularText().copyWith(color: textColor ?? appColors.grey054, fontSize: 14.sp),
            ),
            SizedBox(child: IconWidget)
          ],
        ),
      ),
    );
  }
}
