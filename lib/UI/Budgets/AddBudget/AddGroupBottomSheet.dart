import 'package:expenditure_tracking_app/Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Services/BudgetGroupDataBaseHelper/BudgetGroupDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class AddGroupBottomSheet {
  void showAddGroupBottomSheet(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      SafeArea(
        child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(15.sp),
            decoration: BoxDecoration(
              color: appColor?.colorAFB,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CloseBottomSheetWidget(title: "Add Group"),
                CustomInputField(
                  label: "Group Name",
                  controller: nameController,
                  hintText: "",
                ),
                SizedBox(
                  height: 10.h,
                ),
                CustomTextButtonWidget(
                  text: "Save",
                  bgColor: ColorConstants.blue8E0,
                  onPressed: () async {
                    final groupName = nameController.text.trim();
                    if (groupName.isNotEmpty) {
                      final newGroup = BudgetGroupModel(name: groupName);
                      await BudgetGroupDatabaseHelper().insertGroup(newGroup);
                      Navigator.of(context).pop();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Please enter a group name")),
                      );
                    }
                  },
                ),
              ],
            )),
      ),
    );
  }
}
