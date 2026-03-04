import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../../Services/SettingServices/AddCategoryDataBaseHelper/AddCategoryDatabaseHelper.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';

class AddSubCategoryBottomSheet {
  Future<String?> showAddSubCategoryBottomSheet(BuildContext context, int categoryId, bool isEdit,
      {Map<String, dynamic>? subcategory, bool returnNew = false}) async {
    TextEditingController nameController = TextEditingController();
    ValueNotifier<String> selectedSpendingStyle =
        ValueNotifier<String>(subcategory != null ? subcategory["status"] : "Essential".tr());

    if (isEdit && subcategory != null) {
      nameController.text = subcategory["name"];
    }
    final appColor = Theme.of(context).extension<AppColors>();
    return await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return SafeArea(
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(15.sp) + EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            decoration: BoxDecoration(
              color: appColor?.cardColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CloseBottomSheetWidget(title: isEdit ? "Edit Sub-Category".tr() : "Add Sub-Category".tr()),
                CustomInputField(
                  label: "Sub-Category Name".tr(),
                  hintText: "",
                  controller: nameController,
                  isEnable: true,
                ),
                SizedBox(height: 5.sp),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: Text(
                    "Spending Style".tr(),
                    style: AppTextStyle().mediumText().copyWith(color: appColor?.color91A),
                  ),
                ),
                SizedBox(height: 5.sp),
                ValueListenableBuilder<String>(
                  valueListenable: selectedSpendingStyle,
                  builder: (context, selected, child) {
                    return Row(
                      children: [
                        _tabButton("Essential".tr(), selected, selectedSpendingStyle),
                        SizedBox(width: 12.w),
                        _tabButton("Luxury".tr(), selected, selectedSpendingStyle),
                        SizedBox(width: 12.w),
                        _tabButton("None".tr(), selected, selectedSpendingStyle),
                      ],
                    );
                  },
                ),
                SizedBox(height: 15.sp),
                Row(
                  children: [
                    if (isEdit)
                      Expanded(
                        child: CustomTextButtonWidget(
                          text: "Delete".tr(),
                          bgColor: ColorConstants.red626,
                          onPressed: () async {
                            Navigator.of(context).pop();
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text("Delete Category".tr()),
                                content: Text("Are you sure you want to delete this sub category?".tr()),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.of(context).pop(false), child: Text("Cancel".tr())),
                                  TextButton(
                                      onPressed: () => Navigator.of(context).pop(true),
                                      child: Text("Delete".tr(), style: TextStyle(color: Colors.red))),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              await AddCategoryDatabaseHelper.deleteSubcategory(subcategory?["id"]);
                              showCustomToast("Subcategory deleted".tr(), ColorConstants.red171);
                            }
                          },
                        ),
                      ),
                    if (isEdit) SizedBox(width: 10.w),
                    Expanded(
                      child: CustomTextButtonWidget(
                        text: isEdit ? "Save Changes".tr() : "Add".tr(),
                        bgColor: ColorConstants.blue8E0,
                        onPressed: () async {
                          final name = nameController.text.trim();
                          final style = selectedSpendingStyle.value;
                          if (name.isEmpty) return;
                          if (isEdit && subcategory != null) {
                            await AddCategoryDatabaseHelper.updateSubcategory(subcategory["id"], name, style);
                            showCustomToast("Subcategory updated successfully".tr(), ColorConstants.green981);
                          } else {
                            await AddCategoryDatabaseHelper.insertSubcategory(categoryId, name, style);
                            showCustomToast("Subcategory added successfully".tr(), ColorConstants.green981);
                            Navigator.of(context).pop(returnNew ? name : null);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tabButton(String label, String selected, ValueNotifier<String> selectedNotifier) {
    return GestureDetector(
      onTap: () {
        selectedNotifier.value = label;
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 20.sp),
        decoration: BoxDecoration(
          color: selected == label ? ColorConstants.blue8E0 : ColorConstants.whiteColor,
          borderRadius: BorderRadius.circular(30.sp),
          border: Border.all(color: ColorConstants.grey7EB),
        ),
        child: Text(
          label,
          style: AppTextStyle().regularText().copyWith(
                color: selected == label ? Colors.white : ColorConstants.grey054,
              ),
        ),
      ),
    );
  }
}
