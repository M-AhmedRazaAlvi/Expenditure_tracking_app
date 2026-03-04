import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/AppImages/AppAssetsImage.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class DeleteSuccessfullyBottomSheet {
  void showDeleteSuccessfullyBottomSheet(BuildContext context, String title, bool edit) {
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(15.sp),
              decoration: BoxDecoration(
                color: appColor?.colorAFB,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(Icons.close, color: appColor?.color0A2),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  Container(
                    height: 300.h,
                    width: 300.w,
                    child: appAssetImage(
                      AssetsImages.deleteImage1,
                      double.infinity,
                      double.infinity,
                    ),
                  ),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: AppTextStyle().boldText().copyWith(fontSize: 30.sp, color: appColor?.blackColor),
                      children: [
                        TextSpan(text: "$title "),
                        TextSpan(text: "Deleted\nSuccessfully".tr()),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.sp),
                  RichText(
                    text: TextSpan(
                      style: AppTextStyle().lightText().copyWith(color: appColor?.grey563),
                      children: [
                        TextSpan(text: "The".tr()),
                        TextSpan(text: " $title "),
                        TextSpan(text: "has been successfully deleted.".tr()),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.sp),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextButtonWidget(
                          text: "Done".tr(),
                          bgColor: ColorConstants.blue8E0,
                          onPressed: () {
                            if (edit == true) {
                              Navigator.of(context).pop();
                              Navigator.of(context).pop();
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.sp),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
