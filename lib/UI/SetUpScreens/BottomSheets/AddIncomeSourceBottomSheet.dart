import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomSwitchButton.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Services/SetupDatabaseHelper/IncomeDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class AddIncomeSourceBottomSheet {
  void showAddIncomeSourceBottomSheet(BuildContext context, Function(Map<String, dynamic>) onIncomeAdded) {
    TextEditingController nameController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    ValueNotifier<DateTime?> selectedDate = ValueNotifier<DateTime?>(null);
    ValueNotifier<bool> isRecurring = ValueNotifier<bool>(false);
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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Header with Close Button
                CloseBottomSheetWidget(title: "Add Income Source".tr()),
                SizedBox(height: 10.sp),
                CustomInputField(
                  label: "Name".tr(),
                  hintText: "House Rent".tr(),
                  controller: nameController,
                  isEnable: true,
                ),
                CustomInputField(
                  label: "Amount".tr(),
                  hintText: "500",
                  controller: amountController,
                  isEnable: true,
                  keyboardType: TextInputType.number,
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: isRecurring,
                  builder: (context, value, child) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "Mark this income as recurring to include it automatically in your future records.".tr(),
                            style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: appColor?.color928),
                          ),
                        ),
                        CustomSwitchButton(
                          value: value,
                          onChange: (bool newValue) {
                            isRecurring.value = newValue;
                          },
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 10.sp),

                Text(
                  "Date".tr(),
                  style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
                ),
                ValueListenableBuilder<DateTime?>(
                  valueListenable: selectedDate,
                  builder: (context, date, child) {
                    return GestureDetector(
                      onTap: () async {
                        DateTime? picked = await _selectDate(context);
                        if (picked != null) selectedDate.value = picked;
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 15.sp),
                        margin: EdgeInsets.symmetric(vertical: 10.sp),
                        decoration: BoxDecoration(
                          color: appColor?.cardColor,
                          border: Border.all(color: appColor!.grey5DD),
                          borderRadius: BorderRadius.circular(8.sp),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              date != null ? "${date.day} / ${date.month} / ${date.year}" : "Choose date".tr(),
                              style: AppTextStyle().regularText().copyWith(
                                    color: appColor?.grey085,
                                  ),
                            ),
                            Icon(Icons.keyboard_arrow_down_sharp, color: appColor?.grey085),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                /// Recurring Income Switch

                SizedBox(height: 20.sp),
                ValueListenableBuilder<bool>(
                  valueListenable: isRecurring,
                  builder: (context, isOn, child) {
                    return CustomTextButtonWidget(
                        text: "Save".tr(),
                        bgColor: isOn ? ColorConstants.blue8E0 : ColorConstants.grey3AF,
                        onPressed: () async {
                          if (nameController.text.isNotEmpty &&
                              amountController.text.isNotEmpty &&
                              selectedDate.value != null) {
                            Map<String, dynamic> newIncome = {
                              "title": nameController.text,
                              "date":
                                  "${selectedDate.value!.day}/${selectedDate.value!.month}/${selectedDate.value!.year}",
                              "amount": double.parse(amountController.text),
                            };
                            await IncomeDatabaseHelper().addIncomeSource(newIncome);
                            onIncomeAdded(newIncome);
                            Navigator.pop(context);
                          }
                        });
                  },
                ),
                SizedBox(height: 20.sp),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<DateTime?> _selectDate(BuildContext context) async {
    return await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
  }
}
