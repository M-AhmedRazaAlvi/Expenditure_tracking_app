import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/Text/TextStyle.dart';
import '../../../Utils/Constant/AppColors/AppColors.dart';

class MultiColorCircularIndicator extends StatelessWidget {
  final List<double> percentages;
  final List<Color> colors;
  final double radius;
  final double lineWidth;
  final String? text;
  final String? all;

  const MultiColorCircularIndicator({
    required this.percentages,
    required this.colors,
    this.radius = 90.0,
    this.lineWidth = 20.0,
    this.text,
    this.all,
  });

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();
    return SizedBox(
      height: radius * 2,
      width: radius * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(radius * 2, radius * 2),
            painter: MultiColorCircularPainter(
              percentages: percentages,
              colors: colors,
              lineWidth: lineWidth,
              radius: radius,
              appColor: appColor!,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                all ?? 'All',
                style: AppTextStyle()
                    .lightText()
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 14.sp, color: appColor?.grey151),
              ),
              text!.isEmpty
                  ? SizedBox.shrink()
                  : Text(
                      text ?? "",
                      style: AppTextStyle().lightText().copyWith(fontSize: 13.sp, color: appColor?.grey563),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}

class MultiColorCircularPainter extends CustomPainter {
  final List<double> percentages;
  final List<Color> colors;
  final double lineWidth;
  final double radius;
  final AppColors appColor;

  MultiColorCircularPainter({
    required this.percentages,
    required this.colors,
    required this.lineWidth,
    required this.radius,
    required this.appColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double totalAngle = -pi / 2; // Start from top
    final double outerOffset = radius + 20; // Move text outward

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..strokeCap = StrokeCap.butt;

    for (int i = 0; i < percentages.length; i++) {
      final sweepAngle = percentages[i] * 2 * pi;
      paint.color = colors[i];

      // Draw the arc segment
      canvas.drawArc(
        Rect.fromCircle(center: Offset(radius, radius), radius: radius),
        totalAngle,
        sweepAngle,
        false,
        paint,
      );

      // **Outer Center Text Positioning**
      final double midAngle = totalAngle + (sweepAngle / 2); // Midpoint of segment
      final double textX = radius + outerOffset * cos(midAngle);
      final double textY = radius + outerOffset * sin(midAngle);

      // Draw percentage text
      _drawText(appColor, canvas, "${(percentages[i] * 100).toInt()}%", Offset(textX, textY));

      // Move to next segment
      totalAngle += sweepAngle;
    }
  }

  void _drawText(AppColors appColor, Canvas canvas, String text, Offset position) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: AppTextStyle().lightText().copyWith(fontSize: 8.sp, color: appColor.grey467)),
      textDirection: TextDirection.ltr,
    )..layout();

    final double xCenter = position.dx - (textPainter.width / 2);
    final double yCenter = position.dy - (textPainter.height / 2);

    textPainter.paint(canvas, Offset(xCenter, yCenter));
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
