import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Model/ExpenseModel/AddExpenseModel.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../Components/ConfirmDialog/ConfirmDialog.dart';
import '../../Components/SelectCategoryBottomSheet/SelectCategoryBottomSheet.dart';
import '../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../Components/Text/TextStyle.dart';
import '../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../Utils/Constant/AppColors/AppColors.dart';

class AddExpenseBottomSheet {
  void showAddExpenseBottomSheet(BuildContext context, bool isEdit, {AddExpenseModel? expenseToEdit}) {
    TextEditingController amountController = TextEditingController(
      text: isEdit && expenseToEdit != null ? expenseToEdit.amount.toString() : '',
    );

    // ValueNotifier<DateTime?> dueDate =
    //     ValueNotifier<DateTime?>(isEdit && expenseToEdit != null ? expenseToEdit.date : null);
    ValueNotifier<String?> selectedCategoryName = ValueNotifier<String?>(
        isEdit && expenseToEdit != null ? "${expenseToEdit.category} / ${expenseToEdit.subcategory}" : null);
    String? iconPath = isEdit && expenseToEdit != null ? expenseToEdit.iconPath : null;

    Future<void> _pickDate(BuildContext context, ValueNotifier<DateTime?> dateNotifier) async {
      DateTime? picked = await showDatePicker(
        context: context,
        initialDate: dateNotifier.value ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (picked != null) {
        dateNotifier.value = picked;
      }
    }

    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.sp),
          decoration: BoxDecoration(
            color: appColor?.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CloseBottomSheetWidget(title: isEdit ? "Edit Expense".tr() : "Add Expense".tr()),
              SizedBox(height: 10.h),

              // Amount
              CustomInputField(
                label: "Amount".tr(),
                controller: amountController,
                hintText: "Enter Amount".tr(),
                keyboardType: TextInputType.number,
              ),

              SizedBox(height: 10.h),

              // Date Picker
              // ValueListenableBuilder<DateTime?>(
              //   valueListenable: dueDate,
              //   builder: (context, date, child) {
              //     return _buildDatePickerField("Date".tr(), date, () => _pickDate(context, dueDate), appColor);
              //   },
              // ),
              Text("Category".tr(), style: AppTextStyle().regularText().copyWith(color: appColor?.grey054)),
              SizedBox(height: 6.h),
              GestureDetector(
                onTap: () {
                  SelectCategoryBottomSheet().showSelectCategoryBottomSheet(
                    context,
                    "Category".tr(),
                    onSelect: (String categoryName, String subcategoryName, String selectedIconPath) {
                      selectedCategoryName.value = "$categoryName / $subcategoryName";
                      iconPath = selectedIconPath;
                    },
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: appColor?.cardColor,
                    borderRadius: BorderRadius.circular(8.sp),
                    border: Border.all(color: appColor!.grey5DD),
                  ),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      suffixIcon: Icon(Icons.keyboard_arrow_down_sharp),
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(start: 12.sp, top: 4.sp),
                      child: ValueListenableBuilder<String?>(
                        valueListenable: selectedCategoryName,
                        builder: (context, value, _) {
                          return Text(
                            value ?? "Choose Category".tr(),
                            style: AppTextStyle().regularText().copyWith(color: appColor.grey054),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Action Buttons
              Row(
                children: [
                  if (isEdit)
                    Expanded(
                      child: CustomTextButtonWidget(
                        text: "Delete".tr(),
                        bgColor: ColorConstants.red626,
                        onPressed: () async {
                          if (expenseToEdit != null) {
                            bool? confirmDelete = await ConfirmDialog.show(
                              context,
                              "Delete Expense".tr(),
                              "Are you sure you want to delete this expense?".tr(),
                            );

                            if (confirmDelete == true) {
                              await Provider.of<AddExpenseProvider>(context, listen: false)
                                  .deleteExpense(expenseToEdit.id!);
                              Navigator.pop(context);
                            }
                          }
                        },
                      ),
                    ),
                  if (isEdit) SizedBox(width: 10.w),
                  Expanded(
                    child: CustomTextButtonWidget(
                      text: "Save".tr(),
                      bgColor: ColorConstants.blue8E0,
                      onPressed: () async {
                        try {
                          if (amountController.text.trim().isEmpty ||
                              selectedCategoryName.value == null ||
                              iconPath == null) {
                            showCustomToast("Please fill all fields.".tr(), ColorConstants.red171);
                            return;
                          }
                          var categoryParts = selectedCategoryName.value!.split(' / ');
                          String category = categoryParts[0];
                          String subcategory = categoryParts[1];
                          DateTime currentDate = DateTime.now(); // 👈 Set today's date

                          AddExpenseModel newExpense = AddExpenseModel(
                            id: isEdit && expenseToEdit != null
                                ? expenseToEdit.id
                                : DateTime.now().millisecondsSinceEpoch,
                            category: category,
                            subcategory: subcategory,
                            iconPath: iconPath!,
                            amount: double.tryParse(amountController.text) ?? 0,
                            date: currentDate,
                          );

                          if (isEdit) {
                            await Provider.of<AddExpenseProvider>(context, listen: false).updateExpense(newExpense);
                          } else {
                            await Provider.of<AddExpenseProvider>(context, listen: false).addExpense(newExpense);
                          }

                          Navigator.pop(context);
                        } catch (e) {
                          showCustomToast("Something went wrong:".tr(), ColorConstants.red171);
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

// Widget _buildDatePickerField(String label, DateTime? date, VoidCallback onTap, AppColors? appColor) {
//   return Padding(
//     padding: EdgeInsets.symmetric(vertical: 8.sp),
//     child: GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 12.h),
//         decoration: BoxDecoration(
//           color: appColor?.cardColor,
//           border: Border.all(color: appColor!.grey5DD),
//           borderRadius: BorderRadius.circular(8.sp),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
//             Text(
//               date != null ? "${date.day} / ${date.month} / ${date.year}" : "Select date".tr(),
//               style: AppTextStyle().regularText().copyWith(color: appColor.grey054),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }
}
