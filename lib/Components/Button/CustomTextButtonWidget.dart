import 'package:flutter/material.dart';

import '../../../Utils/Constant/ColorConstants.dart';
import '../Text/TextStyle.dart';

class CustomTextButtonWidget extends StatelessWidget {
  final String text;
  final Function() onPressed;
  final Color? bgColor;
  final Color? textColor;
  final Color? borderColor;
  final Widget? child;
  final Widget? LChild;
  final EdgeInsets? padding;
  final TextStyle? textStyle;

  const CustomTextButtonWidget(
      {super.key,
      required this.text,
      required this.onPressed,
      this.bgColor,
      this.textColor,
      this.borderColor,
      this.child,
      this.LChild,
      this.padding,
      this.textStyle});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: bgColor ?? ColorConstants.grey3AF,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                    side: BorderSide(
                      color: borderColor ?? Colors.transparent,
                    )),
                padding: padding ?? EdgeInsets.symmetric(vertical: 12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    child: LChild ?? SizedBox.shrink(),
                  ),
                  Text(text,
                      style: textStyle ??
                          AppTextStyle()
                              .regularText()
                              .copyWith(color: textColor ?? ColorConstants.whiteColor, fontWeight: FontWeight.w500)),
                  SizedBox(
                    child: child ?? SizedBox.shrink(),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
