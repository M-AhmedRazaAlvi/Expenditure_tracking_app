import 'package:expenditure_tracking_app/Utils/Constant/ColorConstants.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../Text/TextStyle.dart';

class CustomBarChart extends StatelessWidget {
  final List<double> spendingPercentages;
  final double maxY;
  final Color tooltipColor;
  final Color textColor;
  final String? title;
  final String? subTitle;
  final List<String>? monthDayList;
  final double? barWidth;
  final bool isSubTitle;

  const CustomBarChart({
    Key? key,
    required this.spendingPercentages,
    this.maxY = 100,
    this.tooltipColor = Colors.white,
    this.textColor = Colors.black,
    this.title,
    this.subTitle,
    this.barWidth,
    this.isSubTitle = false,
    required this.monthDayList,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return Card(
      color: appColor?.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Text(
                title!,
                style: AppTextStyle().mediumText().copyWith(color: appColor?.grey828, fontSize: 14.sp),
              ),
            if (isSubTitle == true)
              Container(
                margin: EdgeInsets.symmetric(vertical: 10.h),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: ColorConstants.green7EC,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  subTitle!,
                  style: AppTextStyle().regularText().copyWith(
                        fontWeight: FontWeight.w400,
                        fontSize: 10.sp,
                        color: ColorConstants.green43F,
                      ),
                ),
              ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  //  extraLinesData: ExtraLinesData(extraLinesOnTop: true),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      tooltipMargin: 0,
                      tooltipRoundedRadius: 8,
                      fitInsideVertically: false,
                      // ✅ Auto adjusts position if needed
                      getTooltipColor: (group) => tooltipColor,

                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          "${spendingPercentages[group.x.toInt()].toStringAsFixed(0)}%",
                          TextStyle(
                            fontSize: 10.sp,
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            monthDayList![value.toInt()],
                            style: TextStyle(fontSize: 10.sp, color: appColor?.greyE9E),
                          );
                        },
                        reservedSize: 20,
                      ),
                    ),
                  ),
                  extraLinesData: ExtraLinesData(
                    horizontalLines: [
                      HorizontalLine(
                        y: 0,
                        color: Colors.grey.withOpacity(0.5),
                        strokeWidth: 1.5,
                        dashArray: [5, 5],
                      ),
                      HorizontalLine(
                        y: 100,
                        color: Colors.grey.withOpacity(0.5),
                        strokeWidth: 1.5,
                        dashArray: [5, 5],
                      ),
                    ],
                  ),

                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    drawHorizontalLine: true,
                    horizontalInterval: 20,
                    checkToShowHorizontalLine: (value) {
                      if (value == 0 || value == maxY || (value % 20 == 0 && value < maxY)) {
                        return true;
                      }
                      return false;
                    },
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.grey.withOpacity(0.3),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: _generateBarGroups(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _generateBarGroups() {
    return List.generate(spendingPercentages.length, (index) {
      return BarChartGroupData(
        x: index,
        barsSpace: 4,
        barRods: [
          BarChartRodData(
            toY: spendingPercentages[index],
            width: barWidth ?? 14,
            borderRadius: BorderRadius.circular(10),
            color: ColorConstants.blue8E0,
            // Removed backDrawRodData
          ),
        ],
        showingTooltipIndicators: [0],
      );
    });
  }
}
