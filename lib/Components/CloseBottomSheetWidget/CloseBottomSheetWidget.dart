import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../Text/TextStyle.dart';

class CloseBottomSheetWidget extends StatelessWidget {
  final String title;

  const CloseBottomSheetWidget({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyle().boldText().copyWith(fontSize: 18.sp, color: appColor?.blackColor),
        ),
        IconButton(
          icon: Icon(Icons.close, color: appColor?.grey3AF),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
