import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Provider/ExpenseProvider/ExpenseCategoryProvider/ExpenseCategoryProvider.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import '../../UI/SettingScreens/Widgets/ExpenseCatoegoryScreen/AddCategoryBottomSheet.dart';
import '../AppImages/AppAssetsImage.dart';
import '../Button/CustomTextButtonWidget.dart';
import '../CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../Text/TextStyle.dart';
import 'SelectSubCategoryBottomSheet.dart';

class SelectCategoryBottomSheet {
  Future<void> showSelectCategoryBottomSheet(
    BuildContext context,
    String title, {
    required Function(String categoryName, String subcategoryName, String iconPath) onSelect,
  }) async {
    final provider = Provider.of<ExpenseCategoryProvider>(context, listen: false);
    await provider.loadCategories();
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          padding: EdgeInsets.all(16.sp),
          height: MediaQuery.of(context).size.height * 0.9,
          decoration: BoxDecoration(
            color: appColor?.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CloseBottomSheetWidget(title: title),
              Row(
                children: [
                  Expanded(
                    child: CustomTextButtonWidget(
                      text: "Add Another Category".tr(),
                      bgColor: ColorConstants.blue8E0,
                      onPressed: () {
                        provider.resetIcons();
                        provider.clearSearch();

                        AddCategoryBottomSheet().showAddCategoryBottomSheet(context, false);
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
              SizedBox(height: 12.h),
              Expanded(
                child: Consumer<ExpenseCategoryProvider>(
                  builder: (context, provider, _) {
                    return ListView.separated(
                      itemCount: provider.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final category = provider.categories[index];
                        return InkWell(
                          onTap: () {
                            Future.delayed(Duration.zero, () {
                              final rawSubcategories = category["subcategories"];
                              final subCategoryNames =
                                  rawSubcategories.map<String>((sub) => sub["name"].toString()).toList();
                              selectSubCategoryBottomSheet().showSelectSubCategoryBottomSheet(
                                context,
                                category["title"],
                                subCategoryNames,
                                category["icon"],
                                category["id"],
                                onSelect,
                              );
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: appColor?.cardColor,
                              borderRadius: BorderRadius.circular(12.sp),
                              border: Border.all(color: ColorConstants.greyCF0),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: appColor?.colorAFB,
                                  ),
                                  padding: EdgeInsets.all(10.sp),
                                  child: SizedBox(
                                    height: 20.h,
                                    width: 20.w,
                                    child: appAssetImage(category["icon"], double.infinity, double.infinity,
                                        imageColor: appColor?.grey563),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    category["title"],
                                    style: AppTextStyle()
                                        .regularText()
                                        .copyWith(color: appColor?.grey937, fontSize: 14.sp),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Icon(
                                    size: 14.sp,
                                    Icons.arrow_forward_ios,
                                    color: appColor?.grey5DB,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
