import 'package:easy_localization/easy_localization.dart';
import 'package:expenditure_tracking_app/Components/Text/TextStyle.dart';
import 'package:flutter/material.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';

class ConfirmDialog {
  static Future<bool?> show(
    BuildContext context,
    String title,
    String content, {
    String? cancelText,
    String? confirmText,
    Color confirmColor = Colors.red,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        final appColor = Theme.of(context).extension<AppColors>();

        return AlertDialog(
          title: Text(
            title,
            style: AppTextStyle().regularText().copyWith(color: appColor?.blackColor),
          ),
          content: Text(
            content,
            style: AppTextStyle().regularText().copyWith(color: appColor?.blackColor),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                cancelText ?? "Cancel".tr(),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                confirmText ??= "Delete".tr(),
                style: TextStyle(color: confirmColor),
              ),
            ),
          ],
        );
      },
    );
  }
}
