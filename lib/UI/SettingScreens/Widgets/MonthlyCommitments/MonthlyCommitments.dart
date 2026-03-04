import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Services/SettingServices/MonthlyCommitmentsDatabaseHelper/MonthlyCommitmentsDatabaseHelper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CommonWidget/CustomRowIconText.dart';
import '../../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../../Components/ShowCustomToast/ShowCustomToast.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/AssetImages.dart';
import '../../../../Utils/Constant/ColorConstants.dart';
import 'AddMonthlyCommitment.dart';

class MonthlyCommitments extends StatefulWidget {
  const MonthlyCommitments({super.key});

  @override
  State<MonthlyCommitments> createState() => _MonthlyCommitmentsState();
}

class _MonthlyCommitmentsState extends State<MonthlyCommitments> {
  List<MonthlyCommitmentsModel> monthlyCommitmentsList = [];
  double _totalAmount = 0;
  DateTime? _startDate;
  DateTime? _endDate;
  int _daysLeft = 0;

  @override
  void initState() {
    super.initState();
    loadIncomeData();
  }

  Future<void> loadIncomeData() async {
    final data = await MonthlyCommitmentsDbHelper().getCommitments();

    double totalAmount = 0;
    List<DateTime> dateList = [];

    for (final income in data) {
      totalAmount += double.tryParse(income.amount) ?? 0;
      final day = int.tryParse(income.day);
      if (day != null) {
        final now = DateTime.now();
        final incomeDate = DateTime(now.year, now.month, day);
        dateList.add(incomeDate);
      }
    }
    dateList.sort((a, b) => a.compareTo(b));
    final earliest = dateList.isNotEmpty ? dateList.first : null;
    final latest = dateList.isNotEmpty ? dateList.last : null;
    final now = DateTime.now();
    final daysLeft = latest != null ? latest.difference(now).inDays : 0;

    setState(() {
      monthlyCommitmentsList = data;
      _totalAmount = totalAmount;
      _startDate = earliest;
      _endDate = latest;
      _daysLeft = daysLeft < 0 ? 0 : daysLeft;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(
        title: "Monthly Commitments".tr(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              monthlyCommitmentsList.isNotEmpty
                  ? Expanded(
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
                                      context.watch<ThemeProvider>().isDarkMode
                                          ? appColor!.green6FF
                                          : Colors.transparent,
                                      BlendMode.srcOver),
                                ),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        children: [
                                          _colorWidget("Total Monthly Commitments".tr(), ColorConstants.green7EC,
                                              ColorConstants.grey563),
                                          Text(
                                            _totalAmount.toStringAsFixed(0),
                                            style: AppTextStyle().regularText().copyWith(
                                                fontSize: 36.sp, fontWeight: FontWeight.w600, color: appColor?.grey937),
                                          ),
                                        ],
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            height: 60.h,
                                            width: 60.w,
                                            child: appAssetImage(
                                              AssetsImages.happyPerson,
                                              double.infinity,
                                              double.infinity,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            _startDate != null ? DateFormat('d/MM/yy').format(_startDate!) : "-",
                                            style: AppTextStyle()
                                                .regularText()
                                                .copyWith(fontSize: 12.sp, color: appColor?.grey563),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                                            child: CircleAvatar(
                                              backgroundColor: ColorConstants.blue8E0,
                                              radius: 5,
                                            ),
                                          ),
                                          Text(
                                            _endDate != null ? DateFormat('d/MM/yy').format(_endDate!) : "-",
                                            style: AppTextStyle()
                                                .regularText()
                                                .copyWith(fontSize: 12.sp, color: appColor?.grey563),
                                          ),
                                        ],
                                      ),
                                      Text(
                                        "$_daysLeft " "Days Left".tr(),
                                        style: AppTextStyle()
                                            .regularText()
                                            .copyWith(fontSize: 12.sp, color: appColor?.grey563),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 20.h,
                            ),
                            ListView.separated(
                              itemCount: monthlyCommitmentsList.length,
                              shrinkWrap: true,
                              separatorBuilder: (_, __) => SizedBox(height: 10.h),
                              itemBuilder: (context, index) {
                                final income = monthlyCommitmentsList[index];
                                return CustomRowIconText(
                                  onTap: () async {
                                    final result = await Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => AddMonthlyCommitment(
                                          isEdit: true,
                                          commitmentsModel: income,
                                        ),
                                      ),
                                    );
                                    if (result == 'updated' || result == 'deleted') {
                                      await loadIncomeData();
                                      (result == "updated")
                                          ? showCustomToast(
                                              "Commitment updated successfully".tr(), ColorConstants.green981)
                                          : showCustomToast(
                                              "Commitment deleted successfully".tr(), ColorConstants.red171);
                                    }
                                  },
                                  image: income.icon,
                                  text: income.name.contains('/')
                                      ? income.name.split('/').last.trim()
                                      : income.name, // sub category
                                  iconWidget: Row(
                                    children: [
                                      _colorWidget(
                                          "Day ${income.day}", ColorConstants.green7EC, ColorConstants.grey563),
                                      SizedBox(width: 5.w),
                                      _colorWidget(income.amount, ColorConstants.color7F3, ColorConstants.red626),
                                      SizedBox(width: 5.w),
                                      Icon(Icons.arrow_forward_ios, size: 14.sp, color: ColorConstants.grey5DB),
                                    ],
                                  ),
                                );
                              },
                            ),
                            SizedBox(
                              height: 20.h,
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        Container(
                          height: 256.h,
                          width: 256.w,
                          child: appAssetImage(
                            AssetsImages.happyPerson,
                            double.infinity,
                            double.infinity,
                          ),
                        ),
                        Text("No Monthly Commitments".tr(),
                            textAlign: TextAlign.center,
                            style: AppTextStyle().boldText().copyWith(fontSize: 30.sp, color: appColor?.grey937)),
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 15.h),
                          child: Text(
                            "Monthly commitments are recurring expenses like bills, subscriptions, or payments. Start adding them to track and manage your regular financial obligations."
                                .tr(),
                            textAlign: TextAlign.center,
                            style: AppTextStyle().lightText().copyWith(color: appColor?.grey563),
                          ),
                        ),
                      ],
                    ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 15.h),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomTextButtonWidget(
                        text: "Add Commitments".tr(),
                        bgColor: ColorConstants.blue8E0,
                        textColor: ColorConstants.whiteColor,
                        onPressed: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AddMonthlyCommitment(isEdit: false),
                            ),
                          );
                          if (result == 'added') {
                            await loadIncomeData();
                            showCustomToast("Add commitment successfully".tr(), ColorConstants.green981);
                          }
                        },
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(start: 10.w, top: 3.h),
                          child: Icon(Icons.add, color: ColorConstants.whiteColor),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorWidget(String title, Color bgColor, Color textColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6.h), color: bgColor),
      child: Text(
        title,
        style: AppTextStyle().lightText().copyWith(fontSize: 10.sp, color: textColor),
      ),
    );
  }
}
