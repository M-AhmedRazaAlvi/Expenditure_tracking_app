import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Components/Button/CustomTextButtonWidget.dart';
import '../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../Components/CustomPaidCardWidget/CustomPaidCardWidget.dart';
import '../../Components/ShowCustomToast/CustomSnackBarWidget.dart';
import '../../Services/SetupDatabaseHelper/LendAndBorrowDatabaseHelper.dart';

class DebtPayoffAmountBottomSheet {
  void showDebtPayoffAmountBottomSheet(
    BuildContext context,
    Function(Map<String, dynamic>) onPay,
    Map<String, dynamic> debt,
  ) {
    TextEditingController amountController = TextEditingController();

    CustomBottomSheet().customBottomSheet(
      context,
      StatefulBuilder(
        builder: (context, setState) {
          return SafeArea(
            child: Container(
              padding: EdgeInsets.all(20.sp),
              decoration: BoxDecoration(
                color: ColorConstants.whiteColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// Header
                  CloseBottomSheetWidget(title: "Debt Payoff Amount".tr()),
                  SizedBox(height: 25.h),
                  CustomPaidCardWidget(
                    name: debt["name"],
                    status: "Repaid so far".tr(),
                    date: _formatDate(debt["due_date"]),
                    paidAmount: debt["installment_amount"],
                    totalAmount: debt["totalAmount"],
                    progressValue: (debt["installment_amount"] / debt["totalAmount"]),
                    showDivider: false,
                  ),

                  /// Input
                  CustomInputField(
                    label: "Payoff Amount".tr(),
                    hintText: "Enter amount".tr(),
                    controller: amountController,
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 15.h),

                  /// Save
                  CustomTextButtonWidget(
                    text: "Save".tr(),
                    bgColor: ColorConstants.blue8E0,
                    onPressed: () async {
                      final entered = double.tryParse(amountController.text);
                      if (entered == null || entered <= 0) return;
                      final updatedDebt = Map<String, dynamic>.from(debt);
                      updatedDebt["installment_amount"] = (debt["installment_amount"] ?? 0) + entered;
                      await LendAndBorrowDatabaseHelper()
                          .updateInstallmentAmount(updatedDebt["id"], updatedDebt["installment_amount"]);
                      await onPay(updatedDebt);
                      CustomSnackBarWidget.showSuccess(
                        context,
                        "Debt successfully paid off! Your balance has been updated.".tr(),
                      );
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "No Date".tr();
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yy').format(date);
    } catch (e) {
      return "Invalid Date".tr();
    }
  }
}
