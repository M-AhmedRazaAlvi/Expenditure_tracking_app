import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_switch/flutter_switch.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';

class CustomSwitchButton extends StatelessWidget {
  bool? value, showOnOff;
  Color? activeColor, trackColor, thumbColor, inactiveColor, borderColor;
  void Function(bool)? onChange;

  CustomSwitchButton(
      {this.value = true,
      this.onChange,
      this.activeColor,
      this.trackColor,
      this.borderColor,
      this.thumbColor,
      this.inactiveColor,
      this.showOnOff});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Padding(
      padding: EdgeInsets.all(12.sp),
      child: FlutterSwitch(
        height: 23.0,
        width: 42.0,
        padding: 1.0,
        toggleSize: 20.0,
        borderRadius: 20,
        showOnOff: showOnOff ?? false,
        toggleColor: thumbColor ?? appColor!.whiteColor,
        activeColor: activeColor ?? ColorConstants.blue8E0,
        inactiveColor: inactiveColor ?? ColorConstants.color4F6,
        activeTextColor: ColorConstants.blue8E0,
        inactiveTextColor: ColorConstants.blue8E0,
        activeTextFontWeight: FontWeight.w400,
        inactiveTextFontWeight: FontWeight.w400,
        switchBorder: Border.all(color: borderColor ?? ColorConstants.transparent),
        value: value!,
        onToggle: onChange!,
      ),
    );
  }
}
