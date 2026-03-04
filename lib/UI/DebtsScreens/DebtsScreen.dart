import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../Components/AppImages/AppAssetsImage.dart';
import '../../Components/Button/CustomAddIconWidget.dart';
import '../../Components/CircularIndicator/CustomProgressIndicator.dart';
import '../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../Components/Text/FormattedAmountWidget.dart';
import '../../Components/Text/TextStyle.dart';
import '../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../Services/SetupDatabaseHelper/LendAndBorrowDatabaseHelper.dart';
import '../../Utils/Constant/AppColors/AppColors.dart';
import '../../Utils/Constant/AssetImages.dart';
import '../../Utils/Constant/ColorConstants.dart';
import 'DebtPayoffAmountBottomSheet.dart';
import 'Widget/DebtsBorrowBottomSheet.dart';
import 'Widget/DebtsLendBottomSheet.dart';

class DebtsScreen extends StatefulWidget {
  DebtsScreen({super.key});

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  final ValueNotifier<bool> isLendSelected = ValueNotifier(false);
  final ValueNotifier<bool> isBorrowSelected = ValueNotifier(false);

  List<Map<String, dynamic>> getFilteredDebts(List<Map<String, dynamic>> debtLoans) {
    List<Map<String, dynamic>> filteredDebts = List.from(debtLoans);
    if (isLendSelected.value) {
      filteredDebts = filteredDebts.where((debt) => debt["type"] == "lend").toList();
    } else if (isBorrowSelected.value) {
      filteredDebts = filteredDebts.where((debt) => debt["type"] == "borrow").toList();
    }
    filteredDebts.sort((a, b) {
      DateTime dueDateA = DateTime.parse(a["due_date"]);
      DateTime dueDateB = DateTime.parse(b["due_date"]);
      return dueDateB.compareTo(dueDateA);
    });

    return filteredDebts;
  }

  Future<void> _fetchDebtLoans() async {
    final data = await LendAndBorrowDatabaseHelper().getAllTransactions();
    Provider.of<SettingUpProvider>(context, listen: false).setDebtLoans(data);
  }

  Future<void> _addDebtLoan(Map<String, dynamic> newDebtLoan) async {
    if (newDebtLoan['delete'] == true) {
      await LendAndBorrowDatabaseHelper().deleteTransaction(newDebtLoan['id']);
    } else {
      await LendAndBorrowDatabaseHelper().insertTransaction(newDebtLoan);
    }
    await _fetchDebtLoans();
  }

  Future<void> _updateDebtLoan(Map<String, dynamic> updatedDebtLoan) async {
    final dbHelper = LendAndBorrowDatabaseHelper();
    await dbHelper.updateInstallmentAmount(
      updatedDebtLoan["id"],
      updatedDebtLoan["installment_amount"],
    );
    await _fetchDebtLoans();
  }

  Future<void> _clearAllDebtLoans() async {
    await LendAndBorrowDatabaseHelper().deleteAllTransactions();
    await _fetchDebtLoans();
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(
        title: "Debts".tr(),
      ),
      body: SafeArea(
        child: Consumer<SettingUpProvider>(builder: (context, settingUpProvider, _) {
          final allDebts = settingUpProvider.debtLoans;

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 20.h),
                  ValueListenableBuilder<bool>(
                    valueListenable: isLendSelected,
                    builder: (context, lendSelected, _) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: isBorrowSelected,
                        builder: (context, borrowSelected, _) {
                          final filteredDebts = getFilteredDebts(allDebts);
                          return Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildStatCard(
                                    appColor!,
                                    "Total Lend".tr(),
                                    "${settingUpProvider.totalRemainingDebtToCollect.toStringAsFixed(0)}",
                                    lendSelected,
                                    () {
                                      isLendSelected.value = !lendSelected;
                                      isBorrowSelected.value = false;
                                    },
                                  ),
                                  SizedBox(width: 12.w),
                                  _buildStatCard(
                                    appColor,
                                    "Total Borrow".tr(),
                                    "${settingUpProvider.totalRemainingDebtToPay.toStringAsFixed(0)}",
                                    borrowSelected,
                                    () {
                                      isBorrowSelected.value = !borrowSelected;
                                      isLendSelected.value = false;
                                    },
                                  ),
                                ],
                              ),
                              SizedBox(height: 20.h),

                              /// Add Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomAddIconWidget(
                                      bgColor: ColorConstants.blue8E0,
                                      textColor: ColorConstants.whiteColor,
                                      onTap: () => DebtsLendBottomSheet().showDebtsLendBottomSheet(
                                        context,
                                        _addDebtLoan,
                                        false,
                                      ),
                                      text: "Lend".tr(),
                                      IconWidget: Container(
                                        margin: EdgeInsetsDirectional.only(start: 10.w),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: ColorConstants.whiteColor),
                                        ),
                                        padding: EdgeInsets.all(2.sp),
                                        child: Icon(Icons.north_east, color: ColorConstants.whiteColor, size: 10.sp),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 15.sp),
                                  Expanded(
                                    child: CustomAddIconWidget(
                                      onTap: () => DebtsBorrowBottomSheet()
                                          .showDebtsBorrowBottomSheet(context, _addDebtLoan, false),
                                      text: "Borrow".tr(),
                                      bgColor: appColor.cardColor,
                                      IconWidget: Container(
                                        margin: EdgeInsetsDirectional.only(start: 10.w),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: appColor.blackColor),
                                        ),
                                        padding: EdgeInsets.all(2.sp),
                                        child: Icon(Icons.south_west, color: appColor.blackColor, size: 10.sp),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 15.h),

                              CustomCardWidget(
                                  elevation: 0,
                                  child: filteredDebts.isNotEmpty
                                      ? ListView.builder(
                                          shrinkWrap: true,
                                          physics: NeverScrollableScrollPhysics(),
                                          itemCount: filteredDebts.length,
                                          itemBuilder: (context, index) {
                                            final debt = filteredDebts[index];
                                            return Dismissible(
                                              key: Key(debt["name"]),
                                              direction: DismissDirection.endToStart,
                                              background: Container(
                                                alignment: Alignment.centerRight,
                                                padding: EdgeInsets.symmetric(horizontal: 20.w),
                                                decoration: BoxDecoration(
                                                  color: appColor.whiteColor,
                                                  borderRadius: BorderRadius.circular(10.sp),
                                                ),
                                                child: Container(
                                                  margin: EdgeInsets.only(bottom: 20.w),
                                                  padding: EdgeInsets.all(8.r),
                                                  decoration: BoxDecoration(
                                                      shape: BoxShape.circle, color: ColorConstants.blue8E0),
                                                  child: Icon(
                                                    Icons.check_circle_outline_rounded,
                                                    color: appColor.whiteColor,
                                                    size: 30,
                                                  ),
                                                ),
                                              ),
                                              confirmDismiss: (direction) async {
                                                DebtPayoffAmountBottomSheet().showDebtPayoffAmountBottomSheet(
                                                  context,
                                                  (updatedDebt) async {
                                                    await _updateDebtLoan(updatedDebt);
                                                  },
                                                  debt,
                                                );

                                                return false;
                                              },
                                              child: InkWell(
                                                onTap: () {
                                                  if (debt["type"] == "lend") {
                                                    DebtsLendBottomSheet()
                                                        .showDebtsLendBottomSheet(context, _addDebtLoan, true, debt);
                                                  } else if (debt["type"] == "borrow") {
                                                    DebtsBorrowBottomSheet()
                                                        .showDebtsBorrowBottomSheet(context, _addDebtLoan, true, debt);
                                                  }
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: appColor.cardColor,
                                                    borderRadius: BorderRadius.circular(12.sp),
                                                  ),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      SizedBox(height: 5.h),
                                                      Row(
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        children: [
                                                          Expanded(
                                                            child: Row(
                                                              children: [
                                                                CircleAvatar(
                                                                  backgroundColor: debt["type"] == "lend"
                                                                      ? ColorConstants.greenColor.withOpacity(0.1)
                                                                      : ColorConstants.red2E2.withOpacity(0.6),
                                                                  child: Icon(
                                                                    debt["type"] == "lend"
                                                                        ? Icons.north_east_rounded
                                                                        : Icons.south_west_rounded,
                                                                    color: debt["type"] == "lend"
                                                                        ? ColorConstants.greenColor
                                                                        : ColorConstants.red171,
                                                                  ),
                                                                ),
                                                                SizedBox(width: 8.sp),
                                                                Flexible(
                                                                  child: Text(
                                                                    debt["name"],
                                                                    maxLines: 1,
                                                                    overflow: TextOverflow.ellipsis,
                                                                    softWrap: false,
                                                                    style: AppTextStyle().regularText().copyWith(
                                                                          fontSize: 12.sp,
                                                                          color: appColor.grey937,
                                                                        ),
                                                                  ),
                                                                ),
                                                                SizedBox(width: 5.sp),
                                                                Padding(
                                                                  padding: EdgeInsets.only(top: 2.h),
                                                                  child: Icon(Icons.circle,
                                                                      size: 8.sp, color: appColor.color5DD),
                                                                ),
                                                                SizedBox(width: 5.sp),
                                                                if (debt["type"] == "lend")
                                                                  Container(
                                                                    padding: EdgeInsets.symmetric(
                                                                        horizontal: 8.sp, vertical: 4.sp),
                                                                    decoration: BoxDecoration(
                                                                      color: ColorConstants.greenColor.withOpacity(0.2),
                                                                      borderRadius: BorderRadius.circular(8.sp),
                                                                    ),
                                                                    child: Text(
                                                                      _calculateDaysRemainingFromSelectedDay(
                                                                          debt["selected_day"]),
                                                                      style: AppTextStyle().regularText().copyWith(
                                                                          color: ColorConstants.greenColor
                                                                              .withOpacity(0.8),
                                                                          fontSize: 11.sp),
                                                                    ),
                                                                  ),
                                                              ],
                                                            ),
                                                          ),
                                                          SizedBox(width: 10.sp),
                                                          Text(
                                                            _formatDate(debt["due_date"]),
                                                            style: AppTextStyle()
                                                                .lightText()
                                                                .copyWith(color: appColor.grey280, fontSize: 12.sp),
                                                          ),
                                                        ],
                                                      ),
                                                      SizedBox(height: 10.sp),
                                                      Row(
                                                        children: [
                                                          Text("Paid".tr(),
                                                              style: AppTextStyle().regularText().copyWith(
                                                                  fontSize: 12.sp,
                                                                  fontWeight: FontWeight.w400,
                                                                  color: appColor.blackColor)),
                                                          SizedBox(width: 5.sp),
                                                          FormattedAmountWidget(
                                                            amount: debt["installment_amount"],
                                                            textColor: ColorConstants.blue8E0,
                                                          ),
                                                          Flexible(
                                                            child: Padding(
                                                              padding: EdgeInsets.only(top: 3.h),
                                                              child: CustomProgressIndicator(
                                                                value: debt["installment_amount"] / debt["totalAmount"],
                                                              ),
                                                            ),
                                                          ),
                                                          FormattedAmountWidget(amount: debt["totalAmount"]),
                                                          SizedBox(width: 5.sp),
                                                          Text("Total".tr(),
                                                              style: AppTextStyle()
                                                                  .lightText()
                                                                  .copyWith(fontSize: 12.sp, color: appColor.grey151)),
                                                        ],
                                                      ),
                                                      SizedBox(height: 5.h),
                                                      if (index < filteredDebts.length - 1)
                                                        Divider(color: appColor.grey7EB),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        )
                                      : Row(
                                          children: [
                                            Container(
                                              height: 60.h,
                                              width: 60.w,
                                              child: appAssetImage(
                                                AssetsImages.personWork,
                                                double.infinity,
                                                double.infinity,
                                              ),
                                            ),
                                            SizedBox(width: 15.w),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    "Welcome to Debts".tr(),
                                                    style: AppTextStyle().regularText().copyWith(
                                                        fontSize: 14.sp,
                                                        fontWeight: FontWeight.w600,
                                                        color: appColor.grey828),
                                                  ),
                                                  SizedBox(height: 6.h),
                                                  Text(
                                                    "Stay on top of your borrowings and lendings.".tr(),
                                                    style: AppTextStyle()
                                                        .lightText()
                                                        .copyWith(fontSize: 11.sp, color: appColor.grey828),
                                                  ),
                                                ],
                                              ),
                                            )
                                          ],
                                        )),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  String _calculateDaysRemainingFromSelectedDay(String? selectedDay) {
    if (selectedDay == null || selectedDay.isEmpty) return "No due info".tr();

    int? days;
    final lower = selectedDay.toLowerCase();

    if (lower.contains("7")) {
      days = 7;
    } else if (lower.contains("15")) {
      days = 15;
    } else if (lower.contains("30")) {
      days = 30;
    } else {
      return "Custom duration".tr();
    }

    return "Repaid in $days days";
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "No Date".tr();
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yy').format(date);
    } catch (e) {
      return "Invalid Date".tr();
    }
  }

  Widget _buildStatCard(AppColors appColor, String title, String amount, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
          decoration: BoxDecoration(
              color: appColor.cardColor,
              borderRadius: BorderRadius.circular(12.r),
              image: isSelected
                  ? DecorationImage(
                      image: AssetImage(AssetsImages.image5),
                      fit: BoxFit.cover,
                    )
                  : null,
              border: Border.all(color: isSelected ? ColorConstants.transparent : appColor.grey7EB)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: AppTextStyle()
                      .regularText()
                      .copyWith(fontSize: 12.sp, color: isSelected ? ColorConstants.whiteColor : appColor.grey937)),
              Text(amount,
                  style: AppTextStyle().regularText().copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? ColorConstants.whiteColor : appColor.blackColor)),
            ],
          ),
        ),
      ),
    );
  }
}
