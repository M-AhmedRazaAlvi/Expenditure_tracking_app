import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class WhatIsBalanceBottomSheet {
  void showWhatIsBalanceBottomSheet(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.sp),
          decoration: BoxDecoration(
            color: appColor?.cardColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CloseBottomSheetWidget(title: "What is the balance?".tr()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Your balance is the total amount of money available in your account".tr(),
                    style: AppTextStyle().lightText().copyWith(color: appColor?.grey151),
                  ),
                  SizedBox(height: 20.sp),
                  CustomTextButtonWidget(
                    text: "Done".tr(),
                    bgColor: ColorConstants.blue8E0,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
