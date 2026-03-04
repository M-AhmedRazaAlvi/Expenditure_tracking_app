import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import '../AppImages/AppAssetsImage.dart';
import '../Text/TextStyle.dart';

class CustomRowIconText extends StatelessWidget {
  const CustomRowIconText({
    super.key,
    this.image,
    required this.text,
    this.iconWidget,
    this.onTap,
    this.padding,
    this.textColor,
    this.imageColor,
    this.borderColor,
    this.textStyle,
  });

  final String? image;
  final String text;
  final Widget? iconWidget;
  final Function()? onTap;
  final EdgeInsets? padding;
  final Color? textColor;
  final Color? imageColor;
  final Color? borderColor;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Material(
      color: appColor?.cardColor,
      borderRadius: BorderRadius.circular(12.sp),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.sp),
        splashColor: Colors.black26,
        highlightColor: Colors.black26,
        child: Container(
          padding: padding ?? EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.sp),
              color: appColor?.cardColor,
              border: Border.all(color: borderColor ?? ColorConstants.transparent)),
          child: Row(
            children: [
              image != null
                  ? Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: appColor?.colorAFB),
                      padding: EdgeInsets.all(10.sp),
                      child: SizedBox(
                          height: 20.h,
                          width: 20.w,
                          child: appAssetImage(image, double.infinity, double.infinity,
                              svgColor: imageColor ?? appColor?.grey563)),
                    )
                  : SizedBox(),
              SizedBox(
                width: 10.sp,
              ),
              Expanded(
                  child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textStyle ??
                    AppTextStyle().regularText().copyWith(color: textColor ?? appColor?.grey937, fontSize: 14.sp),
              )),
              Padding(
                padding: EdgeInsetsDirectional.only(start: 8.w),
                child: iconWidget ??
                    Icon(
                      size: 14.sp,
                      Icons.arrow_forward_ios,
                      color: appColor?.grey5DB,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
