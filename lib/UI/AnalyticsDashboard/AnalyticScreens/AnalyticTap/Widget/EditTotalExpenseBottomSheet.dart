import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';

class EditTotalExpenseBottomSheet {
  void showEditTotalExpenseBottomSheet(BuildContext context, Map<String, dynamic> expenseItem) {
    TextEditingController amountController = TextEditingController(text: expenseItem["amount"].toString());
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String && value.isNotEmpty) {
        try {
          return DateTime.parse(value);
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    ValueNotifier<DateTime?> dueDate = ValueNotifier<DateTime?>(
      parseDate(expenseItem["date"]),
    );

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

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.sp) + EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          decoration: BoxDecoration(
            color: ColorConstants.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CloseBottomSheetWidget(title: (expenseItem["category"] ?? "Expense").toString()),
              CustomInputField(
                label: "Amount".tr(),
                hintText: "50",
                keyboardType: TextInputType.number,
                controller: amountController,
                isEnable: true,
              ),
              SizedBox(height: 10.sp),
              ValueListenableBuilder<DateTime?>(
                valueListenable: dueDate,
                builder: (context, date, child) {
                  return _buildDatePickerField("Date".tr(), date, () => _pickDate(context, dueDate));
                },
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: CustomTextButtonWidget(
                      text: "Delete".tr(),
                      bgColor: ColorConstants.red626,
                      onPressed: () async {
                        final provider = Provider.of<AddExpenseProvider>(context, listen: false);
                        await provider.deleteExpenseById(expenseItem['id']);
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: CustomTextButtonWidget(
                      text: "Save".tr(),
                      bgColor: ColorConstants.blue8E0,
                      textColor: ColorConstants.whiteColor,
                      onPressed: () async {
                        final provider = Provider.of<AddExpenseProvider>(context, listen: false);
                        await provider.updateExpenseById(expenseItem['id'], {
                          ...expenseItem,
                          "amount": double.tryParse(amountController.text) ?? 0.0,
                          "date": dueDate.value?.toIso8601String(),
                        });
                        provider.loadExpenses();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerField(String label, DateTime? date, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.sp),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 12.h),
          decoration: BoxDecoration(
            border: Border.all(color: ColorConstants.grey5DD),
            borderRadius: BorderRadius.circular(12.sp),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyle().regularText().copyWith(color: ColorConstants.grey054)),
              Text(
                date != null ? "${date.day} / ${date.month} / ${date.year}" : "Select date".tr(),
                style: AppTextStyle().regularText().copyWith(color: ColorConstants.grey054),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
