// Updated AddRecurringIncome.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomSwitchButton.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CommonWidget/CustomCardWidget.dart';
import '../../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../../Components/SelectCategoryBottomSheet/SelectCategoryBottomSheet.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Components/TextField/CustomInputField.dart';
import '../../../../Provider/ExpenseProvider/ExpenseCategoryProvider/ExpenseCategoryProvider.dart';
import '../../../../Services/SettingServices/RecurringIncomeDbHelper/RecurringIncomeDbHelper.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/ColorConstants.dart';

class AddRecurringIncome extends StatefulWidget {
  final bool isEdit;
  final RecurringIncomeModel? income;

  const AddRecurringIncome({super.key, required this.isEdit, this.income});

  @override
  State<AddRecurringIncome> createState() => _AddRecurringIncomeState();
}

class _AddRecurringIncomeState extends State<AddRecurringIncome> {
  TextEditingController amountController = TextEditingController();
  FocusNode amountFocusNode = FocusNode();

  String? selectedDay;
  bool isAutoAdd = false;
  bool isReminder = false;
  List<String> days = List.generate(31, (index) => (index + 1).toString());

  String? selectedCategoryName;
  String? selectedSubcategoryName;
  String? selectedIconPath;

  @override
  void initState() {
    super.initState();
    Provider.of<ExpenseCategoryProvider>(context, listen: false).loadCategories();

    if (widget.isEdit && widget.income != null) {
      selectedDay = widget.income!.day;
      amountController.text = widget.income!.amount;
      final parts = widget.income!.name.split(" / ");
      if (parts.length == 2) {
        selectedCategoryName = parts[0];
        selectedSubcategoryName = parts[1];
      }
      selectedIconPath = widget.income!.icon;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isSaveEnabled = amountController.text.isNotEmpty && selectedDay != null;
    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(
        title: widget.isEdit ? "Edit Recurring Income".tr() : "Add Recurring Income".tr(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomInputField(
                  borderColor: appColor?.whiteColor,
                  label: "Amount".tr(),
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  hintText: "",
                  //isEnable: !widget.isEdit,
                  focusNode: amountFocusNode,
                ),
                SizedBox(height: 6.h),
                Text("Item".tr(), style: AppTextStyle().regularText().copyWith(color: appColor?.grey054)),
                SizedBox(height: 10.h),
                InkWell(
                  onTap: () async {
                    FocusScope.of(context).unfocus();
                    await SelectCategoryBottomSheet().showSelectCategoryBottomSheet(
                      context,
                      "Choose item".tr(),
                      onSelect: (categoryName, subcategoryName, iconPath) {
                        setState(() {
                          selectedCategoryName = categoryName;
                          selectedSubcategoryName = subcategoryName;
                          selectedIconPath = iconPath;
                        });
                      },
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: selectedCategoryName != null && selectedSubcategoryName != null ? 8.h : 14.h,
                    ),
                    decoration: BoxDecoration(
                      //  border: Border.all(color: ColorConstants.greyCF0),
                      borderRadius: BorderRadius.circular(10.r),
                      color: appColor?.cardColor,
                    ),
                    child: Row(
                      children: [
                        if (selectedIconPath != null)
                          Container(
                            padding: EdgeInsets.all(8.sp),
                            decoration: BoxDecoration(shape: BoxShape.circle, color: appColor?.colorAFB),
                            child: SizedBox(
                              height: 20.h,
                              width: 20.w,
                              child: appAssetImage(
                                selectedIconPath!,
                                double.infinity,
                                double.infinity,
                                svgColor: appColor?.grey563,
                              ),
                            ),
                          ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            selectedCategoryName != null && selectedSubcategoryName != null
                                ? "$selectedCategoryName / $selectedSubcategoryName"
                                : "Choose item".tr(),
                            style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded, color: appColor?.grey5DB),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                _buildDropdown(
                  appColor: appColor!,
                  label: "Day".tr(),
                  value: selectedDay,
                  items: days,
                  onChanged: (value) => setState(() => selectedDay = value),
                ),
                SizedBox(height: 16.h),
                _buildSwitch(appColor, "Auto Add".tr(), isAutoAdd, (value) {
                  setState(() => isAutoAdd = value);
                }),
                SizedBox(height: 8.h),
                _buildSwitch(appColor, "Reminder".tr(), isReminder, (value) {
                  setState(() => isReminder = value);
                }),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextButtonWidget(
                        text: widget.isEdit ? "Update".tr() : "Save".tr(),
                        bgColor: (isSaveEnabled ? ColorConstants.blue8E0 : ColorConstants.grey3AF),
                        textColor: appColor.whiteColor,
                        onPressed: () async {
                          if (isSaveEnabled) {
                            if (widget.isEdit && widget.income != null) {
                              final updatedIncome = RecurringIncomeModel(
                                id: widget.income!.id,
                                name: "$selectedCategoryName / $selectedSubcategoryName",
                                icon: selectedIconPath ?? "",
                                day: selectedDay ?? "",
                                amount: amountController.text,
                              );
                              await RecurringIncomeDbHelper().updateIncome(updatedIncome);
                              Navigator.of(context).pop('updated');
                            } else {
                              final newIncome = RecurringIncomeModel(
                                name: "$selectedCategoryName / $selectedSubcategoryName",
                                icon: selectedIconPath ?? "",
                                day: selectedDay ?? "",
                                amount: amountController.text,
                              );
                              await RecurringIncomeDbHelper().insertIncome(newIncome);
                              Navigator.of(context).pop('added');
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                widget.isEdit
                    ? Row(
                        children: [
                          Expanded(
                            child: CustomTextButtonWidget(
                                text: "Delete Recurring Income".tr(),
                                bgColor: ColorConstants.red626,
                                textColor: ColorConstants.whiteColor,
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(
                                        "Delete Recurring Income".tr(),
                                        style: AppTextStyle().regularText(),
                                      ),
                                      content: Text("Are you sure you want to delete the recurring income?".tr()),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(false),
                                          child: Text("Cancel".tr()),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(true),
                                          child: Text("Delete".tr(), style: TextStyle(color: Colors.red)),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (confirm == true) {
                                    await RecurringIncomeDbHelper().deleteIncome(widget.income!.id!);
                                    Navigator.of(context).pop('deleted');

                                    return true;
                                  }
                                },
                                child: Padding(
                                  padding: EdgeInsetsDirectional.only(start: 10.w, top: 3.h),
                                  child: Icon(
                                    Icons.delete_forever_outlined,
                                    color: ColorConstants.whiteColor,
                                  ),
                                )),
                          ),
                        ],
                      )
                    : SizedBox(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required AppColors appColor,
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
        SizedBox(height: 8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: appColor.cardColor,
            // border: Border.all(color: ColorConstants.color5DD.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(8.sp),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: Text(
                "Choose day".tr(),
                style: AppTextStyle().regularText().copyWith(color: appColor.grey085),
              ),
              icon: Icon(
                Icons.keyboard_arrow_down_sharp,
                color: appColor.grey5DB,
              ),
              isExpanded: true,
              items: items.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Text(e, style: AppTextStyle().regularText().copyWith(color: appColor.grey085)),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitch(AppColors appColor, String title, bool value, Function(bool) onChanged,
      {bool disableToggle = false}) {
    return CustomCardWidget(
      elevation: 0,
      radius: 12.r,
      margin: EdgeInsets.zero,
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
          CustomSwitchButton(
            value: value,
            onChange: disableToggle ? (val) {} : onChanged,
          ),
        ],
      ),
    );
  }
}
