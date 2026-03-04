import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomContainerWidget.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/UI/Savings/Widget/DeleteSavingGoalBottomSheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomSwitchButton.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CircularIndicator/CustomProgressIndicator.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../../../Components/CommonWidget/SelectDataWidget.dart';
import '../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../Components/Text/TextStyle.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';

class SavingAddGoalBottomSheet {
  void showSavingAddGoalBottomSheet(
      BuildContext context, bool isEdit, Function(Map<String, dynamic>, {bool isEdit}) onSavingSaved,
      {Map<String, dynamic>? existingSaving}) {
    final TextEditingController nameController = TextEditingController(text: existingSaving?['title'] ?? '');
    final TextEditingController openingBalanceController =
        TextEditingController(text: existingSaving?['currentAmount']?.toString() ?? '');
    final TextEditingController goalAmountController =
        TextEditingController(text: existingSaving?['goalAmount']?.toString() ?? '');
    final TextEditingController installmentAmountController =
        TextEditingController(text: existingSaving?['installmentAmount']?.toString() ?? '');
    final ValueNotifier<bool> installmentEnabled = ValueNotifier<bool>((existingSaving?['installmentAmount'] ?? 0) > 0);

    final ValueNotifier<String> selectedDay = ValueNotifier<String>(existingSaving?['installmentDay'] ?? 'Choose day');

    final ValueNotifier<bool> reminder = ValueNotifier<bool>((existingSaving?['reminder'] ?? 0) == 1);

    final ValueNotifier<bool> autoTransfer = ValueNotifier<bool>((existingSaving?['autoTransfer'] ?? 0) == 1);

    final ValueNotifier<bool> isDeadlineEnabled = ValueNotifier<bool>((existingSaving?['hasDeadline'] ?? 0) == 1);

    DateTime? selectedDate = (existingSaving?['endDate'] != null && existingSaving?['endDate'] != "")
        ? DateTime.tryParse(existingSaving?['endDate'])
        : null;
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Bar
                CloseBottomSheetWidget(title: isEdit ? "Edit Goal".tr() : "Add Goal".tr()),
                SizedBox(height: 10.sp),

                // Basic Inputs
                CustomInputField(
                  label: "Name".tr(),
                  controller: nameController,
                  hintText: "Enter goal name".tr(),
                ),
                CustomInputField(
                  label: "Opening Balance".tr(),
                  controller: openingBalanceController,
                  hintText: "Enter balance".tr(),
                  keyboardType: TextInputType.number,
                ),
                CustomInputField(
                  label: "Goal Amount".tr(),
                  controller: goalAmountController,
                  hintText: "Leave Blank if no target".tr(),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 10.sp),

                // Deadline Section
                SelectDataWidget(
                  initialIsEnabled: isDeadlineEnabled.value,
                  initialSelectedDate: selectedDate,
                  onDeadlineChanged: (bool isEnabled, DateTime? date) {
                    isDeadlineEnabled.value = isEnabled;
                    selectedDate = date;
                  },
                ),
                SizedBox(height: 10.sp),

                // Installment Section
                _buildSwitch(
                  appColor!,
                  "Installments".tr(),
                  installmentEnabled,
                  true,
                  subtitle: "It will be credited from Main Account".tr(),
                  visibleChild: ValueListenableBuilder<bool>(
                    valueListenable: installmentEnabled,
                    builder: (context, isChecked, child) {
                      return isChecked
                          ? Column(
                              children: [
                                CustomInputField(
                                  label: "Installment Amount".tr(),
                                  controller: installmentAmountController,
                                  hintText: "",
                                  keyboardType: TextInputType.number,
                                ),
                                _buildDropdown(appColor, "Choose Day".tr(), selectedDay),
                                _buildReminder(appColor, "Reminder".tr(), reminder, false),
                                SizedBox(height: 15.sp),
                                _buildReminder(appColor, "Auto Pay".tr(), autoTransfer, true),
                                SizedBox(height: 8.sp),
                              ],
                            )
                          : SizedBox.shrink();
                    },
                  ),
                ),

                SizedBox(height: 15.sp),

                // Monthly Installment Preview (only if Goal Amount and Deadline set)
                ValueListenableBuilder<bool>(
                  valueListenable: isDeadlineEnabled,
                  builder: (context, isEnabled, _) {
                    final goalText = goalAmountController.text.trim();
                    if (!isEnabled || goalText.isEmpty) return SizedBox.shrink();

                    final double openingBalance = double.tryParse(openingBalanceController.text.trim()) ?? 0;
                    final double goalAmount = double.tryParse(goalText) ?? 0;

                    if (goalAmount <= 0) return SizedBox.shrink();

                    double monthlyInstallment = 0;
                    int remainingMonths = 0;

                    if (selectedDate != null) {
                      remainingMonths = ((selectedDate!.difference(DateTime.now()).inDays) / 30).ceil();
                      if (remainingMonths > 0) {
                        monthlyInstallment = (goalAmount - openingBalance) / remainingMonths;
                      }
                    }

                    final progress = (openingBalance / goalAmount).clamp(0.0, 1.0);

                    return CustomContainerWidget(
                      padding: EdgeInsets.all(12.sp),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Monthly Installment".tr(),
                            style: AppTextStyle().regularText().copyWith(color: appColor.grey054),
                          ),
                          SizedBox(height: 12.sp),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                openingBalance.toStringAsFixed(0),
                                style: AppTextStyle().regularText().copyWith(color: appColor.grey151),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8.sp),
                                  child: CustomProgressIndicator(
                                    padding: EdgeInsets.zero,
                                    value: progress,
                                    valueColor: ColorConstants.green83E,
                                    bgColor: ColorConstants.greyCF0,
                                  ),
                                ),
                              ),
                              Text(
                                goalAmount.toStringAsFixed(0),
                                style: AppTextStyle().regularText().copyWith(color: appColor.grey151),
                              ),
                            ],
                          ),
                          SizedBox(height: 8.sp),
                          if (selectedDate != null)
                            RichText(
                              text: TextSpan(
                                style: AppTextStyle().lightText().copyWith(
                                      color: appColor.grey151,
                                      fontSize: 12.sp,
                                    ),
                                children: [
                                  TextSpan(text: "Target may complete earlier. Expected time: ".tr()),
                                  TextSpan(text: DateFormat('dd MMM yyyy').format(selectedDate!)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),

                SizedBox(height: 15.sp),

                // Save Button
                CustomTextButtonWidget(
                  text: "Save".tr(),
                  bgColor: ColorConstants.blue8E0,
                  onPressed: () {
                    _saveGoal(
                      context: context,
                      isEdit: isEdit,
                      existingSaving: existingSaving,
                      nameController: nameController,
                      openingBalanceController: openingBalanceController,
                      goalAmountController: goalAmountController,
                      installmentEnabled: installmentEnabled,
                      installmentAmountController: installmentAmountController,
                      selectedDay: selectedDay,
                      reminder: reminder,
                      autoTransfer: autoTransfer,
                      isDeadlineEnabled: isDeadlineEnabled,
                      selectedDate: selectedDate,
                      onSavingSaved: onSavingSaved,
                    );
                  },
                ),
                SizedBox(height: 10.sp),

                isEdit
                    ? CustomTextButtonWidget(
                        text: "Delete".tr(),
                        bgColor: ColorConstants.red626,
                        onPressed: () {
                          DeleteSavingGoalBottomSheet().showDeleteSavingGoalBottomSheet(context, existingSaving?['id']);
                          // Navigator.of(context).pop();
                        },
                      )
                    : SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveGoal({
    required BuildContext context,
    required bool isEdit,
    required Map<String, dynamic>? existingSaving,
    required TextEditingController nameController,
    required TextEditingController openingBalanceController,
    required TextEditingController goalAmountController,
    required ValueNotifier<bool> installmentEnabled,
    required TextEditingController installmentAmountController,
    required ValueNotifier<String> selectedDay,
    required ValueNotifier<bool> reminder,
    required ValueNotifier<bool> autoTransfer,
    required ValueNotifier<bool> isDeadlineEnabled,
    required DateTime? selectedDate,
    required Function(Map<String, dynamic>, {bool isEdit}) onSavingSaved,
  }) {
    if (nameController.text.trim().isEmpty) {
      showCustomToast("Name is required".tr(), ColorConstants.red171);
      return;
    }

    double? openingBalance = double.tryParse(openingBalanceController.text);
    if (openingBalance == null) {
      showCustomToast("Invalid opening balance".tr(), ColorConstants.red171);
      return;
    }

    double? goalAmount = double.tryParse(goalAmountController.text);
    if (goalAmountController.text.trim().isNotEmpty && goalAmount == null) {
      showCustomToast("Invalid goal amount".tr(), ColorConstants.red171);
      return;
    }

    double? installmentAmount = installmentEnabled.value ? double.tryParse(installmentAmountController.text) : 0.0;
    if (installmentEnabled.value && (installmentAmount == null || installmentAmount <= 0)) {
      showCustomToast("Please enter a valid installment amount".tr(), ColorConstants.red171);
      return;
    }

    final savingData = {
      "id": existingSaving?["id"],
      "title": nameController.text.trim(),
      "currentAmount": openingBalance,
      "goalAmount": goalAmount ?? 0.0,
      "startDate": existingSaving?["startDate"] ?? DateTime.now().toIso8601String(),
      "endDate": selectedDate?.toIso8601String() ?? "",
      "installmentAmount": installmentAmount ?? 0.0,
      "installmentDay": installmentEnabled.value && selectedDay.value != "Choose day".tr() ? selectedDay.value : "",
      "reminder": reminder.value ? 1 : 0,
      "autoTransfer": autoTransfer.value ? 1 : 0,
      "hasDeadline": isDeadlineEnabled.value ? 1 : 0,
    };

    onSavingSaved(savingData, isEdit: isEdit);

    showCustomToast(
        isEdit ? "Goal updated successfully".tr() : "Goal added successfully".tr(), ColorConstants.green981);
    Navigator.of(context).pop();
  }

  Widget _buildDropdown(AppColors appColor, String label, ValueNotifier<String> valueNotifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
        SizedBox(height: 10.h),
        ValueListenableBuilder<String>(
          valueListenable: valueNotifier,
          builder: (context, value, child) {
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 2.h),
              decoration: BoxDecoration(
                  border: Border.all(color: appColor.grey5DD),
                  borderRadius: BorderRadius.circular(8.sp),
                  color: appColor.cardColor),
              child: DropdownButton<String>(
                isExpanded: true,
                value: value == "Choose day".tr() ? null : value,
                icon: Icon(Icons.keyboard_arrow_down_sharp, color: appColor.grey2B3),
                underline: SizedBox(),
                items: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
                    .map((day) => DropdownMenuItem<String>(
                          value: day,
                          child: Text(
                            day,
                            style: AppTextStyle().regularText().copyWith(color: appColor.grey085),
                          ),
                        ))
                    .toList()
                  ..insert(
                    0,
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(
                        "Choose day".tr(),
                        style: AppTextStyle().regularText().copyWith(color: appColor.grey085),
                      ),
                    ),
                  ),
                // Insert the placeholder as the first item
                onChanged: (newValue) {
                  if (newValue != null) {
                    valueNotifier.value = newValue;
                  }
                },
              ),
            );
          },
        ),
        SizedBox(height: 10.h),
      ],
    );
  }

  Widget _buildSwitch(AppColors appColor, String label, ValueNotifier<bool> value, bool border,
      {String? subtitle, Widget? visibleChild}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.sp, vertical: 4.sp),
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
                  Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
                  CustomSwitchButton(
                    value: isChecked,
                    onChange: (val) => value.value = val,
                  ),
                ],
              ),
              if (subtitle != null)
                Text(subtitle, style: AppTextStyle().lightText().copyWith(color: appColor.grey054, fontSize: 12.sp)),
              SizedBox(
                child: visibleChild,
              )
            ],
          );
        },
      ),
    );
  }

  Widget _buildReminder(AppColors appColor, String label, ValueNotifier<bool> switchValue, bool auto) {
    return ValueListenableBuilder<bool>(
      valueListenable: switchValue,
      builder: (context, value, child) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 15.sp),
          decoration: BoxDecoration(
              border: Border.all(color: appColor.grey5DD),
              borderRadius: BorderRadius.circular(12.sp),
              color: appColor.cardColor),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
                  CustomSwitchButton(
                    value: value,
                    onChange: (bool newValue) {
                      switchValue.value = newValue;
                    },
                  ),
                ],
              ),
              auto
                  ? Padding(
                      padding: EdgeInsets.only(bottom: 8.sp),
                      child: Text("It will be Credit from Main Account".tr(),
                          style: AppTextStyle().lightText().copyWith(color: appColor.grey054, fontSize: 12.sp)),
                    )
                  : SizedBox.shrink()
            ],
          ),
        );
      },
    );
  }
}
