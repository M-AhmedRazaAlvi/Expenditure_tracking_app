import 'package:expenditure_tracking_app/UI/AppStartUp/SplashScreen.dart';
import 'package:expenditure_tracking_app/UI/DebtsScreens/DebtsScreen.dart';
import 'package:expenditure_tracking_app/UI/HomePage/HomePage.dart';
import 'package:expenditure_tracking_app/Utils/Constant/RouteConstant.dart';
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';

import '../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../UI/AnalyticsDashboard/AnalyticScreens/CustomAnalytics/CustomSummaryDetails.dart';
import '../UI/AnalyticsDashboard/BottomNavBar/BottomNavBar.dart';
import '../UI/Balance/BalanceScreen.dart';
import '../UI/Budgets/TotalBudgetScreen/TotalBudgetScreen.dart';
import '../UI/Savings/SavingsScreen.dart';
import '../UI/SetUpScreens/SetUpCompleteScreen.dart';
import '../UI/SetUpScreens/SetUpWizardScreen.dart';
import '../UI/SettingScreens/SettingScreen.dart';
import '../UI/SettingScreens/Widgets/DailyReminderScreen.dart';
import '../UI/SettingScreens/Widgets/ExpenseCatoegoryScreen/ExpenseCategoryScreen.dart';
import '../UI/SettingScreens/Widgets/IncomeCategories/IncomeCategories.dart';
import '../UI/SettingScreens/Widgets/MonthlyCommitments/MonthlyCommitments.dart';
import '../UI/SettingScreens/Widgets/NumberFormatting/NumberFormattingScreen.dart';
import '../UI/SettingScreens/Widgets/TipsScreen/TipsScreen.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    const animationDuration = Duration(microseconds: 300);
    final routeArgs = settings.arguments;
    switch (settings.name) {
      case RouteConstant.initialRoute:
        return PageTransition(child: const SplashScreen(), type: PageTransitionType.fade, duration: animationDuration);
      case RouteConstant.setupWizardScreen:
        return PageTransition(
            child: SetupWizardScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.setupCompleteScreen:
        return PageTransition(
            child: const SetupCompleteScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.homePageUI:
        return PageTransition(child: HomePage(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.appBottomNavBarUI:
        return PageTransition(
            child: ChangeNotifierProvider(create: (_) => AddExpenseProvider(), child: AppBottomNavBar()),
            type: PageTransitionType.leftToRight,
            duration: animationDuration);

      case RouteConstant.balanceScreen:
        return PageTransition(
            child: BalanceScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.customSummaryDetails:
        return PageTransition(
            child: CustomSummaryDetails(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.savingsScreen:
        return PageTransition(
            child: SavingsScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.debtsScreen:
        return PageTransition(child: DebtsScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.settingScreen:
        return PageTransition(
            child: SettingScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.dailyReminderScreen:
        return PageTransition(
            child: DailyReminderScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.incomeCategories:
        return PageTransition(
            child: IncomeCategories(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.monthlyIncome:
        return PageTransition(
            child: MonthlyCommitments(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.tipsScreen:
        return PageTransition(child: TipsScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.numberFormattingScreen:
        return PageTransition(
            child: NumberFormattingScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.expenseCategoryScreen:
        return PageTransition(
            child: ExpenseCategoryScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      case RouteConstant.totalBudgetScreen:
        return PageTransition(
            child: TotalBudgetScreen(), type: PageTransitionType.leftToRight, duration: animationDuration);
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Error"),
        ),
        body: const Center(
          child: Text("Error"),
        ),
      );
    });
  }
}
