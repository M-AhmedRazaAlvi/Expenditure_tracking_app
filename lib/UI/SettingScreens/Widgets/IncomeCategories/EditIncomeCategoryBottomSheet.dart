import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Services/SettingServices/IncomeCategoryDatabaseHelper/IncomeCategoryDatabaseHelper.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../Provider/SettingProvider/IncomeCategoryProvider/IncomeCategoryProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Savings/Widget/DeleteSuccessfullyBottomSheet.dart';

class EditIncomeCategoryBottomSheet {
  void showEditIncomeCategoryBottomSheet(
    BuildContext context, {
    required String initialName,
    required int categoryId,
    required Function(String newName) onUpdate,
  }) {
    TextEditingController amountController = TextEditingController(text: initialName);
    final provider = Provider.of<IncomeCategoryProvider>(context, listen: false);

    provider.setChanged(false);
    final appColor = Theme.of(context).extension<AppColors>();
    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(15.sp) +
              EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
          decoration: BoxDecoration(
            color: appColor?.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Consumer<IncomeCategoryProvider>(
            builder: (context, provider, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CloseBottomSheetWidget(title: "Edit Income Category".tr()),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomInputField(
                        label: "Name".tr(),
                        hintText: "House Rent".tr(),
                        controller: amountController,
                        onChange: (value) {
                          provider.setChanged(value.trim() != initialName.trim());
                        },
                      ),
                      SizedBox(height: 10.sp),
                      Container(
                        margin: EdgeInsets.only(bottom: 10.sp),
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.sp),
                          border: Border.all(color: ColorConstants.color5DD),
                        ),
                        child: RadioListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            "Move to new category".tr(),
                            style:
                                AppTextStyle().regularText().copyWith(color: ColorConstants.grey054, fontSize: 14.sp),
                          ),
                          value: "Move to new category".tr(),
                          groupValue: false,
                          activeColor: ColorConstants.blue8E0,
                          controlAffinity: ListTileControlAffinity.trailing,
                          onChanged: (value) {},
                        ),
                      ),
                      SizedBox(height: 10.sp),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextButtonWidget(
                              text: "Delete".tr(),
                              bgColor: ColorConstants.red444,
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text("Delete Category".tr()),
                                    content: Text("Are you sure you want to delete this category?".tr()),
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
                                  await IncomeCategoryDatabaseHelper().deleteCategory(categoryId);
                                  Navigator.of(context).pop();
                                  DeleteSuccessfullyBottomSheet()
                                      .showDeleteSuccessfullyBottomSheet(context, "Category".tr(), true);
                                }
                              },
                            ),
                          ),
                          SizedBox(
                            width: 12.w,
                          ),
                          Expanded(
                            child: CustomTextButtonWidget(
                              text: "Save".tr(),
                              bgColor: provider.isChanged ? ColorConstants.blue8E0 : ColorConstants.color0A2,
                              onPressed: provider.isChanged
                                  ? () {
                                      final newName = amountController.text.trim();
                                      if (newName.isNotEmpty) {
                                        onUpdate(newName);
                                        Navigator.pop(context);
                                      }
                                    }
                                  : () {},
                            ),
                          ),
                        ],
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
