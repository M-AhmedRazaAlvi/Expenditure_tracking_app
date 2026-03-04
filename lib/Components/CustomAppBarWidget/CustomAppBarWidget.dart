import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../Text/TextStyle.dart';

class CustomAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  final TextStyle? textStyle;
  final Color? backgroundColor;

  const CustomAppBarWidget(
      {super.key, required this.title, this.showBackButton = true, this.actions, this.textStyle, this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return AppBar(
      backgroundColor: backgroundColor ?? Colors.transparent,
      elevation: 0,
      leading: showBackButton
          ? IconButton(
              icon: Icon(Icons.arrow_back_ios_new, size: 16.sp, color: appColor?.grey937),
              onPressed: () => Navigator.of(context).pop(),
            )
          : null,
      title: Text(
        title,
        style: textStyle ??
            AppTextStyle().regularText().copyWith(
                  fontWeight: FontWeight.w600,
                  color: appColor?.grey937,
                ),
      ),
      centerTitle: true,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}
