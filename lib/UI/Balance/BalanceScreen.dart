import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/CommonWidget/CustomCardWidget.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:expenditure_tracking_app/UI/Balance/Widget/WhatIsBalanceBottomSheet.dart';
import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../Components/AppImages/AppAssetsImage.dart';
import '../../Components/Button/CustomTextButtonWidget.dart';
import '../../Components/CommonWidget/CustomContainerWidget.dart';
import '../../Components/CommonWidget/CustomNoDataWidget.dart';
import '../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../Components/Text/FormattedAmountWidget.dart';
import '../../Provider/SettingUpProvider/SettingUpProvider.dart';
import '../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../Services/BalanceDatabaseHelper/BalanceDatabaseHelper.dart';
import '../../Utils/Constant/AppColors/AppColors.dart';
import '../../Utils/Constant/AssetImages.dart';
import 'Widget/AddIncomeBottomSheet.dart';
import 'Widget/TransferBottomSheet.dart';

class BalanceScreen extends StatefulWidget {
  const BalanceScreen({super.key});

  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  List<Map<String, dynamic>> _incomeData = [];

  Future<void> _loadIncomeData() async {
    final data = await BalanceDatabaseHelper().fetchAllIncome();
    setState(() {
      _incomeData = data;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadIncomeData();
  }

  double _calculateTotalRecurringIncome() {
    double total = 0.0;
    for (var item in _incomeData) {
      double amount = double.tryParse(item["amount"].toString()) ?? 0.0;
      total += amount;
    }
    return total;
  }

  List historyList = [
    // {"text": "Additional income", "date": "19/12/24", "amount": "500"},
    // {"text": "Salary", "date": "1/12/24", "amount": "3000"},
  ];

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(
        title: "Balance".tr(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 20.h),
                Consumer<SettingUpProvider>(builder: (context, settingUpProvider, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatCard(appColor!, "Balance".tr(), double.parse(settingUpProvider.amountController.text),
                          true, context, () {
                        _showEditBalanceDialog(context);
                      }),
                      //  _buildStatCard(appColor, "Fixed Income".tr(), _calculateTotalRecurringIncome(), false, context),
                      Consumer<SettingUpProvider>(
                        builder: (context, settingUpProvider, _) {
                          return _buildStatCard(
                            appColor,
                            "Fixed Income",
                            double.tryParse(settingUpProvider.fixedIncome) ?? 0.0,
                            false,
                            context,
                            () {
                              _showEditFixedIncomeDialog(context, settingUpProvider);
                            },
                          );
                        },
                      )
                    ],
                  );
                }),
                SizedBox(height: 20.h),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextButtonWidget(
                          text: "Add Income".tr(),
                          textColor: ColorConstants.whiteColor,
                          borderColor: ColorConstants.blue8E0,
                          bgColor: ColorConstants.blue8E0,
                          onPressed: () {
                            AddIncomeBottomSheet().showAddIncomeBottomSheet(context, _loadIncomeData);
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
                          textColor: appColor?.grey054,
                          borderColor: appColor?.color5DD,
                          bgColor: appColor?.whiteColor,
                          onPressed: () {
                            final savingsList = Provider.of<SettingUpProvider>(context, listen: false).savingsList;
                            TransferBottomSheet().showTransferBottomSheet(context, savingsList, _loadIncomeData);
                          },
                          child: Container(
                            margin: EdgeInsetsDirectional.only(start: 10.w),
                            decoration: BoxDecoration(
                                color: ColorConstants.transparent,
                                shape: BoxShape.circle,
                                border: Border.all(color: appColor!.grey054, width: 2)),
                            child: Icon(
                              Icons.arrow_forward,
                              color: appColor.grey054,
                            ),
                          )),
                    ),
                  ],
                ),
                SizedBox(height: 15.h),
                CustomCardWidget(
                  elevation: 0,
                  radius: 12.r,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Recurring Income".tr(),
                          style: AppTextStyle().mediumText().copyWith(color: appColor.grey828)),
                      SizedBox(height: 5.h),
                      _incomeData.isEmpty
                          ? Center(child: CustomNoDataWidget())
                          : ListView.builder(
                              itemCount: _incomeData.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                final item = _incomeData[index];
                                return InkWell(
                                  onTap: () {
                                    AddIncomeBottomSheet()
                                        .showAddIncomeBottomSheet(context, _loadIncomeData, incomeData: item);
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(vertical: 8.h),
                                    child: Row(
                                      children: [
                                        Container(
                                          margin: EdgeInsetsDirectional.only(end: 20.w),
                                          padding: EdgeInsets.all(6.w),
                                          decoration: BoxDecoration(shape: BoxShape.circle, color: appColor.colorAFB),
                                          child: appAssetImage(AssetsImages.dollarIcon, 18.h, 18.w,
                                              svgColor: appColor.blackColor),
                                        ),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  item["category"],
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: AppTextStyle()
                                                      .regularText()
                                                      .copyWith(fontSize: 14.sp, color: appColor.grey937),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.symmetric(horizontal: 8.sp),
                                                child: CircleAvatar(radius: 3.r, backgroundColor: appColor.grey5DB),
                                              ),
                                              Text(DateFormat('dd/MM').format(DateTime.parse(item["date"])),
                                                  style: AppTextStyle()
                                                      .lightText()
                                                      .copyWith(fontSize: 12.sp, color: appColor.grey563)),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 5.w),
                                        Text(item["amount"] ?? 0,
                                            style: AppTextStyle()
                                                .lightText()
                                                .copyWith(fontWeight: FontWeight.w600, color: appColor.grey937)),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
                SizedBox(height: 5.h),
                CustomCardWidget(
                  elevation: 0,
                  radius: 12.r,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text("History".tr(),
                                style: AppTextStyle().mediumText().copyWith(color: appColor.grey828)),
                          ),
                          CustomContainerWidget(
                            child: Row(
                              children: [
                                Text("All".tr(), style: AppTextStyle().lightText().copyWith(color: appColor.grey054)),
                                SizedBox(width: 5.w),
                                Icon(Icons.keyboard_arrow_down_sharp, color: appColor.grey054),
                              ],
                            ),
                            padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 6.h),
                            radius: 20.sp,
                            borderColor: appColor.color5DD,
                          ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      historyList.isEmpty
                          ? Center(child: CustomNoDataWidget())
                          : ListView.builder(
                              itemCount: historyList.length,
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                final item = historyList[index];
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8.h),
                                  child: Row(
                                    children: [
                                      Container(
                                        margin: EdgeInsetsDirectional.only(end: 20.w),
                                        padding: EdgeInsets.all(6.w),
                                        decoration:
                                            BoxDecoration(shape: BoxShape.circle, color: ColorConstants.colorAFB),
                                        child: appAssetImage(AssetsImages.dollarIcon, 18.h, 18.w),
                                      ),
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                item["text"],
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTextStyle()
                                                    .regularText()
                                                    .copyWith(fontSize: 14.sp, color: ColorConstants.grey937),
                                              ),
                                            ),
                                            Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 8.sp),
                                              child: CircleAvatar(radius: 3.r, backgroundColor: ColorConstants.grey5DB),
                                            ),
                                            Text(item["date"],
                                                style: AppTextStyle()
                                                    .lightText()
                                                    .copyWith(fontSize: 12.sp, color: ColorConstants.grey563)),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 5.w),
                                      Text("${item["amount"] ?? "0"}",
                                          style: AppTextStyle()
                                              .lightText()
                                              .copyWith(fontWeight: FontWeight.w600, color: ColorConstants.grey937)),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditBalanceDialog(BuildContext context) {
    final settingProvider = Provider.of<SettingUpProvider>(context, listen: false);
    final TextEditingController _tempController = TextEditingController(text: settingProvider.amountController.text);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Balance"),
          content: TextField(
            controller: _tempController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: "Enter new balance",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                final newBalance = _tempController.text.trim();
                if (newBalance.isNotEmpty) {
                  await settingProvider.setCurrentAmount(double.parse(newBalance));
                }
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showEditFixedIncomeDialog(BuildContext context, SettingUpProvider provider) {
    final controller = TextEditingController(text: provider.fixedIncome);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text("Edit Fixed Income"),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: "Enter new amount"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                await provider.updateFixedIncome(controller.text.trim());
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(
      AppColors appColor, String title, num amount, bool info, BuildContext context, GestureTapCallback? onEditTap) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
        margin: EdgeInsets.symmetric(horizontal: 5.w),
        decoration: BoxDecoration(
          color: ColorConstants.green6FF,
          image: DecorationImage(
            image: AssetImage(AssetsImages.image3),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
                context.watch<ThemeProvider>().isDarkMode ? appColor.green6FF : Colors.transparent, BlendMode.srcOver),
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                      decoration:
                          BoxDecoration(borderRadius: BorderRadius.circular(6.h), color: ColorConstants.green7EC),
                      child: Text(
                        title,
                        style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: ColorConstants.grey563),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    info
                        ? InkWell(
                            onTap: () {
                              WhatIsBalanceBottomSheet().showWhatIsBalanceBottomSheet(context);
                            },
                            child: Icon(Icons.info_outline, size: 14.sp, color: appColor.grey563))
                        : SizedBox(),
                  ],
                ),
                FormattedAmountWidget(
                  amount: amount,
                  fontSize: 32.sp,
                  textColor: appColor.grey937,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
            SizedBox(
              width: 8.w,
            ),
            InkWell(
              onTap: onEditTap,
              child: Container(
                height: 16.h,
                width: 16.w,
                child: appAssetImage(
                  AssetsImages.editIcon,
                  double.infinity,
                  double.infinity,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
