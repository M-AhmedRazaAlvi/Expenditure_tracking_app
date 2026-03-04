import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomSwitchButton.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Components/TextField/CustomInputField.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class LendBottomSheet {
  void showLendBottomSheet(BuildContext context, Function(Map<String, dynamic>) onAddDebtLoan) {
    TextEditingController owesNameController = TextEditingController();
    TextEditingController amountController = TextEditingController();
    TextEditingController installmentAmountController = TextEditingController();

    ValueNotifier<bool> reminder = ValueNotifier<bool>(false);
    ValueNotifier<bool> autoTransfer = ValueNotifier<bool>(false);
    ValueNotifier<bool> installment = ValueNotifier<bool>(false);
    ValueNotifier<String> selectedDay = ValueNotifier<String>("30 Days".tr());
    ValueNotifier<bool> isFormValid = ValueNotifier<bool>(false);
    void validateForm() {
      final nameNotEmpty = owesNameController.text.trim().isNotEmpty;
      final amountNotEmpty = amountController.text.trim().isNotEmpty;
      final isInstallmentEnabled = installment.value;
      final installmentAmountNotEmpty = installmentAmountController.text.trim().isNotEmpty;
      isFormValid.value = nameNotEmpty &&
          amountNotEmpty &&
          (!isInstallmentEnabled || (isInstallmentEnabled && installmentAmountNotEmpty));
    }

    owesNameController.addListener(validateForm);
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
              maxHeight: MediaQuery.of(context).size.height - 100, // 100 px from top
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CloseBottomSheetWidget(title: "Lend".tr()),
                  SizedBox(height: 10.sp),
                  CustomInputField(
                    label: "Who Owes me".tr(),
                    controller: owesNameController,
                    keyboardType: TextInputType.text,
                    isEnable: true,
                  ),
                  CustomInputField(
                    label: "Amount".tr(),
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    isEnable: true,
                  ),
                  SizedBox(height: 10.sp),
                  // ValueListenableBuilder<bool>(
                  //   valueListenable: installment,
                  //   builder: (context, isInstallmentEnabled, child) {
                  //     return CustomCardWidget(
                  //       bgColor: appColor?.cardColor,
                  //       elevation: isInstallmentEnabled ? 3 : 0,
                  //       margin: EdgeInsets.zero,
                  //       radius: 12,
                  //       padding: isInstallmentEnabled
                  //           ? EdgeInsets.symmetric(vertical: 12.sp, horizontal: 15.sp)
                  //           : EdgeInsets.zero,
                  //       child: Column(
                  //         crossAxisAlignment: CrossAxisAlignment.start,
                  //         mainAxisSize: MainAxisSize.min,
                  //         children: [
                  //           _buildSwitch("Installment".tr(), installment, false, appColor),
                  //           if (isInstallmentEnabled) ...[
                  //             SizedBox(height: 5.sp),
                  //             CustomInputField(
                  //               label: "Installment Amount".tr(),
                  //               controller: installmentAmountController,
                  //               keyboardType: TextInputType.number,
                  //               isEnable: true,
                  //             ),
                  //             SizedBox(height: 10.sp),
                  //             _buildInstallmentDropdown(selectedDay, appColor),
                  //             SizedBox(height: 10.sp),
                  //             _buildSwitch("Reminder".tr(), reminder, false, appColor),
                  //             SizedBox(height: 15.sp),
                  //             _buildSwitch("Auto Pay".tr(), autoTransfer, true, appColor),
                  //           ],
                  //         ],
                  //       ),
                  //     );
                  //   },
                  // ),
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
                  SizedBox(height: 20.sp),
                  ValueListenableBuilder<bool>(
                    valueListenable: isFormValid,
                    builder: (context, isValid, child) {
                      return CustomTextButtonWidget(
                        text: "Save".tr(),
                        bgColor: isValid ? ColorConstants.blue8E0 : ColorConstants.color5DD,
                        textColor: isValid ? ColorConstants.whiteColor : ColorConstants.blackColor,
                        onPressed: isValid
                            ? () {
                                double amount = double.tryParse(amountController.text) ?? 0;
                                double installmentAmount = double.tryParse(installmentAmountController.text) ?? 0;

                                Map<String, dynamic> transaction = {
                                  'type': 'lend',
                                  'name': owesNameController.text.trim(),
                                  'amount': amount,
                                  'amountPaid': 0,
                                  'totalAmount': amount,
                                  'due_date': DateTime.now().toIso8601String(),
                                  'installment': installment.value ? 1 : 0,
                                  'installment_amount': installmentAmount,
                                  'selected_day': selectedDay.value,
                                  'reminder': reminder.value ? 1 : 0,
                                  'auto_transfer': autoTransfer.value ? 1 : 0,
                                  'currency': 'USD',
                                  'notes': ''
                                };
                                onAddDebtLoan(transaction);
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
                  icon: Icon(Icons.keyboard_arrow_down_sharp, color: appColor?.grey054),
                  underline: SizedBox(),
                  items: ["7 Days".tr(), "15 Days".tr(), "30 Days".tr()].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value,
                          style: AppTextStyle().regularText().copyWith(color: appColor?.grey563, fontSize: 14)),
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
