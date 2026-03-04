import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Services/BalanceDatabaseHelper/BalanceDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/BudgetGroupDataBaseHelper/BudgetGroupDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/BudgetGroupDataBaseHelper/BudgetItemDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/ExpenseDatabaseHelper/AddExpenseDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SelectCategoryDatabaseHelper/SelectCategoryDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SettingServices/AddCategoryDataBaseHelper/AddCategoryDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SettingServices/IncomeCategoryDatabaseHelper/IncomeCategoryDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SetupDatabaseHelper/FundDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SetupDatabaseHelper/IncomeDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SetupDatabaseHelper/LendAndBorrowDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SetupDatabaseHelper/SavingsDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Services/SharePreferencesService/SharePreferenceService.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../Components/TextField/CustomTextFormField.dart';
import '../../../../Utils/Constant/AssetImages.dart';
import '../../../../Utils/Constant/RouteConstant.dart';

class ClearDataBottomSheet {
  void showClearDataBottomSheet(BuildContext rootContext) {
    TextEditingController confirmController = TextEditingController();
    ValueNotifier<bool> isButtonEnabled = ValueNotifier<bool>(false);

    CustomBottomSheet().customBottomSheet(
      rootContext,
      StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(15.sp),
              decoration: BoxDecoration(
                color: ColorConstants.whiteColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Header with Close Button
                  CloseBottomSheetWidget(title: "Clear All Data".tr()),

                  /// Warning Message
                  SizedBox(height: 8.h),
                  Text(
                    "Are you sure you want to delete all data?\nThis action cannot be undone, and all your records will be permanently erased."
                        .tr(),
                    style: AppTextStyle().lightText().copyWith(color: ColorConstants.grey563),
                  ),
                  SizedBox(height: 15.h),
                  Text(
                    "To confirm type “ Delete “".tr(),
                    style: AppTextStyle().regularText().copyWith(color: ColorConstants.grey054),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextFormField(
                          controller: confirmController,
                          inputType: TextInputType.text,
                          borderColor: ColorConstants.grey5DD,
                          fillColor: ColorConstants.whiteColor,
                          borderRadius: 8.sp,
                          hintStyle: TextStyle(color: ColorConstants.grey085),
                          cursorColor: ColorConstants.blackColor,
                          contentPadding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 12.h),
                          onChange: (value) {
                            setState(() {
                              isButtonEnabled.value = value.trim() == "Delete";
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: ValueListenableBuilder<bool>(
                          valueListenable: isButtonEnabled,
                          builder: (context, isEnabled, child) {
                            return CustomTextButtonWidget(
                              text: "Delete".tr(),
                              bgColor: isEnabled ? ColorConstants.red626 : ColorConstants.color5DD,
                              textColor: isEnabled ? ColorConstants.whiteColor : ColorConstants.blackColor,
                              onPressed: isEnabled
                                  ? () async {
                                      Navigator.pop(context);
                                      await _clearAllAppData();
                                      Future.delayed(Duration(milliseconds: 200), () {
                                        _allDataClear(rootContext);
                                      });
                                    }
                                  : () {},
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _clearAllAppData() async {
    await IncomeDatabaseHelper().deleteAllIncomeSources();
    await SavingsDatabaseHelper().deleteAllSavings();
    await LendAndBorrowDatabaseHelper().deleteAllTransactions();
    final expenseDb = await AddExpenseDatabaseHelper().database;
    await expenseDb.delete('add_expenses');
    await BudgetItemDatabaseHelper().deleteAllItems();
    final catDb = await AddCategoryDatabaseHelper.getDb();
    await catDb.delete('categories');
    await catDb.delete('subcategories');
    final incomeCatDb = await IncomeCategoryDatabaseHelper().db;
    await incomeCatDb.delete('categories');
    final selectCatDb = await SelectCategoryDatabaseHelper().database;
    await selectCatDb.delete('categories');
    final balanceDb = await BalanceDatabaseHelper().database;
    await balanceDb.delete('income');
    final budgetGroupDb = await BudgetGroupDatabaseHelper().database;
    await budgetGroupDb.delete('groups');
    await FundDatabaseHelper().clearFund();
    await SharedPreferencesService().clearLocalData();
  }

  Widget _allDataClear(BuildContext rootContext) {
    return CustomBottomSheet().customBottomSheet(
      rootContext,
      StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(15.sp),
              decoration: BoxDecoration(
                color: ColorConstants.whiteColor,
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
                        icon: Icon(Icons.close, color: ColorConstants.color0A2),
                        onPressed: () => Navigator.pop(context), // Close Success Bottom Sheet
                      ),
                    ],
                  ),
                  Container(
                    height: 300.h,
                    width: 300.w,
                    child: appAssetImage(
                      AssetsImages.deleteSuccessfully,
                      double.infinity,
                      double.infinity,
                    ),
                  ),
                  Text(
                    "Data Cleared\nSuccessfully".tr(),
                    textAlign: TextAlign.center,
                    style: AppTextStyle().boldText().copyWith(fontSize: 30.sp),
                  ),
                  SizedBox(height: 10.sp),
                  Text(
                    "All records have been deleted. You can\nstart fresh and add new data.".tr(),
                    textAlign: TextAlign.center,
                    style: AppTextStyle().lightText().copyWith(color: ColorConstants.grey563),
                  ),
                  SizedBox(height: 20.sp),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextButtonWidget(
                            text: "Done".tr(),
                            bgColor: ColorConstants.blue8E0,
                            onPressed: () {
                              Navigator.of(context).pop();
                              Navigator.of(context)
                                  .pushNamedAndRemoveUntil(RouteConstant.setupWizardScreen, (route) => false);
                            }),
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
