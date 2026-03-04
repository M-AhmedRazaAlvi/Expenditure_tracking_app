import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../../Provider/ExpenseProvider/ExpenseCategoryProvider/ExpenseCategoryProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/AssetImages.dart';
import '../../../../Utils/Constant/ColorConstants.dart';
import 'AddSubCategoryBottomSheet.dart';

class ExpenseSubCategoryScreen extends StatefulWidget {
  final String categoryTitle;
  final String icon;
  final int categoryId;

  const ExpenseSubCategoryScreen({Key? key, required this.categoryTitle, required this.icon, required this.categoryId})
      : super(key: key);

  @override
  State<ExpenseSubCategoryScreen> createState() => _ExpenseSubCategoryScreenState();
}

class _ExpenseSubCategoryScreenState extends State<ExpenseSubCategoryScreen> {
  @override
  Widget build(BuildContext context) {
    final expenseProvider = Provider.of<ExpenseCategoryProvider>(context);
    final subcategories = expenseProvider.getSubcategories(widget.categoryTitle);
    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(title: widget.categoryTitle),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.sp), color: appColor?.whiteColor),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(shape: BoxShape.circle, color: appColor?.colorAFB),
                    padding: EdgeInsets.all(10.sp),
                    child: SizedBox(
                        height: 20.h,
                        width: 20.w,
                        child:
                            appAssetImage(widget.icon, double.infinity, double.infinity, svgColor: appColor?.grey563)),
                  ),
                  SizedBox(
                    width: 10.sp,
                  ),
                  Expanded(
                      child: Text(
                    widget.categoryTitle,
                    style: AppTextStyle().regularText().copyWith(color: appColor?.grey937, fontSize: 14.sp),
                  )),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            CustomTextButtonWidget(
              text: "Add Sub-Category".tr(),
              bgColor: ColorConstants.blue8E0,
              onPressed: () {
                AddSubCategoryBottomSheet().showAddSubCategoryBottomSheet(context, widget.categoryId, false);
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
            SizedBox(height: 15.h),
            Expanded(
              child: subcategories.isEmpty
                  ? Center(
                      child: Text(
                        "No sub-category found.\n please add the sub category".tr(),
                        textAlign: TextAlign.center,
                        style: AppTextStyle().mediumText().copyWith(
                              fontSize: 14.sp,
                              color: ColorConstants.grey054,
                            ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: subcategories.length,
                      shrinkWrap: true,
                      itemBuilder: (context, index) {
                        final subcategory = subcategories[index];
                        return Dismissible(
                            key: Key(subcategory["name"]),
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
                                  )),
                            ),
                            confirmDismiss: (direction) async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: Text("Delete Category".tr()),
                                  content: Text("Are you sure you want to delete this subcategory?".tr()),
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
                                await expenseProvider.deleteSubcategory(widget.categoryId, subcategory["id"]);
                                showCustomToast("Subcategory deleted successfully".tr(), ColorConstants.red171);
                              }
                              return confirm;
                            },
                            child: InkWell(
                              onTap: () {
                                AddSubCategoryBottomSheet().showAddSubCategoryBottomSheet(
                                  context,
                                  widget.categoryId,
                                  true,
                                  subcategory: subcategory,
                                );
                              },
                              child: Container(
                                margin: EdgeInsets.only(bottom: 10.h),
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.sp),
                                  color: appColor?.cardColor,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        subcategory["name"],
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                                      decoration: BoxDecoration(
                                        color: subcategory["status"] == "Essential".tr()
                                            ? appColor?.green7EC
                                            : subcategory["status"] == "None".tr()
                                                ? appColor?.blackColor.withOpacity(0.1)
                                                : appColor?.color7F3,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        subcategory["status"],
                                        style: AppTextStyle().lightText().copyWith(
                                            fontSize: 10.sp,
                                            color: subcategory["status"] == "Essenti al".tr()
                                                ? ColorConstants.grey828
                                                : subcategory["status"] == "None".tr()
                                                    ? appColor?.blackColor
                                                    : appColor?.red74D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ));
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
