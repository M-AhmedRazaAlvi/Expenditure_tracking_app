import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomSwitchButton.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../../../Components/Text/TextStyle.dart';
import '../../../Components/TextField/CustomInputField.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';

class BorrowBottomSheet {
  void showBorrowBottomSheet(BuildContext context, Function(Map<String, dynamic>) addDebtLoan) {
    TextEditingController titleController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    TextEditingController installmentAmountController = TextEditingController();
    ValueNotifier<String> selectedDay = ValueNotifier<String>("30 Days".tr());
    ValueNotifier<bool> installment = ValueNotifier(false);
    ValueNotifier<bool> isFormValid = ValueNotifier<bool>(false);

    void validateForm() {
      final titleNotEmpty = titleController.text.trim().isNotEmpty;
      final amountNotEmpty = amountController.text.trim().isNotEmpty;
      final installmentEnabled = installment.value;
      final installmentAmountNotEmpty = installmentAmountController.text.trim().isNotEmpty;
      isFormValid.value =
          titleNotEmpty && amountNotEmpty && (!installmentEnabled || (installmentEnabled && installmentAmountNotEmpty));
    }

    titleController.addListener(validateForm);
    amountController.addListener(validateForm);
    installmentAmountController.addListener(validateForm);
    installment.addListener(validateForm);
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
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height - 100,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  CloseBottomSheetWidget(title: "Borrow".tr()),
                  SizedBox(height: 10.sp),

                  // Fields
                  CustomInputField(
                    label: "Title".tr(),
                    controller: titleController,
                    keyboardType: TextInputType.text,
                    isEnable: true,
                  ),
                  CustomInputField(
                    label: "Amount".tr(),
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    isEnable: true,
                  ),
                  SizedBox(height: 15.sp),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: ColorConstants.grey5DD),
                      borderRadius: BorderRadius.circular(12.sp),
                    ),
                    child: ValueListenableBuilder<bool>(
                      valueListenable: installment,
                      builder: (context, isInstallmentEnabled, child) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSwitch(appColor, "Installment".tr(), installment, false),
                            if (isInstallmentEnabled) ...[
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10.sp),
                                child: CustomInputField(
                                  label: "Installment Amount".tr(),
                                  controller: installmentAmountController,
                                  keyboardType: TextInputType.number,
                                  isEnable: true,
                                ),
                              ),
                              SizedBox(height: 5.h),
                              _buildInstallmentDropdown(selectedDay, appColor),
                              SizedBox(height: 10.h),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                child: _buildSwitch(appColor, "Reminder".tr(), ValueNotifier(false), true),
                              ),
                              SizedBox(height: 15.sp),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                child: _buildSwitch(appColor, "Auto Pay".tr(), ValueNotifier(false), true,
                                    subtitle: "It will be credited from Main Account".tr()),
                              ),
                              SizedBox(height: 15.sp),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 15.sp),
                  ValueListenableBuilder<bool>(
                    valueListenable: isFormValid,
                    builder: (context, isValid, child) {
                      return CustomTextButtonWidget(
                        text: "Save".tr(),
                        bgColor: isValid ? ColorConstants.blue8E0 : ColorConstants.color5DD,
                        textColor: isValid ? ColorConstants.whiteColor : ColorConstants.blackColor,
                        onPressed: isValid
                            ? () async {
                                double amount = double.tryParse(amountController.text) ?? 0;
                                double installmentAmount = double.tryParse(installmentAmountController.text) ?? 0;

                                Map<String, dynamic> borrowTransaction = {
                                  'type': 'borrow',
                                  'name': titleController.text,
                                  'amount': amount,
                                  'amountPaid': 0,
                                  'totalAmount': amount,
                                  'due_date': DateTime.now().toIso8601String(),
                                  'installment': installment.value ? 1 : 0,
                                  'installment_amount': installment.value ? installmentAmount : 0,
                                  'selected_day': selectedDay.value,
                                  'reminder': 0,
                                  'auto_transfer': 0,
                                  'currency': 'USD',
                                };

                                addDebtLoan(borrowTransaction);
                                Navigator.pop(context);
                              }
                            : () {},
                      );
                    },
                  ),
                  SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstallmentDropdown(ValueNotifier<String> selectedDay, AppColors? appColor) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Day of Installment".tr(),
            style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
          ),
          Container(
            height: 35,
            margin: EdgeInsets.symmetric(vertical: 5.h),
            padding: EdgeInsets.symmetric(horizontal: 7.w),
            decoration: BoxDecoration(color: appColor?.colorAFB, borderRadius: BorderRadius.circular(4.r)),
            child: ValueListenableBuilder<String>(
              valueListenable: selectedDay,
              builder: (context, value, child) {
                return DropdownButton<String>(
                  value: value,
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.keyboard_arrow_down_sharp, color: appColor?.grey054),
                  underline: SizedBox(),
                  items: ["7 Days".tr(), "15 Days".tr(), "30 Days".tr()].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: AppTextStyle().regularText().copyWith(color: appColor?.grey054)),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    selectedDay.value = newValue!;
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch(AppColors? appColor, String label, ValueNotifier<bool> value, bool border, {String? subtitle}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
      decoration: BoxDecoration(
        border: Border.all(color: border ? ColorConstants.grey5DD : ColorConstants.transparent),
        borderRadius: BorderRadius.circular(12.sp),
      ),
      child: ValueListenableBuilder<bool>(
        valueListenable: value,
        builder: (context, isChecked, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
                  ),
                  CustomSwitchButton(
                    value: isChecked,
                    onChange: (val) => value.value = val,
                  ),
                ],
              ),
              if (subtitle != null) Text(subtitle, style: TextStyle(fontSize: 12.sp, color: appColor?.grey054)),
            ],
          );
        },
      ),
    );
  }
}
