import 'package:expenditure_tracking_app/Components/TextField/CustomInputField.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CloseBottomSheetWidget.dart';
import '../../../Components/CloseBottomSheetWidget/CustomBottomSheet.dart';
import '../../../Components/Text/TextStyle.dart';
import '../../../Model/ExpenseModel/AddExpenseModel.dart';
import '../../../Services/BudgetGroupDataBaseHelper/BudgetGroupDatabaseHelper.dart';
import '../../../Services/BudgetGroupDataBaseHelper/BudgetItemDatabaseHelper.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class AddBudgetBottomSheet {
  void showAddBudgetBottomSheet(
    BuildContext context,
    List<AddExpenseModel> expenses,
    VoidCallback onBudgetSaved,
    bool isEdit, {
    BudgetItemModel? itemToEdit,
  }) {
    final TextEditingController amountController = TextEditingController(
      text: isEdit ? itemToEdit?.amount.toString() : '',
    );
    List<String> expenseTypesWithAmount =
        expenses.map((e) => "${e.category} / ${e.subcategory} (${e.amount.toStringAsFixed(0)})").toSet().toList();

    debugPrint("Dropdown values:");
    for (var val in expenseTypesWithAmount) {
      debugPrint(val);
    }

    int? selectedGroupId = isEdit ? itemToEdit?.groupId : null;
    List<BudgetGroupModel> groups = [];

    String? selectedType;
    bool _initialized = false;
    final appColor = Theme.of(context).extension<AppColors>();

    CustomBottomSheet().customBottomSheet(
      context,
      StatefulBuilder(
        builder: (context, setState) {
          if (groups.isEmpty) {
            BudgetGroupDatabaseHelper().getGroups().then((value) {
              setState(() {
                groups = value;
                if (isEdit && selectedGroupId != null && !groups.any((g) => g.id == selectedGroupId)) {
                  selectedGroupId = null;
                }
                // Print group info after groups load/update
                final selectedGroup = groups.firstWhere(
                  (g) => g.id == selectedGroupId,
                  orElse: () => BudgetGroupModel(id: 0, name: "No group selected"),
                );
                debugPrint(
                    "Groups loaded. SelectedGroupId: $selectedGroupId, SelectedGroupName: ${selectedGroup.name}");
              });
            });
          }

          // Print group info whenever builder rebuilds, useful for debugging group changes
          final currentGroup = groups.firstWhere(
            (g) => g.id == selectedGroupId,
            orElse: () => BudgetGroupModel(id: 0, name: "No group selected"),
          );
          debugPrint("Builder running. SelectedGroupId: $selectedGroupId, SelectedGroupName: ${currentGroup.name}");

          if (!_initialized && isEdit && itemToEdit != null) {
            final matchedExpense = expenses.firstWhere(
              (e) => e.subcategory.trim().toLowerCase() == itemToEdit.subcategory.trim().toLowerCase(),
            );
            final itemString =
                "${matchedExpense.category} / ${matchedExpense.subcategory} (${matchedExpense.amount.toStringAsFixed(0)})";
            if (expenseTypesWithAmount.contains(itemString)) {
              selectedType = itemString;
            } else {
              selectedType = null;
            }
            debugPrint("selectedType after matching: $selectedType");
            _initialized = true;
          }

          return SafeArea(
            child: Container(
              padding: EdgeInsets.all(15.sp),
              decoration: BoxDecoration(
                color: appColor?.colorAFB,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.sp)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CloseBottomSheetWidget(
                    title: isEdit ? "Edit Budget" : "Add Budget",
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "Budget Item",
                    style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
                  ),
                  SizedBox(height: 6.h),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    icon: Icon(Icons.keyboard_arrow_down),
                    decoration: InputDecoration(
                      hintText: "Select Budget Item",
                      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                      fillColor: appColor?.cardColor,
                      filled: true,
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFD1D5DB)),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: ColorConstants.blue8E0),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    items: expenseTypesWithAmount
                        .map((typeWithAmount) => DropdownMenuItem(
                              value: typeWithAmount,
                              child: Text(typeWithAmount),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => selectedType = val),
                  ),
                  SizedBox(height: 10.h),
                  CustomInputField(
                    label: "Amount",
                    controller: amountController,
                    hintText: "",
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "Group",
                    style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
                  ),
                  SizedBox(height: 6.h),
                  DropdownButtonFormField<int>(
                    value: selectedGroupId,
                    icon: Icon(Icons.keyboard_arrow_down),
                    decoration: InputDecoration(
                      hintText: "Select Group",
                      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                      fillColor: appColor?.cardColor,
                      filled: true,
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFFD1D5DB)),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: ColorConstants.blue8E0),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    items: groups
                        .map((group) => DropdownMenuItem(
                              value: group.id,
                              child: Text(group.name),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => selectedGroupId = val),
                  ),
                  SizedBox(height: 20.h),
                  CustomTextButtonWidget(
                    text: "Save",
                    bgColor: ColorConstants.blue8E0,
                    onPressed: () async {
                      final enteredAmount = double.tryParse(amountController.text.trim()) ?? 0.0;

                      if (selectedType != null && selectedGroupId != null && enteredAmount > 0) {
                        final typeWithoutAmount = selectedType!.substring(0, selectedType!.lastIndexOf(' (')).trim();
                        final parts = typeWithoutAmount.split(' / ');
                        if (parts.length == 2) {
                          final mainCategory = parts[0].trim();
                          final subcategory = parts[1].trim();

                          final matchedExpense = expenses.firstWhere(
                            (e) => e.category == mainCategory && e.subcategory == subcategory,
                          );

                          final totalAmount = matchedExpense.amount;
                          final selectedGroup = groups.firstWhere(
                            (g) => g.id == selectedGroupId,
                            orElse: () => BudgetGroupModel(id: 0, name: "Unknown Group"),
                          );

                          if (isEdit && itemToEdit != null) {
                            final updatedItem = itemToEdit.copyWith(
                              subcategory: subcategory,
                              amount: enteredAmount,
                              totalAmount: totalAmount,
                              groupId: selectedGroup.id,
                              groupName: selectedGroup.name,
                              category: mainCategory,
                            );
                            await BudgetItemDatabaseHelper().updateItem(updatedItem);
                          } else {
                            final newItem = BudgetItemModel(
                              groupName: selectedGroup.name,
                              subcategory: subcategory,
                              amount: enteredAmount,
                              totalAmount: totalAmount,
                              groupId: selectedGroup.id ?? 0,
                              category: mainCategory,
                            );
                            await BudgetItemDatabaseHelper().insertItem(newItem);
                          }

                          onBudgetSaved();
                          Navigator.of(context).pop();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Invalid budget item selected.")),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Please fill all fields.")),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
