import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const String fontMontserrat = "Montserrat";

class AppTextStyle {
  TextStyle extraBoldText() {
    return TextStyle(
      fontSize: 16.sp,
      fontFamily: fontMontserrat,
      fontWeight: FontWeight.w900,
      color: ColorConstants.blackColor,
    );
  }

  TextStyle boldText() {
    return TextStyle(
      fontSize: 16.sp,
      fontFamily: fontMontserrat,
      fontWeight: FontWeight.w700,
      color: ColorConstants.blackColor,
    );
  }

  TextStyle mediumText() {
    return TextStyle(
      fontSize: 16.sp,
      fontFamily: fontMontserrat,
      fontWeight: FontWeight.w600,
      color: ColorConstants.blackColor,
    );
  }

  TextStyle regularText() {
    return TextStyle(
      fontSize: 16.sp,
      fontFamily: fontMontserrat,
      fontWeight: FontWeight.w500,
      color: ColorConstants.blackColor,
    );
  }

  TextStyle lightText() {
    return TextStyle(
      fontSize: 16.sp,
      fontFamily: fontMontserrat,
      fontWeight: FontWeight.w400,
      color: ColorConstants.blackColor,
    );
  }
}
