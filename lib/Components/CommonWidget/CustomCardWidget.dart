import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';

class CustomCardWidget extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? bgColor;
  final double? radius;
  final double? elevation;

  const CustomCardWidget(
      {super.key, required this.child, this.padding, this.margin, this.bgColor, this.radius, this.elevation});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Card(
        margin: margin,
        color: bgColor ?? appColor?.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius ?? 20.sp),
        ),
        elevation: elevation ?? 1,
        child: Padding(
          padding: padding ?? EdgeInsets.symmetric(vertical: 12.sp, horizontal: 15.sp),
          child: child,
        ));
  }
}
