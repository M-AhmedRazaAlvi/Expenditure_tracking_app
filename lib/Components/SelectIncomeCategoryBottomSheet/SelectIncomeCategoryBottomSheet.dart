import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Services/SettingServices/IncomeCategoryDatabaseHelper/IncomeCategoryDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../Utils/Constant/AssetImages.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import '../../UI/SettingScreens/Widgets/IncomeCategories/AddIncomeCategoryBottomsheet.dart';
import '../Button/CustomTextButtonWidget.dart';
import '../CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../CommonWidget/CustomRowIconText.dart';

class SelectIncomeCategoryBottomSheet {
  Future<void> showSelectIncomeCategoryBottomSheet(
    BuildContext context, {
    required Function(String name) onSelected,
  }) async {
    List<Map<String, dynamic>> menuItems = [];

    Future<void> loadCategories() async {
      final data = await IncomeCategoryDatabaseHelper().getCategories();
      menuItems = data;
    }

    await loadCategories();
    final appColor = Theme.of(context).extension<AppColors>();
    await CustomBottomSheet().customBottomSheet(
      context,
      StatefulBuilder(
        builder: (context, setState) => SafeArea(
          child: SafeArea(
            child: Container(
              padding: EdgeInsets.all(16.sp),
              height: MediaQuery.of(context).size.height * 0.9,
              decoration: BoxDecoration(
                color: appColor!.colorAFB,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CloseBottomSheetWidget(title: "Income Categories".tr()),
                  SizedBox(height: 10.h),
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
                              onSave: (name) async {
                                await IncomeCategoryDatabaseHelper().insertCategory(name);
                                await loadCategories();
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
                  SizedBox(height: 12.h),
                  Expanded(
                    child: ListView.separated(
                      itemCount: menuItems.length,
                      separatorBuilder: (_, __) => SizedBox(height: 10.h),
                      itemBuilder: (context, index) {
                        final item = menuItems[index];
                        return GestureDetector(
                          onTap: () {
                            onSelected(item['name']);
                            Navigator.pop(context);
                          },
                          child: CustomRowIconText(
                            image: AssetsImages.dollarIcon,
                            text: item["name"],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
