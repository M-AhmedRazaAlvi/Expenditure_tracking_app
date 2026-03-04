import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../Services/BudgetGroupDataBaseHelper/BudgetItemDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../AddBudget/AddBudgetBottomSheet.dart';

class BudgetEditDeleteButtonBottomSheet {
  void showBudgetEditDeleteButtonBottomSheet(BuildContext context, VoidCallback onBudgetSaved, int itemId) {
    final addExpenseProvider = Provider.of<AddExpenseProvider>(context, listen: false);
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      Container(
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
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: ColorConstants.grey5DB),
            ),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      Navigator.of(context).pop();
                      final item = await BudgetItemDatabaseHelper().getItemById(itemId);
                      if (item != null) {
                        AddBudgetBottomSheet().showAddBudgetBottomSheet(
                          context,
                          addExpenseProvider.expenses,
                          onBudgetSaved,
                          true,
                          itemToEdit: item,
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Item not found for editing.")),
                        );
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(12.sp),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.sp),
                        border: Border.all(color: ColorConstants.greyCF0),
                      ),
                      child: Text(
                        "Edit",
                        style: AppTextStyle().regularText().copyWith(color: appColor?.grey937, fontSize: 14.sp),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 10.h,
            ),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final confirmDelete = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Confirm Delete"),
                          content: const Text("Are you sure you want to delete this budget item?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text("Delete", style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirmDelete == true) {
                        await BudgetItemDatabaseHelper().deleteItem(itemId);
                        Navigator.of(context).pop();
                        showCustomToast("budget item deleted successfully", ColorConstants.red171);
                        onBudgetSaved();
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(12.sp),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.sp),
                        border: Border.all(color: ColorConstants.greyCF0),
                      ),
                      child: Text(
                        "Delete",
                        style: AppTextStyle().regularText().copyWith(color: ColorConstants.red444, fontSize: 14.sp),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 40.h,
            ),
          ],
        ),
      ),
    );
  }
}
