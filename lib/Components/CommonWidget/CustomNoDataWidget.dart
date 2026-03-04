import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/AssetImages.dart';
import '../AppImages/AppAssetsImage.dart';
import '../Text/TextStyle.dart';

class CustomNoDataWidget extends StatelessWidget {
  const CustomNoDataWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 25.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 18.h,
            width: 21.w,
            child: appAssetImage(
              AssetsImages.noData,
              double.infinity,
              double.infinity,
              svgColor: appColor?.grey3AF,
            ),
          ),
          SizedBox(
            width: 10.w,
          ),
          Text(
            "No data to display".tr(),
            textAlign: TextAlign.center,
            style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: appColor?.grey3AF),
          ),
        ],
      ),
    );
  }
}
