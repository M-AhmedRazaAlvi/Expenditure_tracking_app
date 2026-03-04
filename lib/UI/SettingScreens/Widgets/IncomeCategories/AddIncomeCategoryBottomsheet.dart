import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';

class AddIncomeCategoryBottomSheet {
  void showAddIncomeCategoryBottomSheet(BuildContext context, {required Function(String name) onSave}) {
    final appColor = Theme.of(context).extension<AppColors>();
    TextEditingController amountController = TextEditingController();
    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.sp) +
              EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
          decoration: BoxDecoration(
            color: appColor?.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CloseBottomSheetWidget(title: "Add Income Categories".tr()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomInputField(
                    label: "Name".tr(),
                    hintText: "House Rent".tr(),
                    controller: amountController,
                  ),
                  SizedBox(height: 10.sp),
                  CustomTextButtonWidget(
                    text: "Save".tr(),
                    bgColor: ColorConstants.blue8E0,
                    onPressed: () {
                      String categoryName = amountController.text.trim();
                      if (categoryName.isNotEmpty) {
                        onSave(categoryName);
                        Navigator.pop(context);
                      }
                    },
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
