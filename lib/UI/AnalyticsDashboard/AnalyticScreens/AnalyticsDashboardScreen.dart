import 'package:expenditure_tracking_app/Utils/Constant/AppColors/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Text/TextStyle.dart';
import '../../../Utils/Constant/ColorConstants.dart';
import 'AnalyticTap/AnalyticsDetailsTab.dart';
import 'AnalyticTap/AnalyticsSummaryTab.dart';

class AnalyticsDashboardScreen extends StatefulWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  State<AnalyticsDashboardScreen> createState() => _AnalyticsDashboardScreenState();
}

class _AnalyticsDashboardScreenState extends State<AnalyticsDashboardScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return SafeArea(
      child: Column(
        children: [
          Container(
            padding: EdgeInsetsDirectional.only(bottom: 5.h, start: 15.h),
            child: Column(
              children: [
                Row(
                  children: [
                    _tabButton(appColor!, 0, "Summary"),
                    SizedBox(width: 15.sp),
                    _tabButton(appColor, 1, "Details"),
                  ],
                ),
                SizedBox(
                  height: 5,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: _selectedTab == 0 ? AnalyticsSummaryTab() : AnalyticsDetailsTab(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabButton(AppColors appColor, int index, String label) {
    bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 15.sp),
        decoration: BoxDecoration(
          color: isSelected ? ColorConstants.blue8E0 : appColor.whiteColor,
          borderRadius: BorderRadius.circular(30.sp),
          border: Border.all(color: isSelected ? ColorConstants.blue8E0 : appColor.grey7EB),
        ),
        child: Text(
          label,
          style: AppTextStyle().regularText().copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? ColorConstants.whiteColor : appColor.grey054,
              ),
        ),
      ),
    );
  }
}
