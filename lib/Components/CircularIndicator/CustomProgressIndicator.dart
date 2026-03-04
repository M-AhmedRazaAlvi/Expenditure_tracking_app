import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';

class CustomProgressIndicator extends StatelessWidget {
  const CustomProgressIndicator(
      {super.key, required this.value, this.valueColor, this.bgColor, this.padding, this.minHeight});

  final double value;
  final double? minHeight;
  final Color? valueColor;
  final Color? bgColor;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Padding(
      padding: padding ?? EdgeInsets.symmetric(horizontal: 10.w),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: value,
          backgroundColor: bgColor ?? appColor?.greyCF0,
          valueColor: AlwaysStoppedAnimation<Color>(valueColor ?? ColorConstants.blue8E0),
          minHeight: minHeight ?? 8,
        ),
      ),
    );
  }
}
