import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../CircularIndicator/MultipleCircularIndicator.dart';
import '../../Text/TextStyle.dart';

class CustomShowDetailsCard extends StatelessWidget {
  final String title;
  final List<double> percentages;
  final List<Color> colors;
  final String centerText;
  final String centerValue;
  final Widget? dateWidget;
  final List<Map<String, dynamic>> summaryData;

  const CustomShowDetailsCard({
    super.key,
    required this.title,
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
    return Card(
      color: appColor?.cardColor,
      margin: EdgeInsets.only(bottom: 15.h),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 15.h, horizontal: 15.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: AppTextStyle().regularText().copyWith(
                        fontWeight: FontWeight.w600,
                        color: appColor?.grey828,
                      ),
                ),
                Expanded(
                  child: SizedBox(
                    child: dateWidget,
                  ),
                )
              ],
            ),
            SizedBox(height: 30.h),
            Row(
              children: [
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
                SizedBox(width: 20.w),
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
                )
              ],
            ),
            SizedBox(
              height: 10.h,
            )
          ],
        ),
      ),
    );
  }

  /// 🔹 **Row Text Widget**
  Widget _buildRowText(Color color, String text, String amount, AppColors appColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                radius: 5.r,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle().lightText().copyWith(fontSize: 12.sp, color: appColor.grey467),
                ),
              ),
            ],
          ),
        ),
        Text(
          amount,
          style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor.grey467),
        ),
      ],
    );
  }
}
