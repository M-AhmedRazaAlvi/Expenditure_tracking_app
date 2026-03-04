import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/UI/Savings/Widget/SavingAddGoalBottomSheet.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../Components/AppImages/AppAssetsImage.dart';
import '../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../Components/CircularIndicator/CustomProgressIndicator.dart';
import '../../../Utils/Constant/AssetImages.dart';
import '../../Components/CommonWidget/CustomNoDataWidget.dart';
import '../../Components/CommonWidget/ProgressDetailsWidget.dart';
import '../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../Services/SetupDatabaseHelper/SavingsDatabaseHelper.dart';
import '../../Utils/Constant/AppColors/AppColors.dart';
import 'Widget/SavingTransferBottomSheet.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  @override
  void initState() {
    super.initState();
    _fetchSavings();
  }

  Future<void> _fetchSavings() async {
    List<Map<String, dynamic>> fetchedSavings = await SavingsDatabaseHelper().getSavings();
    Provider.of<SettingUpProvider>(context, listen: false).setSavingsList(fetchedSavings);
  }

  void _saveSaving(Map<String, dynamic> saving, {bool isEdit = false}) async {
    if (isEdit && saving['id'] != null) {
      await SavingsDatabaseHelper().updateSaving(saving['id'], saving);
    } else {
      await SavingsDatabaseHelper().insertSaving(saving);
    }
    _fetchSavings();
  }

  List recodingData = [
    {"text": "Car", "date": "1/12/24", "amount": "7000"},
    {"text": "Car", "date": "1/12/24", "amount": "7000"},
  ];

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(
        title: "Savings".tr(),
      ),
      body: SafeArea(child: Consumer<SettingUpProvider>(builder: (context, settingUpProvider, _) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.only(top: 10.h),
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AssetsImages.image3),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                          context.watch<ThemeProvider>().isDarkMode ? appColor!.green6FF : Colors.transparent,
                          BlendMode.srcOver),
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6.h), color: ColorConstants.green7EC),
                                child: Text(
                                  "Total Savings".tr(),
                                  style: AppTextStyle()
                                      .lightText()
                                      .copyWith(fontSize: 10.sp, color: ColorConstants.grey563),
                                ),
                              ),
                              Text(
                                "${settingUpProvider.totalSavings.toStringAsFixed(0)}",
                                style: AppTextStyle()
                                    .regularText()
                                    .copyWith(fontSize: 36.sp, fontWeight: FontWeight.w600, color: appColor?.grey937),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    _showEditSavingsDialog(context, settingUpProvider.totalSavings);
                                  },
                                  child: Container(
                                    height: 16.h,
                                    width: 16.w,
                                    child: appAssetImage(
                                      AssetsImages.editIcon,
                                      double.infinity,
                                      double.infinity,
                                      svgColor: appColor?.blackColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  height: 47.h,
                                  width: 47.w,
                                  child: appAssetImage(
                                    AssetsImages.happyPerson,
                                    double.infinity,
                                    double.infinity,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, size: 14.sp, color: appColor?.grey563),
                          SizedBox(
                            width: 7.w,
                          ),
                          Expanded(
                            child: Text(
                              "If you already have savings, enter the total amount here so we can add your new savings."
                                  .tr(),
                              style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: appColor?.grey937),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                _buildStatCard("Emergency".tr()),
                SizedBox(height: 10.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomTextButtonWidget(
                            text: "Add Goal".tr(),
                            textColor: ColorConstants.whiteColor,
                            borderColor: ColorConstants.blue8E0,
                            bgColor: ColorConstants.blue8E0,
                            onPressed: () {
                              SavingAddGoalBottomSheet().showSavingAddGoalBottomSheet(context, false, _saveSaving);
                            },
                            child: Icon(
                              Icons.add,
                              color: ColorConstants.whiteColor,
                            )),
                      ),
                      SizedBox(
                        width: 15.w,
                      ),
                      Expanded(
                        child: CustomTextButtonWidget(
                            text: "Transfer".tr(),
                            textColor: ColorConstants.grey054,
                            borderColor: ColorConstants.color5DD,
                            bgColor: ColorConstants.whiteColor,
                            onPressed: () {
                              SavingTransferBottomSheet()
                                  .showSavingTransferBottomSheet(context, settingUpProvider.savingsList, _fetchSavings);
                            },
                            child: Container(
                              margin: EdgeInsetsDirectional.only(start: 10.w),
                              decoration: BoxDecoration(
                                  color: ColorConstants.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: ColorConstants.grey054, width: 2)),
                              child: Icon(
                                Icons.arrow_forward,
                                color: ColorConstants.grey054,
                              ),
                            )),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Consumer<SettingUpProvider>(
                  builder: (context, savingsProvider, child) {
                    return CustomCardWidget(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Savings Goals".tr(),
                            style: AppTextStyle().mediumText().copyWith(
                                  fontSize: 16.sp,
                                  color: appColor?.grey937,
                                ),
                          ),
                          SizedBox(height: 8.h),
                          savingsProvider.savingsList.isEmpty
                              ? Center(child: CustomNoDataWidget())
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: savingsProvider.savingsList.length,
                                  itemBuilder: (context, index) {
                                    final saving = savingsProvider.savingsList[index];

                                    final String title = saving["title"]?.toString() ?? "Untitled";
                                    final double currentAmount =
                                        (saving["currentAmount"] is num) ? saving["currentAmount"].toDouble() : 0.0;
                                    final double goalAmount = (saving["goalAmount"] is num && saving["goalAmount"] != 0)
                                        ? saving["goalAmount"].toDouble()
                                        : 1.0;

                                    final double progress = currentAmount / goalAmount;
                                    final int percent = (progress * 100).round();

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

                                    return InkWell(
                                      onTap: () {
                                        SavingAddGoalBottomSheet().showSavingAddGoalBottomSheet(
                                          context,
                                          true,
                                          _saveSaving,
                                          existingSaving: saving,
                                        );
                                      },
                                      child: Padding(
                                        padding: EdgeInsets.only(bottom: 12.h),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              title,
                                              style: AppTextStyle()
                                                  .mediumText()
                                                  .copyWith(color: appColor?.grey563, fontSize: 14.sp),
                                            ),

                                            // Date Row
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  startDate != null ? DateFormat("MMM dd").format(startDate) : "--",
                                                  style: AppTextStyle()
                                                      .lightText()
                                                      .copyWith(color: appColor?.grey151, fontSize: 12.sp),
                                                ),
                                                Text(
                                                  endDate != null ? DateFormat("MMM dd").format(endDate) : "--",
                                                  style: AppTextStyle()
                                                      .lightText()
                                                      .copyWith(color: appColor?.grey151, fontSize: 12.sp),
                                                ),
                                              ],
                                            ),

                                            SizedBox(height: 8.h),
                                            CustomProgressIndicator(
                                              padding: EdgeInsets.zero,
                                              value: progress,
                                              valueColor:
                                                  percent >= 100 ? ColorConstants.red444 : ColorConstants.blue8E0,
                                              bgColor: appColor?.greyCF0,
                                            ),
                                            SizedBox(height: 8.h),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  "${currentAmount.toStringAsFixed(0)}",
                                                  style: AppTextStyle().regularText().copyWith(
                                                        color: percent >= 100
                                                            ? ColorConstants.red444
                                                            : ColorConstants.blue8E0,
                                                        fontSize: 14.sp,
                                                      ),
                                                ),
                                                RichText(
                                                  text: TextSpan(
                                                    style: AppTextStyle()
                                                        .lightText()
                                                        .copyWith(fontSize: 10.sp, color: appColor?.grey563),
                                                    children: [
                                                      TextSpan(text: "($percent% "),
                                                      TextSpan(text: "Completed)".tr()),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  "${goalAmount.toStringAsFixed(0)}",
                                                  style: AppTextStyle()
                                                      .regularText()
                                                      .copyWith(fontSize: 14.sp, color: appColor?.grey151),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 10.h),
                                            Container(
                                              width: double.infinity,
                                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                                              decoration: BoxDecoration(
                                                color:
                                                    percent >= 100 ? ColorConstants.color7F3 : ColorConstants.green7EC,
                                                borderRadius: BorderRadius.circular(8.r),
                                              ),
                                              child: percent >= 100
                                                  ? Text(
                                                      "You're 100% to your target!".tr(),
                                                      style: AppTextStyle()
                                                          .lightText()
                                                          .copyWith(fontSize: 10.sp, color: ColorConstants.red74D),
                                                    )
                                                  : RichText(
                                                      text: TextSpan(
                                                        style: AppTextStyle()
                                                            .lightText()
                                                            .copyWith(fontSize: 10.sp, color: ColorConstants.grey828),
                                                        children: [
                                                          TextSpan(text: "You're".tr()),
                                                          TextSpan(text: " $percent% "),
                                                          TextSpan(text: "to your target! Keep saving!".tr()),
                                                        ],
                                                      ),
                                                    ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ],
                      ),
                    );
                  },
                ),
                // CustomCardWidget(
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       Text("Recordings".tr(),
                //           style: AppTextStyle().regularText().copyWith(fontSize: 18.sp, color: appColor?.grey828)),
                //       SizedBox(height: 10.h),
                //       ListView.builder(
                //         itemCount: recodingData.length,
                //         shrinkWrap: true,
                //         physics: NeverScrollableScrollPhysics(), // Prevents inner scrolling
                //         itemBuilder: (context, entryIndex) {
                //           final item = recodingData[entryIndex]; // Access each entry
                //
                //           return Padding(
                //             padding: EdgeInsets.symmetric(vertical: 5.h),
                //             child: Row(
                //               children: [
                //                 Container(
                //                   margin: EdgeInsetsDirectional.only(end: 20.w),
                //                   padding: EdgeInsets.all(6.w),
                //                   decoration: BoxDecoration(shape: BoxShape.circle, color: appColor?.colorAFB),
                //                   child: appAssetImage(AssetsImages.dollarIcon, 18.h, 18.w,
                //                       svgColor: appColor?.blackColor),
                //                 ),
                //                 Expanded(
                //                   child: Row(
                //                     children: [
                //                       Text(item["text"],
                //                           style: AppTextStyle()
                //                               .regularText()
                //                               .copyWith(fontSize: 14.sp, color: appColor?.grey937)),
                //                       Padding(
                //                         padding: EdgeInsets.symmetric(horizontal: 10.sp),
                //                         child: CircleAvatar(
                //                           radius: 5.r,
                //                           backgroundColor: appColor?.grey5DB,
                //                         ),
                //                       ),
                //                       Text(item["date"],
                //                           style: AppTextStyle().lightText().copyWith(
                //                                 fontSize: 12.sp,
                //                                 color: appColor?.grey563,
                //                               )),
                //                     ],
                //                   ),
                //                 ),
                //                 Text("${item["amount"]}",
                //                     style: AppTextStyle()
                //                         .lightText()
                //                         .copyWith(fontWeight: FontWeight.w600, color: appColor?.grey937)),
                //               ],
                //             ),
                //           );
                //         },
                //       ),
                //     ],
                //   ),
                // )
              ],
            ),
          ),
        );
      })),
    );
  }

  void _showEditSavingsDialog(BuildContext context, double currentValue) {
    final TextEditingController _controller = TextEditingController(text: currentValue.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Total Savings"),
          content: TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Enter new total savings",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                final newAmount = double.tryParse(_controller.text.trim());
                if (newAmount != null) {
                  _updateTotalSavings(context, newAmount);
                  Navigator.of(context).pop();
                }
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _updateTotalSavings(BuildContext context, double newAmount) async {
    final settingUpProvider = Provider.of<SettingUpProvider>(context, listen: false);

    final existingSavings = await SavingsDatabaseHelper().getSavings();

    if (existingSavings.isNotEmpty) {
      final firstSaving = Map<String, dynamic>.from(existingSavings.first);
      firstSaving['currentAmount'] = newAmount;

      await SavingsDatabaseHelper().updateSaving(firstSaving['id'], firstSaving);
    } else {
      await SavingsDatabaseHelper().insertSaving({'currentAmount': newAmount});
    }

    final updatedSavings = await SavingsDatabaseHelper().getSavings();
    settingUpProvider.setSavingsList(updatedSavings);
  }

  Widget _buildStatCard(String title) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
      margin: EdgeInsets.symmetric(horizontal: 5.w),
      decoration: BoxDecoration(
        color: ColorConstants.color2F2,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: ColorConstants.grey563),
          ),
          SizedBox(
            height: 6.h,
          ),
          ProgressDetailsWidget(
            amount: "720",
            textColor: ColorConstants.blue8E0,
            startDate: "",
            startDateColor: ColorConstants.grey151,
            TotalAmount: "2000",
            endDate: "",
            progressValue: 0.33,
          ),
          SizedBox(
            height: 6.h,
          ),
          // CustomNoDataWidget(),
        ],
      ),
    );
  }
}
