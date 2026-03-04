import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/Provider/SettingUpProvider/IncomeProvider/IncomeProvider.dart';
import 'package:expenditure_tracking_app/Utils/Constant/AssetImages.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../Components/AppImages/AppAssetsImage.dart';
import '../../Components/Button/CustomAddIconWidget.dart';
import '../../Components/Button/CustomTextButtonWidget.dart';
import '../../Components/CircularIndicator/CustomProgressIndicator.dart';
import '../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../Components/Text/FormattedAmountWidget.dart';
import '../../Components/TextField/CustomInputField.dart';
import '../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../Services/SetupDatabaseHelper/FundDatabaseHelper.dart';
import '../../Services/SetupDatabaseHelper/IncomeDatabaseHelper.dart';
import '../../Services/SetupDatabaseHelper/LendAndBorrowDatabaseHelper.dart';
import '../../Services/SetupDatabaseHelper/SavingsDatabaseHelper.dart';
import '../../Utils/Constant/AppColors/AppColors.dart';
import '../../Utils/Constant/RouteConstant.dart';
import 'BottomSheets/AddGoalBottomSheet.dart';
import 'BottomSheets/AddIncomeSourceBottomSheet.dart';
import 'BottomSheets/BorrowBottomSheet.dart';
import 'BottomSheets/LendBottomSheet.dart';

class SetupWizardScreen extends StatefulWidget {
  const SetupWizardScreen({super.key});

  @override
  State<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends State<SetupWizardScreen> {
  TextEditingController fundController = TextEditingController();
  List<Map<String, dynamic>> incomeSources = [];

  @override
  void initState() {
    super.initState();
    _fetchIncomeSources();
    _fetchSavings();
    _fetchDebtLoans();
    _fetchFundValue();
    Future.microtask(() => Provider.of<SettingUpProvider>(context, listen: false).loadInitialBalance());
    Provider.of<IncomeProvider>(context, listen: false);
  }

  Future<void> _fetchFundValue() async {
    String? fundValue = await FundDatabaseHelper().getFundValue();
    setState(() {
      fundController.text = fundValue.isNotEmpty ? fundValue : "";
    });
  }

  Future<void> _saveFundValue() async {
    String fundValue = fundController.text.trim();
    if (fundValue.isNotEmpty) {
      await FundDatabaseHelper().insertOrUpdateFund(fundValue);
    }
  }

  /////////////// fetch Income Sources //////////////////
  double totalIncome = 0;

  Future<void> _fetchIncomeSources() async {
    final data = await IncomeDatabaseHelper().getIncomeSources();
    double sum = 0.0;
    for (var item in data) {
      sum += (item['amount'] as num).toDouble();
    }

    setState(() {
      incomeSources = data;
      totalIncome = sum;
    });
  }

  void _addIncomeSource(Map<String, dynamic> newIncome) async {
    incomeSources = List.from(incomeSources)..add(newIncome);
    await _fetchIncomeSources();
  }

  void _clearAllIncomeSources() async {
    await IncomeDatabaseHelper().deleteAllIncomeSources();
    _fetchIncomeSources();
  }

  /////////////// Savings //////////////////
  Future<void> _fetchSavings() async {
    List<Map<String, dynamic>> fetchedSavings = await SavingsDatabaseHelper().getSavings();
    Provider.of<SettingUpProvider>(context, listen: false).setSavingsList(fetchedSavings);
  }

  void _addSaving(Map<String, dynamic> newSaving) async {
    await SavingsDatabaseHelper().insertSaving(newSaving);
    _fetchSavings();
  }

  void _clearAllSavings() async {
    await SavingsDatabaseHelper().deleteAllSavings();
    _fetchSavings();
  }

  Future<void> _fetchDebtLoans() async {
    final data = await LendAndBorrowDatabaseHelper().getAllTransactions();
    Provider.of<SettingUpProvider>(context, listen: false).setDebtLoans(data);
  }

  Future<void> _addDebtLoan(Map<String, dynamic> newDebtLoan) async {
    await LendAndBorrowDatabaseHelper().insertTransaction(newDebtLoan);
    await _fetchDebtLoans();
  }

  Future<void> _clearAllDebtLoans() async {
    await LendAndBorrowDatabaseHelper().deleteAllTransactions();
    await _fetchDebtLoans();
  }

  @override
  Widget build(BuildContext context) {
    final appColors = Theme.of(context).extension<AppColors>();
    final incomeProvider = Provider.of<IncomeProvider>(context);
    incomeProvider.totalIncome = totalIncome;
    return Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: appColors?.colorAFB,
        appBar: _buildAppBar(appColors!),
        body: Consumer<SettingUpProvider>(builder: (context, settingProvider, child) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.all(15.sp),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTitle(appColors),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6.w),
                      child: CustomInputField(
                        label: "Current Balance".tr(),
                        keyboardType: TextInputType.number,
                        hintText: "",
                        controller: settingProvider.amountController,
                        borderColor: ColorConstants.transparent,
                      ),
                    ),
                    incomeSourcesWidget(context, appColors),
                    SizedBox(height: 15.sp),
                    CustomCardWidget(
                      radius: 12.sp,
                      bgColor: appColors.cardColor,
                      child: CustomInputField(
                        label: "Do you have an emergency fund?".tr(),
                        hintText: "Write the amount (Optional)".tr(),
                        controller: fundController,
                        borderColor: appColors.color5DD,
                        onEditingComplete: () {
                          _saveFundValue();
                          FocusScope.of(context).unfocus();
                        },
                      ),
                    ),
                    SizedBox(height: 15.sp),
                    // TextButton(onPressed: () => _clearAllDebtLoans(), child: Text("Click")),
                    savingsWidget(context, appColors),
                    SizedBox(height: 10.sp),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6.w),
                      child: Text(
                        "Debt and Lones".tr(),
                        style: AppTextStyle().regularText().copyWith(color: appColors.grey054),
                      ),
                    ),
                    SizedBox(height: 10.sp),

                    CustomCardWidget(
                      elevation: 0,
                      bgColor: settingProvider.debtLoans.isEmpty ? Colors.transparent : appColors.cardColor,
                      padding: settingProvider.debtLoans.isEmpty
                          ? EdgeInsets.zero
                          : EdgeInsets.symmetric(vertical: 12.sp, horizontal: 15.sp),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              //   if (!settingProvider.debtLoans.any((d) => d["type"] == "lend"))
                              Expanded(
                                child: CustomAddIconWidget(
                                  bgColor: ColorConstants.blue8E0,
                                  textColor: ColorConstants.whiteColor,
                                  onTap: () {
                                    LendBottomSheet().showLendBottomSheet(context, _addDebtLoan);
                                  },
                                  text: "Lend".tr(),
                                  IconWidget: Container(
                                      margin: EdgeInsetsDirectional.only(start: 10.w),
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle, border: Border.all(color: ColorConstants.whiteColor)),
                                      padding: EdgeInsets.all(2.sp),
                                      child: Icon(Icons.north_east, color: ColorConstants.whiteColor, size: 10.sp)),
                                ),
                              ),
                              SizedBox(width: 15.sp),
                              // if (debtLoans.where((d) => d["type"] == "borrow").length <= 1)
                              //if (!settingProvider.debtLoans.any((d) => d["type"] == "borrow"))
                              Expanded(
                                child: CustomAddIconWidget(
                                  textColor: appColors.blackColor,
                                  onTap: () => BorrowBottomSheet().showBorrowBottomSheet(context, _addDebtLoan),
                                  text: "Borrow".tr(),
                                  bgColor: appColors.whiteColor,
                                  IconWidget: Container(
                                      margin: EdgeInsetsDirectional.only(start: 10.w),
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle, border: Border.all(color: appColors.blackColor)),
                                      padding: EdgeInsets.all(2.sp),
                                      child: Icon(Icons.south_west, color: appColors.blackColor, size: 10.sp)),
                                ),
                              ),
                            ],
                          ),
                          if (settingProvider.debtLoans.any((d) => d["type"] == "lend" && d["type"] == "borrow"))
                            SizedBox(
                              height: 10.h,
                            ),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: settingProvider.debtLoans.length,
                            itemBuilder: (context, index) {
                              final debt = settingProvider.debtLoans[index];
                              return Column(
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
                                                style: AppTextStyle()
                                                    .regularText()
                                                    .copyWith(fontSize: 12.sp, color: ColorConstants.grey937),
                                              ),
                                            ),
                                            SizedBox(width: 5.sp),
                                            Visibility(
                                              visible: debt["type"] == "lend",
                                              child: Padding(
                                                padding: EdgeInsets.only(top: 2.h),
                                                child: Icon(Icons.circle, size: 8.sp, color: appColors?.color5DD),
                                              ),
                                            ),
                                            SizedBox(width: 5.sp),
                                            Visibility(
                                              visible: debt["type"] == "lend",
                                              child: Container(
                                                padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 4.sp),
                                                decoration: BoxDecoration(
                                                  color: ColorConstants.greenColor.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(8.sp),
                                                ),
                                                child: Text(
                                                  _calculateDaysRemainingFromSelectedDay(debt["selected_day"]),
                                                  style: AppTextStyle().regularText().copyWith(
                                                      color: ColorConstants.greenColor.withOpacity(0.8),
                                                      fontSize: 11.sp),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 10.sp),
                                      Text(_formatDate(debt["due_date"]),
                                          // debt["due_date"].substring(0, 10) ?? "No Date",
                                          style: AppTextStyle()
                                              .lightText()
                                              .copyWith(color: appColors?.grey280, fontSize: 12.sp)),
                                    ],
                                  ),
                                  SizedBox(height: 10.sp),
                                  Row(
                                    children: [
                                      Text("Paid".tr(),
                                          style: AppTextStyle().regularText().copyWith(
                                              fontSize: 12.sp, fontWeight: FontWeight.w400, color: appColors.grey151)),
                                      SizedBox(width: 5.sp),
                                      FormattedAmountWidget(
                                        amount: debt["installment_amount"],
                                        textColor: ColorConstants.blue8E0,
                                      ),
                                      Flexible(
                                          child: Padding(
                                        padding: EdgeInsets.only(top: 3.h),
                                        child: CustomProgressIndicator(
                                            value: debt["installment_amount"] / debt["totalAmount"]),
                                      )),
                                      FormattedAmountWidget(amount: debt["totalAmount"]),
                                      SizedBox(width: 5.sp),
                                      Text("Total".tr(),
                                          style: AppTextStyle()
                                              .lightText()
                                              .copyWith(fontSize: 12.sp, color: appColors?.grey151)),
                                    ],
                                  ),
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                  if (index < settingProvider.debtLoans.length - 1)
                                    Divider(color: ColorConstants.grey7EB)
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 15.sp),
                    _buildSetupButton(context),
                    SizedBox(height: 15.sp),
                  ],
                ),
              ),
            ),
          );
        }));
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

  Widget savingsWidget(BuildContext context, AppColors? appColor) {
    return Consumer<SettingUpProvider>(
      builder: (context, savingsProvider, child) {
        if (savingsProvider.savingsList.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Savings".tr(),
                  style: AppTextStyle().regularText().copyWith(fontWeight: FontWeight.w500, color: appColor?.grey054),
                ),
                SizedBox(height: 5.h),
                CustomAddIconWidget(
                  onTap: () => AddGoalBottomSheet().showAddGoalBottomSheet(context, _addSaving),
                  text: "Add Savings".tr(),
                  bgColor: appColor?.whiteColor,
                  textColor: appColor?.blackColor,
                  IconWidget: Icon(Icons.add),
                ),
              ],
            ),
          );
        }

        return CustomCardWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Savings".tr(),
                style: AppTextStyle().regularText().copyWith(
                      fontWeight: FontWeight.w500,
                      color: appColor?.grey054,
                    ),
              ),
              SizedBox(height: 10.h),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: savingsProvider.savingsList.length,
                itemBuilder: (context, index) {
                  final saving = savingsProvider.savingsList[index];

                  final String title = saving["title"]?.toString() ?? "Untitled";
                  final double currentAmount =
                      (saving["currentAmount"] is num) ? saving["currentAmount"].toDouble() : 0.0;
                  final double goalAmount = (saving["goalAmount"] is num) ? saving["goalAmount"].toDouble() : 1.0;
                  final String startDateStr = saving["startDate"] ?? "";
                  final String endDateStr = saving["endDate"] ?? "";

                  DateTime? startDate;
                  DateTime? endDate;

                  try {
                    if (startDateStr.isNotEmpty) startDate = DateTime.parse(startDateStr);
                  } catch (_) {}
                  try {
                    if (endDateStr.isNotEmpty) endDate = DateTime.parse(endDateStr);
                  } catch (_) {}

                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: AppTextStyle().regularText().copyWith(
                                fontSize: 14.sp,
                                color: appColor?.grey563,
                              ),
                        ),
                        SizedBox(height: 8.h),
                        Row(
                          children: [
                            FormattedAmountWidget(amount: currentAmount, textColor: ColorConstants.blue8E0),
                            SizedBox(width: 4.w),
                            Text(
                              startDate != null ? DateFormat("MMM dd").format(startDate) : "--",
                              style: AppTextStyle().lightText().copyWith(
                                    fontSize: 12.sp,
                                    color: appColor?.grey085,
                                  ),
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: CustomProgressIndicator(
                                  value: goalAmount != 0 ? currentAmount / goalAmount : 0.0,
                                ),
                              ),
                            ),
                            FormattedAmountWidget(amount: goalAmount),
                            SizedBox(width: 4.w),
                            Text(
                              DateFormat("MMM dd").format(endDate ?? DateTime.now()),
                              style: AppTextStyle().lightText().copyWith(
                                    fontSize: 12.sp,
                                    color: appColor?.grey085,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(height: 12.h),
              CustomAddIconWidget(
                onTap: () => AddGoalBottomSheet().showAddGoalBottomSheet(context, _addSaving),
                text: "Add Savings".tr(),
                bgColor: appColor?.whiteColor,
                textColor: appColor?.blackColor,
                IconWidget: Icon(Icons.add),
              ),
            ],
          ),
          bgColor: appColor?.cardColor,
        );
      },
    );
  }

  Widget incomeSourcesWidget(BuildContext context, AppColors? appColor) {
    if (incomeSources.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Income Sources".tr(),
              style: AppTextStyle()
                  .regularText()
                  .copyWith(fontWeight: FontWeight.w500, color: appColor?.grey054, fontSize: 16.sp),
            ),
            SizedBox(height: 5.h),
            CustomAddIconWidget(
              bgColor: appColor?.whiteColor,
              onTap: () => AddIncomeSourceBottomSheet().showAddIncomeSourceBottomSheet(context, _addIncomeSource),
              text: "Add Income Source".tr(),
              textColor: appColor?.blackColor,
              IconWidget: Icon(Icons.add),
            ),
          ],
        ),
      );
    }
    return CustomCardWidget(
      bgColor: appColor?.cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Income Sources".tr(),
                style: AppTextStyle()
                    .regularText()
                    .copyWith(fontWeight: FontWeight.w500, color: appColor?.grey054, fontSize: 16.sp),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Column(
            children: [
              ...incomeSources.map((income) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 5.sp),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleAvatar(
                        backgroundColor: appColor?.colorAFB,
                        radius: 25.r,
                        child: SizedBox(
                          height: 18.h,
                          width: 18.w,
                          child: appAssetImage(
                            AssetsImages.dollarIcon,
                            double.infinity,
                            double.infinity,
                            svgColor: appColor?.grey563,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 7.w),
                          child: Row(
                            children: [
                              SizedBox(width: 8.sp),
                              Flexible(
                                child: Text(
                                  "${income["title"]}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                  style:
                                      AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey937),
                                ),
                              ),
                              SizedBox(width: 5.sp),
                              Icon(Icons.circle, size: 6.sp, color: appColor?.grey2A2),
                              SizedBox(width: 5.sp),
                              Text(
                                "${income["date"]}",
                                style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey085),
                              ),
                            ],
                          ),
                        ),
                      ),
                      FormattedAmountWidget(
                        amount: income["amount"],
                        fontWeight: FontWeight.w600,
                        textColor: appColor?.grey937,
                        fontSize: 16.sp,
                      ),
                    ],
                  ),
                );
              }).toList(),
              SizedBox(height: 10.sp),
              CustomAddIconWidget(
                bgColor: appColor?.whiteColor,
                onTap: () => AddIncomeSourceBottomSheet().showAddIncomeSourceBottomSheet(context, _addIncomeSource),
                text: "Add Income Source".tr(),
                textColor: appColor?.blackColor,
                IconWidget: Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBar(AppColors appColors) {
    return AppBar(
      backgroundColor: appColors.colorAFB,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(15.0),
        child: CircularProgressIndicator(
          strokeWidth: 6.0,
          value: 0.3,
          backgroundColor: ColorConstants.blue8E0,
          color: ColorConstants.green83E,
        ),
      ),
    );
  }

  Widget _buildTitle(AppColors? appColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Setup Wizard".tr(),
            style: AppTextStyle().boldText().copyWith(fontSize: 24.sp, color: appColor?.blackColor)),
        SizedBox(height: 10.h),
        Text(
          "Let's set up your financial journey step by step.".tr(),
          style: AppTextStyle().regularText().copyWith(color: appColor?.grey563, fontWeight: FontWeight.w400),
        ),
        SizedBox(height: 20.h),
      ],
    );
  }

  Widget _buildSetupButton(BuildContext context) {
    return Consumer<SettingUpProvider>(
      builder: (context, settingProvider, child) {
        return CustomTextButtonWidget(
          text: "Set Up".tr(),
          bgColor: ColorConstants.blue8E0,
          onPressed: () {
            // _clearAllIncomeSources();
            final balance = settingProvider.amountController.text.trim();
            if (balance.isEmpty) {
              showCustomToast("Please enter your current balance.".tr(), ColorConstants.red171);
              return;
            }
            settingProvider.saveBalance();
            Navigator.of(context).pushNamedAndRemoveUntil(
              RouteConstant.setupCompleteScreen,
              (route) => true,
            );
          },
        );
      },
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "No Date".tr();
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yy').format(date); // Example: 21/04/24
    } catch (e) {
      return "Invalid Date".tr();
    }
  }
}
