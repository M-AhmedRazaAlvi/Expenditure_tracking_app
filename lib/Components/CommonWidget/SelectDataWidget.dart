import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Utils/Constant/AppColors/AppColors.dart';
import '../Button/CustomSwitchButton.dart';
import '../Text/TextStyle.dart';

class SelectDataWidget extends StatefulWidget {
  final bool initialIsEnabled;
  final DateTime? initialSelectedDate;
  final Function(bool, DateTime?) onDeadlineChanged;

  const SelectDataWidget({
    Key? key,
    required this.initialIsEnabled,
    required this.initialSelectedDate,
    required this.onDeadlineChanged,
  }) : super(key: key);

  @override
  _SelectDataWidgetState createState() => _SelectDataWidgetState();
}

class _SelectDataWidgetState extends State<SelectDataWidget> {
  late bool isDeadlineEnabled;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    isDeadlineEnabled = widget.initialIsEnabled;
    selectedDate = widget.initialSelectedDate;
  }

  /// **Function to Show Date Picker**
  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked;
        widget.onDeadlineChanged(isDeadlineEnabled, selectedDate);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.sp),
          border: Border.all(color: appColor!.grey5DD),
          color: appColor.cardColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSwitch(
            appColor,
            "Deadline".tr(),
            isDeadlineEnabled,
            subtitle:
                selectedDate != null ? "${selectedDate!.day} / ${selectedDate!.month} / ${selectedDate!.year}" : "",
            onChanged: (value) {
              setState(() {
                isDeadlineEnabled = value;
              });

              if (value) {
                _selectDate(context);
              } else {
                setState(() {
                  selectedDate = null;
                });
                widget.onDeadlineChanged(isDeadlineEnabled, null);
              }
            },
          ),
        ],
      ),
    );
  }

  /// **Reusable Switch Button**
  Widget _buildSwitch(AppColors appColor, String label, bool value,
      {String? subtitle, required Function(bool) onChanged}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyle().regularText().copyWith(color: appColor.grey054)),
        Row(
          children: [
            if (subtitle != null)
              Text(subtitle, style: AppTextStyle().regularText().copyWith(fontSize: 14.sp, color: appColor.grey563)),
            CustomSwitchButton(
              value: value,
              onChange: onChanged,
            ),
          ],
        ),
      ],
    );
  }
}
