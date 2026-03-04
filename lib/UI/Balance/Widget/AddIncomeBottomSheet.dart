import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomContainerWidget.dart';
import 'package:expenditure_tracking_app/Components/SelectIncomeCategoryBottomSheet/SelectIncomeCategoryBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomSwitchButton.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Components/ConfirmDialog/ConfirmDialog.dart';
import '../../../Components/TextField/CustomTextFormField.dart';
import '../../../Services/BalanceDatabaseHelper/BalanceDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class AddIncomeBottomSheet {
  void showAddIncomeBottomSheet(BuildContext context, VoidCallback? onSaved, {Map<String, dynamic>? incomeData}) {
    TextEditingController amountController = TextEditingController(text: incomeData?["amount"]?.toString() ?? "");
    TextEditingController notesController = TextEditingController(text: incomeData?["notes"] ?? "");
    ValueNotifier<String?> selectedIncomeCategory = ValueNotifier<String?>(incomeData?["category"]);
    ValueNotifier<DateTime?> selectedDate =
        ValueNotifier<DateTime?>(incomeData?["date"] != null ? DateTime.parse(incomeData!["date"]) : null);
    ValueNotifier<bool> isRecurring = ValueNotifier<bool>(incomeData?["isRecurring"] == 1);
    ValueNotifier<String?> selectedDay = ValueNotifier<String?>(incomeData?["recurringDay"]);
    List<String> daysOfWeek = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];

    Size size = MediaQuery.sizeOf(context);
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          height: size.height * 0.9,
          padding: EdgeInsets.all(15.sp),
          decoration: BoxDecoration(
            color: appColor?.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CloseBottomSheetWidget(title: incomeData != null ? "Edit Income".tr() : "Add Income".tr()),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomInputField(
                          borderColor: appColor?.color5DD,
                          label: "Amount".tr(),
                          controller: amountController,
                          hintText: "Enter amount".tr(),
                          keyboardType: TextInputType.number),
                      Text("Income Category".tr(),
                          style: AppTextStyle().regularText().copyWith(color: appColor?.grey054)),
                      SizedBox(height: 6.h),
                      GestureDetector(
                        onTap: () async {
                          SelectIncomeCategoryBottomSheet().showSelectIncomeCategoryBottomSheet(
                            context,
                            onSelected: (name) {
                              selectedIncomeCategory.value = name;
                            },
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12.sp),
                              border: Border.all(color: appColor!.color5DD),
                              color: appColor.cardColor),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              suffixIcon: Icon(Icons.keyboard_arrow_down_sharp, color: appColor.grey085),
                            ),
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(start: 12.sp, top: 4.sp),
                              child: ValueListenableBuilder<String?>(
                                valueListenable: selectedIncomeCategory,
                                builder: (context, value, _) {
                                  return Text(
                                    value ?? "Choose Income Category".tr(),
                                    style: AppTextStyle().regularText().copyWith(color: appColor.grey085),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                      _buildDatePicker(context, appColor, "Transaction Date".tr(), selectedDate),
                      SizedBox(height: 8.sp),
                      CustomContainerWidget(
                        radius: 8.r,
                        borderColor: appColor.grey5DD,
                        bgColor: appColor.cardColor,
                        child: Column(
                          children: [
                            ValueListenableBuilder<bool>(
                              valueListenable: isRecurring,
                              builder: (context, value, child) {
                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Text(
                                        "Mark this income as recurring to include it automatically in your future records."
                                            .tr(),
                                        style: AppTextStyle()
                                            .regularText()
                                            .copyWith(fontSize: 14.sp, color: appColor.color928),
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
                            ValueListenableBuilder<bool>(
                              valueListenable: isRecurring,
                              builder: (context, value, child) {
                                return value
                                    ? _buildDropdown(
                                        appColor, "Choose Day".tr(), "Choose Day".tr(), selectedDay, daysOfWeek)
                                    : SizedBox();
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10.sp),
                      Text("Notes (Optional)", style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
                      SizedBox(height: 10.sp),
                      CustomTextFormField(
                        controller: notesController,
                        borderColor: appColor.grey5DD,
                        fillColor: appColor.cardColor,
                        borderRadius: 8.sp,
                        maxLines: 4,
                        hintStyle: TextStyle(color: appColor.grey085),
                        cursorColor: appColor.blackColor,
                        contentPadding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 12.h),
                      ),
                      SizedBox(height: 20.sp),
                      ValueListenableBuilder(
                        valueListenable: isRecurring,
                        builder: (context, isOn, child) {
                          return CustomTextButtonWidget(
                            text: incomeData != null ? "Update".tr() : "Save".tr(),
                            bgColor: ColorConstants.blue8E0,
                            onPressed: () async {
                              if (amountController.text.isEmpty ||
                                  selectedIncomeCategory.value == null ||
                                  selectedDate.value == null) {
                                return;
                              }

                              if (incomeData != null) {
                                /// Update existing
                                await BalanceDatabaseHelper().updateIncome(
                                  {
                                    "id": incomeData["id"],
                                    "amount": amountController.text,
                                    "category": selectedIncomeCategory.value,
                                    "date": selectedDate.value.toString(),
                                    "notes": notesController.text,
                                    "isRecurring": isRecurring.value ? 1 : 0,
                                    "recurringDay": selectedDay.value,
                                  },
                                );
                              } else {
                                /// Add new
                                await BalanceDatabaseHelper().insertIncome({
                                  "amount": amountController.text,
                                  "category": selectedIncomeCategory.value,
                                  "date": selectedDate.value.toString(),
                                  "notes": notesController.text,
                                  "isRecurring": isRecurring.value ? 1 : 0,
                                  "recurringDay": selectedDay.value,
                                });
                              }

                              Navigator.pop(context);
                              if (onSaved != null) onSaved();
                            },
                          );
                        },
                      ),
                      if (incomeData != null) ...[
                        SizedBox(height: 10.sp),
                        CustomTextButtonWidget(
                          text: "Delete".tr(),
                          bgColor: ColorConstants.red626,
                          onPressed: () async {
                            Navigator.pop(context);
                            bool? confirmDelete = await ConfirmDialog.show(
                              context,
                              "Delete Income".tr(),
                              "Are you sure you want to delete this income entry? This action cannot be undone.".tr(),
                            );
                            if (confirmDelete == true) {
                              await BalanceDatabaseHelper().deleteIncome(incomeData["id"]);
                              if (onSaved != null) onSaved();
                            }
                          },
                        ),
                      ]
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(
      AppColors appColor, String label, String hint, ValueNotifier<String?> selectedValue, List<String> options) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
          SizedBox(height: 5.sp),
          ValueListenableBuilder<String?>(
            valueListenable: selectedValue,
            builder: (context, value, child) {
              return GestureDetector(
                onTap: () async {
                  String? chosenValue = await _showDropdownDialog(context, options);
                  if (chosenValue != null) selectedValue.value = chosenValue;
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 15.sp),
                  decoration: BoxDecoration(
                    border: Border.all(color: appColor.grey5DD),
                    borderRadius: BorderRadius.circular(8.sp),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(value ?? "$hint", style: AppTextStyle().regularText().copyWith(color: appColor.grey085)),
                      Icon(Icons.keyboard_arrow_down_sharp, color: appColor.grey085),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(
      BuildContext context, AppColors appColor, String label, ValueNotifier<DateTime?> selectedDate) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
          SizedBox(height: 8.sp),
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
                  decoration: BoxDecoration(
                      border: Border.all(color: appColor.grey5DD),
                      borderRadius: BorderRadius.circular(8.sp),
                      color: appColor.cardColor),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        date != null ? "${date.day} / ${date.month} / ${date.year}" : "Choose transaction date".tr(),
                        style: AppTextStyle().regularText().copyWith(color: appColor.grey085),
                      ),
                      Icon(Icons.keyboard_arrow_down_sharp, color: appColor.grey085),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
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

  Future<String?> _showDropdownDialog(BuildContext context, List<String> options) async {
    return await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return ListView(
          children: options.map((option) {
            return ListTile(
              title: Text(option),
              onTap: () => Navigator.pop(context, option),
            );
          }).toList(),
        );
      },
    );
  }
}
