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
import '../../../Utils/Constant/AppColors/AppColors.dart';

class AddGoalBottomSheet {
  void showAddGoalBottomSheet(
    BuildContext context,
    Function(Map<String, dynamic>) onSavingAdded,
  ) {
    final nameController = TextEditingController();
    final finalAmountController = TextEditingController();
    final amountSavedController = TextEditingController();

    final selectedDate = ValueNotifier<DateTime?>(null);
    final isDeadlineEnabled = ValueNotifier<bool>(false);
    final isFormValid = ValueNotifier<bool>(false);

    void _validateForm() {
      final nameValid = nameController.text.trim().isNotEmpty;
      final finalAmountValid = double.tryParse(finalAmountController.text.trim()) != null;
      final amountSavedValid = double.tryParse(amountSavedController.text.trim()) != null;
      final deadlineValid = isDeadlineEnabled.value || selectedDate.value != null;

      isFormValid.value = nameValid && finalAmountValid && amountSavedValid && deadlineValid;
    }

    Future<void> _selectDate(BuildContext context) async {
      final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime.now(),
        lastDate: DateTime(2100),
      );
      if (picked != null) {
        selectedDate.value = picked;
      }
    }

    nameController.addListener(_validateForm);
    finalAmountController.addListener(_validateForm);
    amountSavedController.addListener(_validateForm);
    selectedDate.addListener(_validateForm);
    isDeadlineEnabled.addListener(_validateForm);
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
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Header
                  CloseBottomSheetWidget(title: "Add Goal".tr()),
                  SizedBox(height: 10.sp),

                  /// Input Fields
                  CustomInputField(label: "Name".tr(), hintText: "Enter Name".tr(), controller: nameController),
                  CustomInputField(
                    label: "Final Amount".tr(),
                    hintText: "Enter Amount".tr(),
                    controller: finalAmountController,
                    keyboardType: TextInputType.number,
                  ),
                  CustomInputField(
                    label: "Amount Saved".tr(),
                    hintText: "Enter Save Amount".tr(),
                    controller: amountSavedController,
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 10.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.sp),
                      border: Border.all(color: ColorConstants.grey5DD),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Deadline".tr(), style: AppTextStyle().regularText().copyWith(color: appColor?.grey054)),
                        Row(
                          children: [
                            ValueListenableBuilder<DateTime?>(
                              valueListenable: selectedDate,
                              builder: (context, date, child) {
                                return GestureDetector(
                                  onTap: () {
                                    if (isDeadlineEnabled.value) {
                                      _selectDate(context).then((_) => _validateForm());
                                    }
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 5.sp, vertical: 8.sp),
                                    child: Text(
                                      date != null ? "${date.day}/${date.month}/${date.year}" : "Select Date".tr(),
                                      style: AppTextStyle().regularText().copyWith(
                                            color: isDeadlineEnabled.value && date == null
                                                ? Colors.red
                                                : appColor?.grey054,
                                          ),
                                    ),
                                  ),
                                );
                              },
                            ),
                            SizedBox(width: 10.sp),
                            ValueListenableBuilder<bool>(
                              valueListenable: isDeadlineEnabled,
                              builder: (context, enabled, _) {
                                return CustomSwitchButton(
                                  value: enabled,
                                  onChange: (val) {
                                    isDeadlineEnabled.value = val;
                                    if (!val) selectedDate.value = null;
                                    if (val) _selectDate(context).then((_) => _validateForm());
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20.sp),
                  ValueListenableBuilder<bool>(
                    valueListenable: isFormValid,
                    builder: (context, isEnabled, child) {
                      return CustomTextButtonWidget(
                        text: "Save".tr(),
                        bgColor: isEnabled ? ColorConstants.blue8E0 : ColorConstants.grey5DD,
                        textColor: isEnabled ? ColorConstants.whiteColor : ColorConstants.hintColor,
                        onPressed: isEnabled
                            ? () {
                                final goalData = {
                                  "title": nameController.text.trim(),
                                  "currentAmount": double.tryParse(amountSavedController.text.trim()) ?? 0.0,
                                  "goalAmount": double.tryParse(finalAmountController.text.trim()) ?? 0.0,
                                  "startDate": DateTime.now().toIso8601String(),
                                  "endDate": selectedDate.value?.toIso8601String() ?? "",
                                };
                                onSavingAdded(goalData);
                                Navigator.pop(context);
                              }
                            : () {},
                      );
                    },
                  ),
                  SizedBox(height: 20.sp),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
