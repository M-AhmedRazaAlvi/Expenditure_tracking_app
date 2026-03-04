import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Provider/AppBottomNavProvider/AppBottomNavProvider.dart';
import 'package:expenditure_tracking_app/Provider/ExpenseProvider/ExpenseProvider.dart';
import 'package:expenditure_tracking_app/Provider/LoanManagementProvider/LoanManagementProvider.dart';
import 'package:expenditure_tracking_app/Routes/Routes.dart';
import 'package:expenditure_tracking_app/Utils/Constant/KeysConstant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import 'Provider/AddAccountProvider/AddAccountProvider.dart';
import 'Provider/AddAccountProvider/BalanceTabBarProvider.dart';
import 'Provider/AddAccountProvider/SelectedColorProvider.dart';
import 'Provider/AddAccountProvider/SelectedIndexProvider.dart';
import 'Provider/AddExpenseProvider/AddExpenseProvider.dart';
import 'Provider/AppExitProvider/AppExitProvider.dart';
import 'Provider/ExpenseProvider/ExpenseCategoryProvider/ExpenseCategoryProvider.dart';
import 'Provider/ExpenseProvider/SelectedAccountsProvider.dart';
import 'Provider/SelectedPeriodProvider/SelectedPeriodProvider.dart';
import 'Provider/SettingProvider/IncomeCategoryProvider/IncomeCategoryProvider.dart';
import 'Provider/SettingUpProvider/IncomeProvider/IncomeProvider.dart';
import 'Provider/SettingUpProvider/SettingUpProvider.dart';
import 'Provider/ThemeProvider/ThemeProvider.dart';
import 'Utils/Constant/RouteConstant.dart';
import 'Utils/Themes/DarkTheme.dart';
import 'Utils/Themes/LightTheme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, child) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider<AppBottomNavProvider>(create: (context) => AppBottomNavProvider()),
              ChangeNotifierProvider<ExpenseProvider>(create: (context) => ExpenseProvider()),
              ChangeNotifierProvider<LoanManagementProvider>(create: (context) => LoanManagementProvider()),
              ChangeNotifierProvider<SelectedAccountsProvider>(create: (context) => SelectedAccountsProvider()),
              ChangeNotifierProvider<SelectedPeriodProvider>(create: (context) => SelectedPeriodProvider()),
              ChangeNotifierProvider<AddAccountProvider>(create: (context) => AddAccountProvider()),
              ChangeNotifierProvider<BalanceTabProvider>(create: (context) => BalanceTabProvider()),
              ChangeNotifierProvider<SelectedIndexProvider>(create: (context) => SelectedIndexProvider()),
              ChangeNotifierProvider<SelectedTypeIndexProvider>(create: (context) => SelectedTypeIndexProvider()),
              ChangeNotifierProvider<SelectedColorProvider>(create: (context) => SelectedColorProvider()),
              ChangeNotifierProvider<SettingUpProvider>(create: (context) => SettingUpProvider()),
              ChangeNotifierProvider<ExpenseCategoryProvider>(create: (context) => ExpenseCategoryProvider()),
              ChangeNotifierProvider<IncomeCategoryProvider>(create: (context) => IncomeCategoryProvider()),
              // ChangeNotifierProvider<AddExpenseProvider>(create: (context) => AddExpenseProvider()),
              ChangeNotifierProvider(create: (_) => AddExpenseProvider()),
              ChangeNotifierProvider(create: (_) => IncomeProvider()),
              ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
              ChangeNotifierProvider<AppExitProvider>(create: (_) => AppExitProvider()),
            ],
            child: Consumer<ThemeProvider>(
              builder: (context, themeProvider, child) {
                return MaterialApp(
                  title: KeysConstant.appName,
                  debugShowCheckedModeBanner: false,
                  theme: lightTheme,
                  darkTheme: darkTheme,
                  themeMode: themeProvider.themeMode,
                  initialRoute: RouteConstant.initialRoute,
                  onGenerateRoute: RouteGenerator.generateRoute,
                  localizationsDelegates: context.localizationDelegates,
                  supportedLocales: context.supportedLocales,
                  locale: context.locale,
                );
              },
            ),
          );
        });
  }
}
