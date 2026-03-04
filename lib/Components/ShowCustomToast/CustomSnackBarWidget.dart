import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AssetImages.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import '../AppImages/AppAssetsImage.dart';

class CustomSnackBarWidget {
  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ColorConstants.green981,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
        content: Row(
          children: [
            Container(
              height: 18.h,
              width: 18.w,
              child: appAssetImage(
                AssetsImages.checkCircle,
                double.infinity,
                double.infinity,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        duration: Duration(seconds: 3),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      ),
    );
  }
}
