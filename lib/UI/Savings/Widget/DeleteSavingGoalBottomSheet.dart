import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../Services/SetupDatabaseHelper/SavingsDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import 'DeleteSuccessfullyBottomSheet.dart';

class DeleteSavingGoalBottomSheet {
  void showDeleteSavingGoalBottomSheet(BuildContext context, int savingId) {
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.sp),
          decoration: BoxDecoration(
            color: appColor?.colorAFB,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CloseBottomSheetWidget(title: "Delete Goal".tr()),
              SizedBox(height: 10.sp),
              Text(
                "Are you sure you want to delete this goal?\nThis action cannot be undone.".tr(),
                style: AppTextStyle().lightText().copyWith(color: appColor?.grey563),
              ),
              SizedBox(height: 20.sp),
              Row(
                children: [
                  Expanded(
                    child: CustomTextButtonWidget(
                      borderColor: appColor?.color5DD,
                      text: "Cancel".tr(),
                      bgColor: appColor?.cardColor,
                      textColor: appColor?.grey054,
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomTextButtonWidget(
                      text: "Delete".tr(),
                      bgColor: ColorConstants.red626,
                      onPressed: () async {
                        await SavingsDatabaseHelper().deleteSaving(savingId);
                        Provider.of<SettingUpProvider>(context, listen: false)
                            .setSavingsList(await SavingsDatabaseHelper().getSavings());
                        Navigator.of(context).pop();

                        DeleteSuccessfullyBottomSheet().showDeleteSuccessfullyBottomSheet(context, "Goal".tr(), true);
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.sp),
            ],
          ),
        ),
      ),
    );
  }
}
