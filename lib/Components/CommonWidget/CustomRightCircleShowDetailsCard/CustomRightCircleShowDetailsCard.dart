import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../CircularIndicator/MultipleCircularIndicator.dart';
import '../../Text/TextStyle.dart';

class CustomRightCircleShowDetailsCard extends StatelessWidget {
  final List<double> percentages;
  final List<Color> colors;
  final String centerText;
  final String centerValue;
  final Widget? dateWidget;
  final List<Map<String, dynamic>> summaryData;

  const CustomRightCircleShowDetailsCard({
    super.key,
    required this.percentages,
    required this.colors,
    required this.centerText,
    required this.centerValue,
    required this.summaryData,
    this.dateWidget,
  });

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 15.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: summaryData.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 6.h),
                      child: _buildRowText(
                        summaryData[index]["color"] as Color,
                        summaryData[index]["label"] as String,
                        summaryData[index]["value"] as String,
                        appColor!,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: 20.w),
              Expanded(
                child: MultiColorCircularIndicator(
                  percentages: percentages,
                  colors: colors,
                  radius: 50.0,
                  lineWidth: 15.0,
                  text: centerText,
                  all: centerValue,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 10.h,
          )
        ],
      ),
    );
  }

  /// 🔹 **Row Text Widget**
  Widget _buildRowText(Color color, String text, String amount, AppColors appColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: color,
              radius: 5.r,
            ),
            SizedBox(width: 10.w),
            Text(
              text,
              style: AppTextStyle().lightText().copyWith(fontSize: 12.sp, color: appColor.grey467),
            ),
          ],
        ),
        Text(
          amount,
          style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor.grey467),
        ),
      ],
    );
  }
}
