import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Utils/Constant/AppColors/AppColors.dart';
import '../../Utils/Constant/ColorConstants.dart';
import '../Text/TextStyle.dart';
import 'CustomTextFormField.dart';

class CustomInputField extends StatelessWidget {
  CustomInputField(
      {super.key,
      required this.label,
      required this.controller,
      this.hintText,
      this.keyboardType,
      this.borderColor,
      this.isEnable = true,
      this.onChange,
      this.labelText,
      this.focusNode,
      this.onEditingComplete});

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final TextInputType? keyboardType;
  final Color? borderColor;
  final bool? isEnable;
  final FocusNode? focusNode;
  void Function(String)? onChange;
  void Function()? onEditingComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).extension<AppColors>();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyle().regularText().copyWith(color: theme?.grey054)),
          SizedBox(height: 5.sp),
          CustomTextFormField(
            controller: controller,
            hintText: hintText,
            inputType: keyboardType,
            labelText: labelText,
            node: focusNode,
            borderColor: borderColor ?? ColorConstants.grey5DD,
            fillColor: theme?.cardColor,
            borderRadius: 8.sp,
            isEnable: isEnable ?? false,
            style: TextStyle(color: theme?.grey085),
            hintStyle: TextStyle(color: theme?.grey085),
            cursorColor: theme?.blackColor,
            contentPadding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 12.h),
            onChange: onChange,
            onEditingComplete: onEditingComplete,
          ),
        ],
      ),
    );
  }
}
