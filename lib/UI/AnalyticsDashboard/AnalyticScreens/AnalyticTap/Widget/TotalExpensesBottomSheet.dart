import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../../../Components/CommonWidget/CustomCardWidget.dart';
import '../../../../../../Components/Text/TextStyle.dart';
import '../../../../../Provider/AddExpenseProvider/AddExpenseProvider.dart';
import '../../../../../Utils/Constant/AppColors/AppColors.dart';

class TotalExpensesBottomSheet {
  void showTotalExpensesBottomSheet(
    BuildContext context,
    String subcategory,
    List<Map<String, dynamic>> subcategoryExpenses,
  ) {
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: StatefulBuilder(
          builder: (context, setState) => Container(
            width: double.infinity,
            padding: EdgeInsets.all(15.sp),
            decoration: BoxDecoration(
              color: appColor?.whiteColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 15.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.sp),
                    border: Border.all(color: appColor!.greyCF0),
                  ),
                  child: Row(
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
                            AssetsImages.home10,
                            double.infinity,
                            double.infinity,
                            svgColor: appColor.grey563,
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Total $subcategory Expenses".tr(),
                              style: AppTextStyle().mediumText().copyWith(color: appColor.grey827),
                            ),
                            Text(
                              subcategoryExpenses.fold(0.0, (sum, e) => sum + (e['amount'] ?? 0.0)).toStringAsFixed(0),
                              style: AppTextStyle().regularText().copyWith(color: appColor.grey937, fontSize: 14.sp),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "Expense Details".tr(),
                  style: AppTextStyle().mediumText().copyWith(fontSize: 14.sp, color: appColor.color91A),
                ),
                SizedBox(height: 8.h),
                Text(
                  "View your expenses count and spending summary.".tr(),
                  style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor.grey563),
                ),
                SizedBox(height: 10.h),
                _buildExpensesTab(context, subcategoryExpenses, setState),
                SizedBox(height: 10.h),
                CustomTextButtonWidget(
                  text: "Back".tr(),
                  bgColor: ColorConstants.blue8E0,
                  textColor: ColorConstants.whiteColor,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpensesTab(
      BuildContext context, List<Map<String, dynamic>> subcategoryExpenses, void Function(void Function()) setState) {
    final Map<String, List<Map<String, dynamic>>> groupedByDate = {};
    for (var expense in subcategoryExpenses) {
      String dateKey = expense['date'] ?? '';
      try {
        final parsed = DateTime.parse(dateKey);
        dateKey = DateFormat('yyyy-MM-dd').format(parsed);
      } catch (_) {}
      groupedByDate.putIfAbsent(dateKey, () => []).add(expense);
    }

    List<String> sortedDates = groupedByDate.keys.toList()..sort((a, b) => a.compareTo(b));

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.5,
      child: CustomCardWidget(
        elevation: 0,
        bgColor: ColorConstants.colorAFB,
        child: ListView.builder(
          itemCount: sortedDates.length,
          shrinkWrap: true,
          physics: AlwaysScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final dateKey = sortedDates[index];
            final items = groupedByDate[dateKey]!;
            final dateTotal = items.fold(0.0, (sum, e) => sum + (e['amount'] ?? 0.0));
            String formattedDate = dateKey;
            try {
              final parsed = DateTime.parse(dateKey);
              formattedDate = DateFormat('EEEE d MMM yyyy').format(parsed);
            } catch (_) {}
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formattedDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle().mediumText().copyWith(fontSize: 14.sp, color: ColorConstants.grey828),
                      ),
                    ),
                    Text(
                      dateTotal.toStringAsFixed(0),
                      style: AppTextStyle().mediumText().copyWith(fontSize: 14.sp, color: ColorConstants.grey828),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Column(
                  children: List.generate(items.length, (subIndex) {
                    final item = items[subIndex];
                    return Dismissible(
                      key: UniqueKey(),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: EdgeInsetsDirectional.only(end: 20.w),
                        color: Colors.transparent,
                        child: Icon(
                          Icons.delete_outlined,
                          color: ColorConstants.red444,
                          size: 30,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        return await _showDeleteConfirmationDialog(context);
                      },
                      onDismissed: (direction) async {
                        final expenseId = item['id'];
                        final provider = Provider.of<AddExpenseProvider>(context, listen: false);
                        await provider.deleteExpenseById(expenseId);
                        setState(() {
                          items.removeAt(subIndex);
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Expense deleted')),
                        );
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item['subcategory'] ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle()
                                    .regularText()
                                    .copyWith(fontSize: 14.sp, color: ColorConstants.grey937),
                              ),
                            ),
                            Text(
                              (item['amount'] ?? 0.0).toStringAsFixed(0),
                              style:
                                  AppTextStyle().lightText().copyWith(fontSize: 14.sp, color: ColorConstants.grey937),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
                if (index != sortedDates.length - 1)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Divider(color: ColorConstants.grey7EB, thickness: 0.8),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmationDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Delete Confirmation".tr()),
            content: Text("Are you sure you want to delete this item?".tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text("Cancel".tr()),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text("Delete".tr(), style: TextStyle(color: ColorConstants.red444)),
              ),
            ],
          ),
        ) ??
        false;
  }
}
