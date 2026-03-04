import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Provider/ExpenseProvider/ExpenseCategoryProvider/ExpenseCategoryProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/ColorConstants.dart';

class PickIconsBottomSheet {
  void showPickIconsBottomSheet(BuildContext context, Function(String) onIconPicked) {
    final appColor = Theme.of(context).extension<AppColors>();
    final provider = Provider.of<ExpenseCategoryProvider>(context, listen: false);
    provider.loadIcons();
    provider.clearSearch();
    final TextEditingController searchController = TextEditingController();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.9,
          padding: EdgeInsets.all(15.sp),
          decoration: BoxDecoration(
            color: appColor?.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
          ),
          child: Consumer<ExpenseCategoryProvider>(
            builder: (context, provider, _) {
              // ✅ Show loader only if still loading icons
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final icons = provider.iconList;

              // ✅ Group icons by category for display
              final groupedIcons = <String, List<dynamic>>{};
              for (var icon in icons) {
                groupedIcons.putIfAbsent(icon.category, () => []).add(icon);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CloseBottomSheetWidget(title: "Pick an Icon".tr()),
                  SizedBox(height: 10.h),

                  // 🔍 Search Field with clear icon
                  TextField(
                    controller: searchController,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: "Search for an icon".tr(),
                      suffixIcon: provider.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                searchController.clear();
                                provider.clearSearch();
                                FocusScope.of(context).unfocus(); // Hide keyboard
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.sp),
                      ),
                    ),
                    onChanged: (value) {
                      provider.searchQuery = value;
                    },
                  ),

                  SizedBox(height: 15.h),

                  // 🧩 Icons Grid by Category
                  Expanded(
                    child: provider.iconList.isEmpty
                        ? Center(
                            child: Text(
                              "No icons found".tr(),
                              style: AppTextStyle().boldText(),
                            ),
                          )
                        : ListView.builder(
                            itemCount: groupedIcons.keys.length,
                            itemBuilder: (context, index) {
                              final category = groupedIcons.keys.elementAt(index);
                              final categoryIcons = groupedIcons[category]!;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8.h),
                                    child: Text(
                                      category,
                                      style: AppTextStyle().boldText().copyWith(color: ColorConstants.color91A),
                                    ),
                                  ),
                                  GridView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: categoryIcons.length,
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 8,
                                      crossAxisSpacing: 20.0,
                                      mainAxisSpacing: 16.0,
                                    ),
                                    itemBuilder: (context, iconIndex) {
                                      final icon = categoryIcons[iconIndex];
                                      final isSelected = provider.selectedIcon == icon.icon;

                                      return GestureDetector(
                                        onTap: () {
                                          provider.updateSelectedIcon(icon.icon, icon.name);
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: SizedBox(
                                            height: 40.h,
                                            width: 40.w,
                                            child: appAssetImage(
                                              icon.icon,
                                              double.infinity,
                                              double.infinity,
                                              svgColor: ColorConstants.blackColor,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              );
                            },
                          ),
                  ),

                  // ✅ Bottom Buttons
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextButtonWidget(
                          text: "Cancel".tr(),
                          textColor: Colors.black,
                          bgColor: Colors.grey.shade200,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: CustomTextButtonWidget(
                          text: "Pick".tr(),
                          bgColor: provider.selectedIcon.isEmpty ? Colors.grey : Colors.blue,
                          textColor: Colors.white,
                          onPressed: provider.selectedIcon.isEmpty
                              ? () {}
                              : () {
                                  onIconPicked(provider.selectedIcon);
                                  Navigator.pop(context);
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
