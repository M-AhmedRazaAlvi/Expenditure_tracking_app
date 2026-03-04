import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomSwitchButton.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../../../Components/ConfirmDialog/ConfirmDialog.dart';
import '../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../Components/Text/TextStyle.dart';
import '../../../Components/TextField/CustomInputField.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';

class DebtsBorrowBottomSheet {
  void showDebtsBorrowBottomSheet(BuildContext context, Function(Map<String, dynamic>) addDebtLoan, bool isEdit,
      [Map<String, dynamic>? existingData]) {
    TextEditingController titleController = TextEditingController(text: isEdit ? existingData!['name'] ?? '' : '');
    TextEditingController amountController =
        TextEditingController(text: isEdit ? (existingData?['amount']?.toString() ?? '') : '');
    TextEditingController installmentAmountController =
        TextEditingController(text: isEdit ? (existingData?['installment_amount']?.toString() ?? '') : '');

    ValueNotifier<bool> reminder = ValueNotifier<bool>(isEdit ? (existingData?['reminder'] == 1) : false);
    ValueNotifier<bool> autoTransfer = ValueNotifier<bool>(isEdit ? (existingData?['auto_transfer'] == 1) : false);
    ValueNotifier<String> selectedDay =
        ValueNotifier<String>(isEdit ? (existingData?['selected_day'] ?? '30 Days'.tr()) : '30 Days'.tr());
    ValueNotifier<bool> installment = ValueNotifier(isEdit ? (existingData?['installment'] == 1) : false);
    ValueNotifier<bool> isFormValid = ValueNotifier<bool>(false);
    void validateForm() {
      final titleNotEmpty = titleController.text.trim().isNotEmpty;
      final amountNotEmpty = amountController.text.trim().isNotEmpty;
      final installmentEnabled = installment.value;
      final installmentAmountNotEmpty = installmentAmountController.text.trim().isNotEmpty;

      isFormValid.value = titleNotEmpty && amountNotEmpty && installmentEnabled && installmentAmountNotEmpty;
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
            color: appColor?.colorAFB,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CloseBottomSheetWidget(title: isEdit ? "Edit Borrow".tr() : "Borrow".tr()),
                SizedBox(height: 10.sp),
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
                SizedBox(height: 10.sp),

                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: appColor!.grey5DD),
                    borderRadius: BorderRadius.circular(12.sp),
                  ),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: installment,
                    builder: (context, isInstallmentEnabled, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: isInstallmentEnabled ? EdgeInsets.all(12.0) : EdgeInsets.zero,
                            child: _buildSwitch(appColor, "Installment".tr(), installment, false),
                          ),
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
                            _buildInstallmentDropdown(appColor, selectedDay),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: _buildSwitch(appColor, "Auto Pay".tr(), autoTransfer, true,
                                  subtitle: "It will be credited from Main Account".tr()),
                            ),
                            SizedBox(height: 15.sp),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: _buildSwitch(appColor, "Reminder".tr(), reminder, true),
                            ),
                            SizedBox(height: 15.sp),
                          ],
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: 15.sp),

                // Save/Update button
                ValueListenableBuilder<bool>(
                  valueListenable: isFormValid,
                  builder: (context, isValid, child) {
                    return CustomTextButtonWidget(
                      text: isEdit ? "Update".tr() : "Save".tr(),
                      bgColor: isValid ? ColorConstants.blue8E0 : ColorConstants.color5DD,
                      textColor: isValid ? ColorConstants.whiteColor : ColorConstants.blackColor,
                      onPressed: isValid
                          ? () {
                              double amount = double.tryParse(amountController.text) ?? 0;
                              double installmentAmount = double.tryParse(installmentAmountController.text) ?? 0;

                              Map<String, dynamic> borrowTransaction = {
                                'type': 'borrow',
                                'name': titleController.text.trim(),
                                'amount': amount,
                                'amountPaid': isEdit ? existingData!['amountPaid'] ?? 0 : 0,
                                'totalAmount': amount,
                                'due_date': DateTime.now().toIso8601String(),
                                'installment': installment.value ? 1 : 0,
                                'installment_amount': installment.value ? installmentAmount : 0,
                                'selected_day': selectedDay.value,
                                'reminder': reminder.value ? 1 : 0,
                                'auto_transfer': autoTransfer.value ? 1 : 0,
                                'currency': 'USD',
                                'notes': '',
                                if (isEdit) 'id': existingData?['id'],
                              };
                              isEdit
                                  ? showCustomToast("Borrow updated successfully".tr(), ColorConstants.green981)
                                  : showCustomToast("Borrow save successfully".tr(), ColorConstants.green981);
                              addDebtLoan(borrowTransaction);
                              Navigator.pop(context);
                            }
                          : () {},
                    );
                  },
                ),
                if (isEdit)
                  Padding(
                    padding: EdgeInsets.only(top: 12.sp),
                    child: CustomTextButtonWidget(
                      text: "Delete".tr(),
                      bgColor: Colors.redAccent,
                      textColor: Colors.white,
                      onPressed: () async {
                        bool? confirmDelete = await ConfirmDialog.show(
                          context,
                          "Delete Debt".tr(),
                          "Are you sure you want to delete this Borrow?".tr(),
                        );
                        if (confirmDelete == true) {
                          addDebtLoan({'delete': true, 'id': existingData?['id']});
                          showCustomToast("Borrow deleted successfully".tr(), ColorConstants.red171);
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),

                SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstallmentDropdown(AppColors appColor, ValueNotifier<String> selectedDay) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 10.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Day of Installment".tr(),
            style: AppTextStyle().regularText().copyWith(color: appColor.grey054),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 5.sp),
            padding: EdgeInsets.symmetric(horizontal: 10.sp),
            decoration: BoxDecoration(
              color: appColor.colorAFB,
              borderRadius: BorderRadius.circular(4.sp),
            ),
            child: ValueListenableBuilder<String>(
              valueListenable: selectedDay,
              builder: (context, value, child) {
                return DropdownButton<String>(
                  value: value,
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.keyboard_arrow_down_sharp, color: appColor.grey054),
                  underline: SizedBox(),
                  items: ["7 Days".tr(), "15 Days".tr(), "30 Days".tr()].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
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

  Widget _buildSwitch(AppColors appColor, String label, ValueNotifier<bool> value, bool border, {String? subtitle}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
      decoration: BoxDecoration(
          border: Border.all(color: border ? appColor.grey5DD : ColorConstants.transparent),
          borderRadius: BorderRadius.circular(12.sp),
          color: appColor.cardColor),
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
                    style: AppTextStyle().regularText().copyWith(color: appColor.grey054),
                  ),
                  CustomSwitchButton(
                    value: isChecked,
                    onChange: (val) => value.value = val,
                  ),
                ],
              ),
              if (subtitle != null) Text(subtitle, style: TextStyle(fontSize: 12.sp, color: appColor.grey054)),
            ],
          );
        },
      ),
    );
  }
}
