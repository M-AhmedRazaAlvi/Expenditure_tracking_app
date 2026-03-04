import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import '../../UI/SettingScreens/Widgets/ExpenseCatoegoryScreen/AddSubCategoryBottomSheet.dart';
import '../Button/CustomTextButtonWidget.dart';
import '../CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../Text/TextStyle.dart';

class selectSubCategoryBottomSheet {
  void showSelectSubCategoryBottomSheet(
    BuildContext context,
    String categoryName,
    List<String> subCategories,
    String iconPath,
    int categoryId,
    Function(String categoryName, String subcategoryName, String iconPath) onSelect,
  ) {
    String selectedSubcategory = "";
    List<String> localSubCategories = List.from(subCategories); // Local mutable list
    final appColor = Theme.of(context).extension<AppColors>();
    CustomBottomSheet().customBottomSheet(context, StatefulBuilder(
      builder: (context, setState) {
        return SafeArea(
          child: Container(
            height: MediaQuery.of(context).size.height * 0.9,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: appColor?.cardColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
            ),
            child: Column(
              children: [
                CloseBottomSheetWidget(title: "Add ${categoryName} Expense"),
                SizedBox(height: 15.h),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextButtonWidget(
                        text: "Add Sub-Category".tr(),
                        bgColor: ColorConstants.blue8E0,
                        onPressed: () async {
                          // Wait for result from bottom sheet
                          final newSub = await AddSubCategoryBottomSheet()
                              .showAddSubCategoryBottomSheet(context, categoryId, false, returnNew: true);

                          if (newSub != null && newSub.isNotEmpty) {
                            setState(() {
                              localSubCategories.add(newSub);
                            });
                          }
                        },
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(start: 10.w, top: 2.h),
                          child: Icon(
                            Icons.add,
                            size: 20.sp,
                            color: ColorConstants.whiteColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: localSubCategories.isEmpty
                      ? Center(
                          child: Text(
                            "No sub-category found.\n please add the sub category",
                            textAlign: TextAlign.center,
                            style: AppTextStyle().mediumText().copyWith(
                                  fontSize: 14.sp,
                                  color: appColor?.grey054,
                                ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: localSubCategories.length,
                          itemBuilder: (context, index) {
                            final sub = localSubCategories[index];
                            return Container(
                              margin: EdgeInsets.only(bottom: 10.sp),
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12.sp),
                                border: Border.all(color: ColorConstants.greyCF0),
                              ),
                              child: RadioListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  sub,
                                  style:
                                      AppTextStyle().regularText().copyWith(color: appColor?.grey054, fontSize: 14.sp),
                                ),
                                value: sub,
                                groupValue: selectedSubcategory,
                                activeColor: ColorConstants.blue8E0,
                                controlAffinity: ListTileControlAffinity.leading,
                                onChanged: (value) {
                                  setState(() {
                                    selectedSubcategory = value!;
                                  });
                                  Future.delayed(Duration.zero, () {
                                    Navigator.of(context)
                                      ..pop()
                                      ..pop();
                                    onSelect(categoryName, selectedSubcategory, iconPath);
                                  });
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    ));
  }
}
