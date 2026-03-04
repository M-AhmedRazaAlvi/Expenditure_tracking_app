import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/ColorConstants.dart';

class CustomContainerWidget extends StatelessWidget {
  const CustomContainerWidget({
    super.key,
    this.radius,
    this.borderColor,
    this.bgColor,
    this.boxShape,
    this.padding,
    this.margin,
    required this.child,
  });

  final double? radius;
  final Color? borderColor;
  final Color? bgColor;
  final BoxShape? boxShape;
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? EdgeInsets.all(8.sp),
      margin: margin,
      decoration: BoxDecoration(
          color: bgColor ?? ColorConstants.transparent,
          borderRadius: BorderRadius.circular(radius ?? 12),
          shape: boxShape ?? BoxShape.rectangle,
          border: Border.all(color: borderColor ?? ColorConstants.color5DD)),
      child: child,
    );
  }
}
