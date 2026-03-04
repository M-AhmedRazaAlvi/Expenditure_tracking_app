import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Components/AppImages/AppAssetsImage.dart';
import '../../Components/Button/CustomTextButtonWidget.dart';
import '../../Utils/Constant/AssetImages.dart';
import '../../Utils/Constant/RouteConstant.dart';

class SetupCompleteScreen extends StatelessWidget {
  const SetupCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants.blue8E0,
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              child: Image.asset(
                AssetsImages.completeImage,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(20.sp),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 242.h,
                    width: 242.w,
                    child: appAssetImage(
                      AssetsImages.illustrated,
                      double.infinity,
                      double.infinity,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // **Main Heading**
                  Text("Setup Complete!".tr(),
                      style: AppTextStyle()
                          .regularText()
                          .copyWith(fontSize: 36.sp, fontWeight: FontWeight.w800, color: ColorConstants.whiteColor)),

                  SizedBox(height: 15.sp),
                  RichText(
                    text: TextSpan(
                      text: "You're ready to start".tr(),
                      style: AppTextStyle().mediumText().copyWith(
                            fontSize: 22.sp,
                            color: ColorConstants.whiteColor,
                          ),
                      children: <TextSpan>[
                        TextSpan(
                          text: " " "tracking your expenses effortlessly.".tr(),
                          style: AppTextStyle()
                              .regularText()
                              .copyWith(fontSize: 22.sp, color: ColorConstants.whiteColor, fontWeight: FontWeight.w400),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.sp),

                  Text(
                    "Let's make managing your money simple and stress-free!".tr(),
                    style: AppTextStyle().mediumText().copyWith(fontSize: 24.sp, color: ColorConstants.whiteColor),
                  ),

                  const SizedBox(height: 40),

                  CustomTextButtonWidget(
                    text: "Get Started".tr(),
                    bgColor: ColorConstants.whiteColor,
                    textColor: ColorConstants.blue8E0,
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.homePageUI, (route) => false);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
