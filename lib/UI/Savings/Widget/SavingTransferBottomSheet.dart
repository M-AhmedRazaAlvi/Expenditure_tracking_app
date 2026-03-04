import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../../Services/SetupDatabaseHelper/SavingsDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class SavingTransferBottomSheet {
  void showSavingTransferBottomSheet(
      BuildContext context, List<Map<String, dynamic>> incomeData, VoidCallback reloadIncomeData) {
    TextEditingController amountController = TextEditingController();
    ValueNotifier<String> selectedFromAccount = ValueNotifier("Savings Account".tr());
    ValueNotifier<String> selectedToAccount = ValueNotifier("Personal Account".tr());
    ValueNotifier<String?> selectedSavingsAccount = ValueNotifier(null);
    List<String> savingsAccounts = incomeData.map((item) => item["title"].toString()).toList();
    selectedFromAccount.addListener(() {
      if (selectedFromAccount.value == "Personal Account".tr()) {
        selectedToAccount.value = "Savings Account".tr();
      } else if (selectedFromAccount.value == "Savings Account".tr()) {
        selectedToAccount.value = "Personal Account".tr();
      }
    });

    selectedToAccount.addListener(() {
      if (selectedToAccount.value == "Personal Account".tr()) {
        selectedFromAccount.value = "Savings Account".tr();
      } else if (selectedToAccount.value == "Savings Account".tr()) {
        selectedFromAccount.value = "Personal Account".tr();
      }
    });

    // Custom bottom sheet UI structure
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CloseBottomSheetWidget(title: "Transfer".tr()),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomInputField(
                      label: "Amount".tr(),
                      controller: amountController,
                      hintText: "500",
                      keyboardType: TextInputType.number,
                    ),
                    SizedBox(height: 10.sp),
                    Text("From".tr(), style: AppTextStyle().regularText().copyWith(color: appColor?.grey054)),
                    SizedBox(height: 5.sp),
                    _buildToggleButtons(
                        appColor!, selectedFromAccount, ["Personal Account".tr(), "Savings Account".tr()]),
                    SizedBox(height: 10.sp),
                    ValueListenableBuilder<String>(
                      valueListenable: selectedFromAccount,
                      builder: (context, value, child) {
                        return value == "Savings Account".tr()
                            ? _buildDropdown(appColor, "Savings Account".tr(), selectedSavingsAccount, savingsAccounts)
                            : SizedBox();
                      },
                    ),
                    SizedBox(height: 5.sp),
                    Text("To".tr(), style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
                    SizedBox(height: 5.sp),
                    _buildToggleButtons(appColor, selectedToAccount, ["Personal Account".tr(), "Savings Account".tr()]),
                    SizedBox(height: 10.sp),
                    ValueListenableBuilder<String>(
                      valueListenable: selectedToAccount,
                      builder: (context, value, child) {
                        return value == "Savings Account".tr()
                            ? _buildDropdown(appColor, "Savings Account".tr(), selectedSavingsAccount, savingsAccounts)
                            : SizedBox();
                      },
                    ),
                    SizedBox(height: 15.sp),
                    ValueListenableBuilder<String>(
                      valueListenable: selectedToAccount,
                      builder: (context, toAccount, _) {
                        return ValueListenableBuilder<String?>(
                          valueListenable: selectedSavingsAccount,
                          builder: (context, selectedSavings, _) {
                            if (toAccount == "Personal Account".tr()) {
                              return FutureBuilder<double>(
                                future: Provider.of<SettingUpProvider>(context, listen: false).getCurrentAmount(),
                                builder: (context, snapshot) {
                                  String amountToShow = "0.00";
                                  if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
                                    amountToShow = snapshot.data!.toStringAsFixed(2);
                                  }
                                  return _buildAccountBalance(appColor, toAccount, amountToShow);
                                },
                              );
                            } else if (toAccount == "Savings Account".tr()) {
                              String amountToShow = "0";
                              if (selectedSavings != null) {
                                var matchedSaving = incomeData.firstWhere(
                                  (item) => item["title"] == selectedSavings,
                                );
                                amountToShow = matchedSaving["currentAmount"].toString();
                              }
                              return _buildAccountBalance(appColor, toAccount, amountToShow);
                            } else {
                              return _buildAccountBalance(appColor, toAccount, "0.00");
                            }
                          },
                        );
                      },
                    ),
                    SizedBox(height: 20.sp),
                    CustomTextButtonWidget(
                      text: "Save".tr(),
                      bgColor: ColorConstants.blue8E0,
                      onPressed: () async {
                        String enteredAmount = amountController.text.trim();
                        double amount = double.tryParse(enteredAmount) ?? 0;

                        if (amount <= 0) {
                          showCustomToast("Please enter a valid amount".tr(), ColorConstants.red171);
                          return;
                        }
                        if (selectedToAccount.value == "Savings Account".tr() && selectedSavingsAccount.value == null) {
                          showCustomToast("Please select a savings category".tr(), ColorConstants.red171);
                          return;
                        }
                        double currentPersonalBalance =
                            await Provider.of<SettingUpProvider>(context, listen: false).getCurrentAmount();
                        if (selectedFromAccount.value == "Personal Account".tr()) {
                          if (currentPersonalBalance < amount) {
                            showCustomToast("Insufficient current amount balance".tr(), ColorConstants.red171);
                            return;
                          }
                          double updatedPersonalBalance = currentPersonalBalance - amount;
                          await Provider.of<SettingUpProvider>(context, listen: false)
                              .setCurrentAmount(updatedPersonalBalance);
                          var matchedIncome = incomeData.firstWhere(
                            (item) => item["title"] == selectedSavingsAccount.value,
                          );
                          double currentSavingBalance = double.tryParse(matchedIncome["currentAmount"].toString()) ?? 0;
                          double updatedSavingBalance = currentSavingBalance + amount;
                          await SavingsDatabaseHelper().updateSaving(matchedIncome["id"], {
                            "currentAmount": updatedSavingBalance,
                          });
                          showCustomToast("Transfer Successful!".tr(), ColorConstants.green981);
                          Navigator.pop(context);
                          reloadIncomeData();
                        } else if (selectedFromAccount.value == "Savings Account".tr()) {
                          if (selectedSavingsAccount.value == null) {
                            showCustomToast("Please select a savings category".tr(), ColorConstants.red171);
                            return;
                          }
                          var matchedIncome = incomeData.firstWhere(
                            (item) => item["title"] == selectedSavingsAccount.value,
                          );
                          double currentSavingBalance = double.tryParse(matchedIncome["currentAmount"].toString()) ?? 0;
                          if (currentSavingBalance < amount) {
                            showCustomToast("Insufficient savings balance".tr(), ColorConstants.red171);
                            return;
                          }
                          double updatedSavingBalance = currentSavingBalance - amount;
                          await SavingsDatabaseHelper().updateSaving(matchedIncome["id"], {
                            "currentAmount": updatedSavingBalance,
                          });
                          double updatedPersonalBalance = currentPersonalBalance + amount;
                          await Provider.of<SettingUpProvider>(context, listen: false)
                              .setCurrentAmount(updatedPersonalBalance);
                          showCustomToast("Transfer Successful!".tr(), ColorConstants.green981);
                          Navigator.pop(context);
                          reloadIncomeData();
                        } else {
                          showCustomToast("Invalid transfer".tr(), ColorConstants.red171);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButtons(AppColors appColor, ValueNotifier<String> selectedValue, List<String> options) {
    return ValueListenableBuilder<String>(
      valueListenable: selectedValue,
      builder: (context, value, child) {
        return Row(
          children: options.map((option) {
            bool isSelected = value == option;
            return GestureDetector(
              onTap: () => selectedValue.value = option,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 8.sp),
                margin: EdgeInsetsDirectional.only(end: 10.sp),
                decoration: BoxDecoration(
                    color: isSelected ? ColorConstants.blue8E0 : ColorConstants.transparent,
                    borderRadius: BorderRadius.circular(20.sp),
                    border: Border.all(color: isSelected ? ColorConstants.transparent : appColor.color5DD)),
                child: Text(
                  option,
                  style: AppTextStyle().regularText().copyWith(
                        color: isSelected ? ColorConstants.whiteColor : appColor.grey054,
                      ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDropdown(AppColors appColor, String label, ValueNotifier<String?> selectedValue, List<String> options) {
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
                      color: appColor.cardColor),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(value ?? "Choose savings account".tr(),
                          style: AppTextStyle().regularText().copyWith(color: appColor.grey085)),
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

  Widget _buildAccountBalance(AppColors appColor, String accountName, String balance) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 15.sp),
      decoration: BoxDecoration(
          border: Border.all(color: appColor.grey5DD),
          borderRadius: BorderRadius.circular(8.sp),
          color: appColor.cardColor),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(accountName, style: AppTextStyle().regularText().copyWith(color: appColor.blackColor)),
          Text(balance, style: AppTextStyle().boldText().copyWith(color: appColor.blackColor)),
        ],
      ),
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
