import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HelperFunction {
  int getFormattedHexValue(String? value) => value != null ? int.parse(value.replaceAll('#', '0xff')) : 0xffffffff;

  Color convertHexColor(String? hexColor) => Color(getFormattedHexValue(hexColor));

  List<Color> generateRandomColors(int count) {
    Random random = Random();
    return List<Color>.generate(count, (_) {
      return Color.fromARGB(
        255, // Opacity at 255 (fully opaque)
        random.nextInt(256), // Red value between 0-255
        random.nextInt(256), // Green value between 0-255
        random.nextInt(256), // Blue value between 0-255
      );
    });
  }

  changeDateTimeFormat(String? format, String? value, {bool convertToTimeOfDay = false}) {
    DateTime? dateTime;
    if (convertToTimeOfDay) {
      final timeOfDay = TimeOfDay.fromDateTime(DateTime.parse("0000-00-00 $value"));
      dateTime = DateTime.now().copyWith(hour: timeOfDay.hour, minute: timeOfDay.minute);
    } else {
      dateTime = DateTime.parse(value!);
    }

    return DateFormat(format ?? 'EEEE, d MMM, yyyy').format(dateTime);
  }
}
