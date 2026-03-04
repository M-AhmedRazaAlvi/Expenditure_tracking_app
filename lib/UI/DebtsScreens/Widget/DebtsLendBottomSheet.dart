import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/Button/CustomSwitchButton.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Components/ConfirmDialog/ConfirmDialog.dart';
import '../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../Components/TextField/CustomInputField.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class DebtsLendBottomSheet {
  void showDebtsLendBottomSheet(BuildContext context, Function(Map<String, dynamic>) onAddOrUpdateDebtLoan, bool isEdit,
      [Map<String, dynamic>? debt]) {
    final TextEditingController owesNameController = TextEditingController(text: isEdit ? debt!["name"] ?? "" : "");
    final TextEditingController amountController =
        TextEditingController(text: isEdit ? debt!["amount"].toString() ?? "" : "");
    final TextEditingController installmentAmountController =
        TextEditingController(text: isEdit ? debt!["installment_amount"].toString() ?? "" : "");

    final ValueNotifier<DateTime?> dueDate = ValueNotifier<DateTime?>(
      isEdit && debt?["due_date"] != null ? DateTime.tryParse(debt!["due_date"]) ?? DateTime.now() : DateTime.now(),
    );
    final ValueNotifier<bool> reminder = ValueNotifier<bool>(isEdit ? (debt?["reminder"] == 1) : false);
    final ValueNotifier<bool> autoTransfer = ValueNotifier<bool>(isEdit ? (debt?["auto_transfer"] == 1) : false);
    final ValueNotifier<bool> installment = ValueNotifier<bool>(isEdit ? (debt?["installment"] == 1) : false);
    final ValueNotifier<String> selectedDay =
        ValueNotifier<String>(isEdit ? (debt?["selected_day"] ?? "30 Days".tr) : "30 Days".tr());
    final ValueNotifier<bool> isFormValid = ValueNotifier<bool>(false);

    void validateForm() {
      final nameNotEmpty = owesNameController.text.trim().isNotEmpty;
      final amountNotEmpty = amountController.text.trim().isNotEmpty;
      final installmentAmountNotEmpty = installmentAmountController.text.trim().isNotEmpty;
      final isInstallmentEnabled = installment.value;

      isFormValid.value = (!isInstallmentEnabled && nameNotEmpty && amountNotEmpty) ||
          (isInstallmentEnabled && nameNotEmpty && amountNotEmpty && installmentAmountNotEmpty);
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
          padding: EdgeInsets.all(15.sp),
          color: appColor?.colorAFB,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                CloseBottomSheetWidget(
                  title: isEdit ? "Edit Lend".tr() : "Add Lend".tr(),
                ),
                SizedBox(height: 10.sp),

                // Fields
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

                ValueListenableBuilder<bool>(
                  valueListenable: installment,
                  builder: (context, isInstallmentEnabled, child) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSwitch(appColor!, "Installment".tr(), installment),
                        if (isInstallmentEnabled) ...[
                          CustomInputField(
                            label: "Installment Amount".tr(),
                            controller: installmentAmountController,
                            keyboardType: TextInputType.number,
                            isEnable: true,
                          ),
                          SizedBox(height: 10.sp),
                          _buildInstallmentDropdown(appColor, selectedDay),
                          SizedBox(height: 15.sp),
                          _buildSwitch(appColor, "Reminder".tr(), reminder),
                          SizedBox(height: 15.sp),
                          _buildSwitch(appColor, "Auto Transfer To Balance".tr(), autoTransfer),
                        ],
                      ],
                    );
                  },
                ),
                SizedBox(height: 20.sp),

                // Save Button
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

                              Map<String, dynamic> transaction = {
                                'type': 'lend',
                                'name': owesNameController.text.trim(),
                                'amount': amount,
                                'amountPaid': isEdit ? debt!["amountPaid"] ?? 0 : 0,
                                'totalAmount': amount,
                                'due_date': dueDate.value?.toIso8601String(),
                                'installment': installment.value ? 1 : 0,
                                'installment_amount': installmentAmount,
                                'selected_day': selectedDay.value,
                                'reminder': reminder.value ? 1 : 0,
                                'auto_transfer': autoTransfer.value ? 1 : 0,
                                'currency': 'USD',
                                'notes': '',
                              };

                              if (isEdit && debt?['id'] != null) {
                                transaction['id'] = debt!['id'];
                              }
                              isEdit
                                  ? showCustomToast("Lend updated successfully".tr(), ColorConstants.green981)
                                  : showCustomToast("Lend save successfully".tr(), ColorConstants.green981);
                              onAddOrUpdateDebtLoan(transaction);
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
                          "Delete Lend".tr(),
                          "Are you sure you want to delete this Lend?".tr(),
                        );
                        if (confirmDelete == true) {
                          onAddOrUpdateDebtLoan({'id': debt?['id'], 'delete': true});
                          showCustomToast("Lend deleted successfully".tr(), ColorConstants.red171);
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstallmentDropdown(AppColors appColor, ValueNotifier<String> selectedDay) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
      decoration: BoxDecoration(
          border: Border.all(color: appColor.grey5DD),
          borderRadius: BorderRadius.circular(12.sp),
          color: appColor.cardColor),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Day of Installment".tr(), style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
          ValueListenableBuilder<String>(
            valueListenable: selectedDay,
            builder: (context, value, child) {
              return DropdownButton<String>(
                value: value,
                items: ["7 Days".tr(), "15 Days".tr(), "30 Days".tr()].map((e) {
                  return DropdownMenuItem<String>(
                    value: e,
                    child: Text(
                      e,
                      style: AppTextStyle().regularText().copyWith(color: appColor.grey054),
                    ),
                  );
                }).toList(),
                onChanged: (newValue) => selectedDay.value = newValue!,
                underline: SizedBox(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSwitch(AppColors appColor, String label, ValueNotifier<bool> valueNotifier) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 5.sp),
      decoration: BoxDecoration(
          border: Border.all(color: appColor.grey5DD),
          borderRadius: BorderRadius.circular(12.sp),
          color: appColor.cardColor),
      child: ValueListenableBuilder<bool>(
        valueListenable: valueNotifier,
        builder: (context, value, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
              CustomSwitchButton(
                value: value,
                onChange: (newValue) => valueNotifier.value = newValue,
              ),
            ],
          );
        },
      ),
    );
  }
}
