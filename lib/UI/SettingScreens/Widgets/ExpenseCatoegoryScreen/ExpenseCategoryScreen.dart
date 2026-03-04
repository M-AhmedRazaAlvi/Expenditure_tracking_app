import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Provider/ExpenseProvider/ExpenseCategoryProvider/ExpenseCategoryProvider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/AssetImages.dart';
import '../../../../Utils/Constant/ColorConstants.dart';
import 'AddCategoryBottomSheet.dart';
import 'ExpenseSubCategoryScreen.dart';

class ExpenseCategoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseCategoryProvider>(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      expenseProvider.loadCategories();
    });
    final appColor = Theme.of(context).extension<AppColors>();
    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(title: "Expense Categories".tr()),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomTextButtonWidget(
                    text: "Add Category".tr(),
                    bgColor: ColorConstants.blue8E0,
                    onPressed: () {
                      expenseProvider.resetIcons();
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
            SizedBox(height: 15.h),
            Expanded(
              child: ListView.builder(
                itemCount: expenseProvider.categories.length,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  final category = expenseProvider.categories[index];
                  return Dismissible(
                    key: ValueKey(category["id"]),
                    // Use unique ID here
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      decoration: BoxDecoration(
                        color: appColor?.whiteColor,
                        borderRadius: BorderRadius.circular(10.sp),
                      ),
                      child: Container(
                        height: 24.h,
                        width: 24.w,
                        margin: EdgeInsetsDirectional.only(end: 15.w),
                        child: appAssetImage(
                          AssetsImages.deleteIcon,
                          double.infinity,
                          double.infinity,
                        ),
                      ),
                    ),
                    confirmDismiss: (direction) async {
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
                        expenseProvider.deleteCategory(category["id"]);
                        showCustomToast("Category deleted successfully".tr(), ColorConstants.red171);

                        return true;
                      }
                      return false;
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.sp),
                        color: appColor?.cardColor,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                expenseProvider.resetIcons();
                                expenseProvider.clearSearch();
                                AddCategoryBottomSheet().showAddCategoryBottomSheet(context, true, category: category);
                              },
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: appColor?.colorAFB),
                                    padding: EdgeInsets.all(10.sp),
                                    child: SizedBox(
                                      height: 20.h,
                                      width: 20.w,
                                      child: appAssetImage(
                                        category["icon"],
                                        double.infinity,
                                        double.infinity,
                                        svgColor: appColor?.grey563,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10.sp),
                                  Expanded(
                                    child: Text(
                                      category["title"],
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyle()
                                          .regularText()
                                          .copyWith(color: appColor?.grey937, fontSize: 14.sp),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ExpenseSubCategoryScreen(
                                    categoryTitle: category["title"],
                                    icon: category["icon"],
                                    categoryId: category["id"],
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                size: 14.sp,
                                Icons.arrow_forward_ios,
                                color: ColorConstants.grey5DB,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
