import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../../Provider/ExpenseProvider/ExpenseCategoryProvider/ExpenseCategoryProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import 'PickIconsBottomSheet.dart';

class AddCategoryBottomSheet {
  void showAddCategoryBottomSheet(BuildContext context, bool isEdit, {Map<String, dynamic>? category}) {
    TextEditingController nameController = TextEditingController();
    final provider = Provider.of<ExpenseCategoryProvider>(context, listen: false);

    if (isEdit && category != null) {
      nameController.text = category["title"];
      Provider.of<ExpenseCategoryProvider>(context, listen: false)
          .updateSelectedIcon(category["icon"], provider.selectedIconName);
    }
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.sp) + EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          decoration: BoxDecoration(
            color: appColor?.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Consumer<ExpenseCategoryProvider>(
            builder: (context, provider, _) {
              final name = nameController.text.trim();
              final icon = provider.selectedIcon;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CloseBottomSheetWidget(title: isEdit ? "Edit Category".tr() : "Add Category".tr()),
                  CustomInputField(
                    label: "Category Name".tr(),
                    hintText: "Enter category name".tr(),
                    controller: nameController,
                    isEnable: true,
                  ),
                  SizedBox(height: 10.sp),
                  InkWell(
                    onTap: () {
                      provider.resetIcons();
                      provider.clearSearch();
                      PickIconsBottomSheet().showPickIconsBottomSheet(context, (icon) {
                        provider.updateSelectedIcon(icon, provider.selectedIconName);
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 15.sp, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: appColor?.cardColor,
                        border: Border.all(color: appColor!.grey5DD),
                        borderRadius: BorderRadius.circular(8.sp),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: appColor.colorAFB,
                                ),
                                padding: EdgeInsets.all(10.sp),
                                child: SizedBox(
                                  height: 20.h,
                                  width: 20.w,
                                  child: appAssetImage(
                                      provider.selectedIcon.isEmpty ? AssetsImages.questionIcon : provider.selectedIcon,
                                      double.infinity,
                                      double.infinity,
                                      imageColor: appColor.grey563),
                                ),
                              ),
                              SizedBox(width: 10.sp),
                              Text(
                                provider.selectedIconName.isNotEmpty ? provider.selectedIconName : "Pick an Icon".tr(),
                                style: AppTextStyle().regularText().copyWith(color: appColor.grey937),
                              ),
                            ],
                          ),
                          Icon(Icons.arrow_forward_ios, size: 20, color: appColor.grey5DD),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 15.sp),
                  Row(
                    children: [
                      isEdit
                          ? Expanded(
                              child: CustomTextButtonWidget(
                                text: "Delete".tr(),
                                bgColor: ColorConstants.red626,
                                onPressed: () async {
                                  Navigator.of(context).pop();

                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text("Delete Category".tr()),
                                      content: Text(
                                          "Are you sure you want to delete this category and all its subcategories?"
                                              .tr()),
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
                                    await provider.deleteCategory(category!["id"]);
                                    showCustomToast("Category deleted successfully".tr(), ColorConstants.red171);
                                    return true;
                                  }

                                  Navigator.of(context).pop();
                                },
                              ),
                            )
                          : SizedBox(),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: CustomTextButtonWidget(
                          text: "Save".tr(),
                          bgColor: (name.isEmpty || icon.isEmpty) ? ColorConstants.color5DD : ColorConstants.blue8E0,
                          textColor:
                              (name.isEmpty || icon.isEmpty) ? ColorConstants.grey054 : ColorConstants.whiteColor,
                          onPressed: () async {
                            if (name.isEmpty || icon.isEmpty) return;
                            if (isEdit && category != null) {
                              await provider.updateCategory(category["id"], name, icon);
                              showCustomToast("Category updated successfully".tr(), ColorConstants.green981);
                            } else {
                              await provider.addCategory(name);
                              showCustomToast("Category added successfully".tr(), ColorConstants.green981);
                            }
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
