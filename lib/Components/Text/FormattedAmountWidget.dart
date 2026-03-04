import 'package:expenditure_tracking_app/Utils/Constant/AppColors/AppColors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../Components/Text/TextStyle.dart';

class FormattedAmountWidget extends StatelessWidget {
  final num amount;
  final Color? textColor;
  final double? fontSize;
  final FontWeight? fontWeight;

  const FormattedAmountWidget({
    Key? key,
    required this.amount,
    this.textColor,
    this.fontSize,
    this.fontWeight,
  }) : super(key: key);

  String _formatAmount(num amount) {
    if (amount >= 1000000) {
      return "${(amount / 1000000).toStringAsFixed(amount % 1000000 == 0 ? 0 : 1)}M";
    } else if (amount >= 1000) {
      return "${(amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1)}K";
    }
    return amount.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Text(
      _formatAmount(amount),
      style: AppTextStyle().regularText().copyWith(
            color: textColor ?? appColor?.grey151,
            fontSize: fontSize ?? 14.sp,
            fontWeight: fontWeight,
          ),
    );
  }
}
