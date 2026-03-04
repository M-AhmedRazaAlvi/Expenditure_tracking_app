import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Constant/AppColors/LightAppColors.dart';
import '../Constant/ColorConstants.dart';

final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: ColorConstants.whiteColor,
  primaryColor: ColorConstants.blue8E0,
  extensions: [lightAppColors],
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
    // 👈 FIX
    iconTheme: IconThemeData(color: Colors.black),
    titleTextStyle: TextStyle(color: Colors.black, fontSize: 18),
    systemOverlayStyle: SystemUiOverlayStyle.dark,
  ),
  bottomAppBarTheme: BottomAppBarThemeData(color: ColorConstants.whiteColor),
);
