import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CommonWidget/CustomRowIconText.dart';
import '../../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../../Services/SettingServices/IncomeCategoryDatabaseHelper/IncomeCategoryDatabaseHelper.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/AssetImages.dart';
import '../../../../Utils/Constant/ColorConstants.dart';
import '../../../Savings/Widget/DeleteSuccessfullyBottomSheet.dart';
import 'AddIncomeCategoryBottomsheet.dart';
import 'EditIncomeCategoryBottomSheet.dart';

class IncomeCategories extends StatefulWidget {
  const IncomeCategories({super.key});

  @override
  State<IncomeCategories> createState() => _IncomeCategoriesState();
}

class _IncomeCategoriesState extends State<IncomeCategories> {
  List<Map<String, dynamic>> menuItems = [];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final data = await IncomeCategoryDatabaseHelper().getCategories();
    setState(() {
      menuItems = data;
    });
  }

  Future<void> _addCategory(String name) async {
    await IncomeCategoryDatabaseHelper().insertCategory(name);
    _loadCategories();
  }

  Future<void> _deleteCategory(int id) async {
    await IncomeCategoryDatabaseHelper().deleteCategory(id);
    _loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(title: "Income Categories".tr()),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CustomTextButtonWidget(
                      text: "Add Category".tr(),
                      bgColor: ColorConstants.blue8E0,
                      textColor: ColorConstants.whiteColor,
                      onPressed: () {
                        AddIncomeCategoryBottomSheet().showAddIncomeCategoryBottomSheet(
                          context,
                          onSave: (name) {
                            _addCategory(name);
                            showCustomToast("Category is added successfully".tr(), ColorConstants.green981);
                          },
                        );
                      },
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(start: 10.w, top: 5.h),
                        child: Icon(Icons.add, color: ColorConstants.whiteColor),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Expanded(
                child: ListView.separated(
                  itemCount: menuItems.length,
                  separatorBuilder: (_, __) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    return Dismissible(
                      key: Key(menuItems[index]["name"]),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        decoration: BoxDecoration(
                          color: ColorConstants.whiteColor,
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
                          _deleteCategory(menuItems[index]['id']);
                          DeleteSuccessfullyBottomSheet()
                              .showDeleteSuccessfullyBottomSheet(context, "Category".tr(), false);
                        }
                        return false;
                      },
                      child: GestureDetector(
                        onTap: () {
                          EditIncomeCategoryBottomSheet().showEditIncomeCategoryBottomSheet(
                            context,
                            initialName: menuItems[index]['name'],
                            categoryId: menuItems[index]['id'],
                            onUpdate: (newName) async {
                              await IncomeCategoryDatabaseHelper().updateCategory(menuItems[index]['id'], newName);
                              _loadCategories();
                              showCustomToast("Category updated successfully", ColorConstants.green981);
                            },
                          );
                        },
                        child: CustomRowIconText(
                          image: AssetsImages.dollarIcon,
                          text: menuItems[index]["name"],
                        ),
                      ),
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
