import 'package:expenditure_tracking_app/Components/AppImages/AppAssetsImage.dart';
import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:expenditure_tracking_app/Utils/Constant/RouteConstant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.sp) + EdgeInsets.only(top: 50.sp),
      color: appColor?.cardColor,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.settingScreen, (route) => true);
                },
                child: Container(
                    padding: EdgeInsets.all(7.sp),
                    decoration:
                        BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ColorConstants.grey7EB)),
                    child: Icon(
                      Icons.settings_outlined,
                      size: 20.sp,
                      color: appColor?.grey151,
                    )),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircularProgressIndicator(
                  strokeWidth: 6.0,
                  value: 0.3,
                  backgroundColor: ColorConstants.blue8E0,
                  color: ColorConstants.green83E,
                ),
              ),
              Container(
                padding: EdgeInsets.all(6.sp),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ColorConstants.grey7EB)),
                child: InkWell(
                    onTap: () {
                      Navigator.of(context).pushNamed(RouteConstant.appBottomNavBarUI);
                    },
                    child: appAssetImage(AssetsImages.circleChartIcon, 24.sp, 24.sp, svgColor: appColor?.grey151)),
              )
            ],
          ),
        ],
      ),
    );
  }
}
