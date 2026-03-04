import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Provider/SettingUpProvider/SettingUpProvider.dart';
import 'package:expenditure_tracking_app/Utils/Constant/RouteConstant.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../Components/Text/TextStyle.dart';
import '../../Utils/Constant/ColorConstants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  checkAppStatus() async {
    Future.delayed(const Duration(milliseconds: 3000), () async {
      final settingProvider = Provider.of<SettingUpProvider>(context, listen: false);
      await settingProvider.loadInitialBalance();
      print("Balance loaded: ${settingProvider.amountController.text}");
      if (settingProvider.amountController.text.isNotEmpty) {
        Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.homePageUI, (route) => false);
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.setupWizardScreen, (route) => false);
      }
    });
  }

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkAppStatus();
    });

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: ColorConstants.blue8E0,
      body: Container(
        height: size.height,
        width: size.width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            stops: [0.005, 1.0],
            colors: [ColorConstants.blue8E0, ColorConstants.blue8E0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _controller.value * 2 * 3.1416,
                      child: child,
                    );
                  },
                  child: CircularProgressIndicator(
                    strokeWidth: 30.0,
                    value: 0.3,
                    backgroundColor: ColorConstants.whiteColor,
                    color: ColorConstants.green83E,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(30.0),
                child: Text(
                  textAlign: TextAlign.center,
                  "Managing your money made simple".tr(),
                  style: AppTextStyle()
                      .regularText()
                      .copyWith(fontWeight: FontWeight.w500, color: ColorConstants.whiteColor, fontSize: 20.sp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
