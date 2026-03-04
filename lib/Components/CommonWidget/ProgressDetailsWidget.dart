import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/ColorConstants.dart';
import '../CircularIndicator/CustomProgressIndicator.dart';
import '../Text/TextStyle.dart';

class ProgressDetailsWidget extends StatelessWidget {
  const ProgressDetailsWidget({
    super.key,
    required this.TotalAmount,
    required this.startDate,
    required this.amount,
    required this.endDate,
    required this.progressValue,
    this.progressValueColor,
    this.progressBgColor,
    this.textColor,
    this.amountColor,
    this.startDateColor,
    this.endDateColor,
  });

  final String TotalAmount;
  final String startDate;
  final String amount;
  final String endDate;
  final double progressValue;
  final Color? progressValueColor;
  final Color? progressBgColor;
  final Color? textColor;
  final Color? amountColor;
  final Color? startDateColor;
  final Color? endDateColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(amount,
                style:
                    AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: textColor ?? ColorConstants.grey151)),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 5.w),
              child: Text(startDate,
                  style: AppTextStyle()
                      .lightText()
                      .copyWith(fontSize: 10.sp, color: startDateColor ?? ColorConstants.blue8E0)),
            ),
            Expanded(
                child: CustomProgressIndicator(
              value: progressValue,
              valueColor: progressValueColor ?? ColorConstants.blue8E0,
              bgColor: progressBgColor ?? ColorConstants.greyCF0,
            )),
            Padding(
              padding: EdgeInsetsDirectional.only(end: 5.w),
              child: Text(TotalAmount,
                  style: AppTextStyle()
                      .regularText()
                      .copyWith(fontSize: 14.sp, color: amountColor ?? ColorConstants.grey151)),
            ),
            Text(endDate,
                style: AppTextStyle()
                    .lightText()
                    .copyWith(fontSize: 12.sp, color: endDateColor ?? ColorConstants.grey151)),
          ],
        ),
      ],
    );
  }
}
