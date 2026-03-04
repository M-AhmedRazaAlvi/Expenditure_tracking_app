import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/AppImages/AppAssetsImage.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Utils/Constant/AssetImages.dart';
import '../../../../Utils/Constant/ColorConstants.dart';

class CustomSummaryDetails extends StatefulWidget {
  const CustomSummaryDetails({super.key});

  @override
  State<CustomSummaryDetails> createState() => _CustomSummaryDetailsState();
}

class _CustomSummaryDetailsState extends State<CustomSummaryDetails> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: ColorConstants.colorAFB,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 14.sp, color: ColorConstants.grey937),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Custom Analytics".tr(),
          style: AppTextStyle().regularText().copyWith(
                fontWeight: FontWeight.w600,
                color: ColorConstants.grey937,
              ),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: EdgeInsetsDirectional.only(end: 12.w),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ColorConstants.grey7EB)),
            child: IconButton(
              icon: Icon(Icons.file_download_outlined, color: ColorConstants.grey563),
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15.w) + EdgeInsets.only(bottom: 10.h),
              decoration: BoxDecoration(color: ColorConstants.whiteColor),
              child: Column(
                children: [
                  SizedBox(height: 10.h),

                  /// 🔹 **Tab Buttons**
                  Row(
                    children: [
                      _tabButton(0, "Summary".tr()),
                      SizedBox(width: 15.sp),
                      _tabButton(1, "Details".tr()),
                    ],
                  ),
                ],
              ),
            ),

            /// 🔹 **Tab Content**
            Expanded(
              child: SingleChildScrollView(
                child: _selectedTab == 0 ? CustomSummaryTap() : CustomDetailsTap(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(int index, String label) {
    bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.sp),
        decoration: BoxDecoration(
          color: isSelected ? ColorConstants.blue8E0 : ColorConstants.whiteColor,
          borderRadius: BorderRadius.circular(30.sp),
          border: Border.all(color: ColorConstants.grey7EB),
        ),
        child: Text(
          label,
          style: AppTextStyle().regularText().copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : ColorConstants.grey054,
              ),
        ),
      ),
    );
  }
}

class CustomSummaryTap extends StatelessWidget {
  final List<Map<String, dynamic>> _transactions = [
    {"month": "April", "date": "4/4/24", "amount": 50},
    {"month": "August", "date": "4/8/24", "amount": 20},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Travel".tr(),
                style: AppTextStyle().mediumText().copyWith(
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.blackColor,
                    ),
              ),
              Text(
                "Mar 6, 2024 To Dec 6, 2024".tr(),
                style: AppTextStyle().lightText().copyWith(color: ColorConstants.grey828, fontSize: 12.sp),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _transactions.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _transactions.length,
                  itemBuilder: (context, index) {
                    return _buildTransactionCard(_transactions[index]);
                  },
                )
              : Center(
                  child: Text(
                    "No transactions available".tr(),
                    style: AppTextStyle().regularText(),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                  height: 20.h,
                  width: 20.w,
                  child: appAssetImage(AssetsImages.tickets, double.infinity, double.infinity,
                      svgColor: ColorConstants.grey563)),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  "Tickets  • ${transaction["date"]}",
                  style: AppTextStyle().regularText().copyWith(color: ColorConstants.grey563),
                ),
              ),
              Text(
                "${transaction["amount"]}",
                style: AppTextStyle().regularText().copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: ColorConstants.blackColor,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomDetailsTap extends StatelessWidget {
  final List<Map<String, dynamic>> _transactions = [
    {"month": "April", "date": "4/4/24", "amount": 50},
    {"month": "August", "date": "4/8/24", "amount": 20},
    {"month": "October", "date": "20/10/24", "amount": 100},
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Travel".tr(),
                style: AppTextStyle().mediumText().copyWith(
                      fontWeight: FontWeight.w600,
                      color: ColorConstants.blackColor,
                    ),
              ),
              Text(
                "Mar 6, 2024 To Dec 6, 2024".tr(),
                style: AppTextStyle().lightText().copyWith(color: ColorConstants.grey828, fontSize: 12.sp),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _transactions.isNotEmpty
              ? ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _transactions.length,
                  itemBuilder: (context, index) {
                    return _buildTransactionCard(_transactions[index]);
                  },
                )
              : Center(
                  child: Text(
                    "No transactions available".tr(),
                    style: AppTextStyle().regularText(),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (transaction.containsKey("month")) ...[
            Text(
              transaction["month"],
              style: AppTextStyle().mediumText().copyWith(
                    fontSize: 12.sp,
                    color: ColorConstants.grey937,
                  ),
            ),
            SizedBox(height: 10.h),
          ],
          Row(
            children: [
              SizedBox(
                  height: 20.h,
                  width: 20.w,
                  child: appAssetImage(AssetsImages.tickets, double.infinity, double.infinity,
                      svgColor: ColorConstants.grey563)),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  "Tickets  • ${transaction["date"]}",
                  style: AppTextStyle().regularText().copyWith(color: ColorConstants.grey563),
                ),
              ),
              Text(
                "${transaction["amount"]}",
                style: AppTextStyle().regularText().copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: ColorConstants.blackColor,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
