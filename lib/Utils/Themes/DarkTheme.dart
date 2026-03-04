import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Constant/AppColors/DarkAppColors.dart';
import '../Constant/ColorConstants.dart';

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: ColorConstants.grey151,
  primaryColor: ColorConstants.blue8E0,
  extensions: [darkAppColors],
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.black,
    elevation: 0,
    scrolledUnderElevation: 0,
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 18),
    systemOverlayStyle: SystemUiOverlayStyle.light,
  ),
  bottomAppBarTheme: BottomAppBarThemeData(color: ColorConstants.grey151),
);
