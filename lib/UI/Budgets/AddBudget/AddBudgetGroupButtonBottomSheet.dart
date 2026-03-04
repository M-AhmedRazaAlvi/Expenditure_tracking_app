import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import 'AddBudgetBottomSheet.dart';
import 'AddGroupBottomSheet.dart';

class AddBudgetGroupButtonBottomSheet {
  void showAddBudgetGroupButtonBottomSheet(BuildContext context, VoidCallback onBudgetSaved) {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 12.h),
            decoration: BoxDecoration(
              color: appColor?.colorAFB,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(vertical: 10.h),
                  width: 50.w,
                  height: 4.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: appColor?.grey5DB),
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    AddBudgetBottomSheet()
                        .showAddBudgetBottomSheet(context, addExpenseProvider.expenses, onBudgetSaved, false);
                  },
                  child: Container(
                    padding: EdgeInsets.all(12.sp),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.sp),
                      border: Border.all(color: appColor!.greyCF0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Add Budget",
                          style: AppTextStyle().regularText().copyWith(color: appColor.grey937, fontSize: 14.sp),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: appColor.greyCF0,
                          size: 20.sp,
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pop();
                    AddGroupBottomSheet().showAddGroupBottomSheet(context);
                  },
                  child: Container(
                    padding: EdgeInsets.all(12.sp),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.sp),
                      border: Border.all(color: appColor.greyCF0),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Add Group",
                          style: AppTextStyle().regularText().copyWith(color: appColor.grey937, fontSize: 14.sp),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          color: appColor.greyCF0,
                          size: 20.sp,
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 40.h,
                ),
              ],
            )),
      ),
    );
  }
}
