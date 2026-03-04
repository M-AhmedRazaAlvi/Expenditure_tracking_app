import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../Components/Button/CustomTextButtonWidget.dart';
import '../../../../Components/CommonWidget/CustomCardWidget.dart';
import '../../../../Components/CustomAppBarWidget/CustomAppBarWidget.dart';
import '../../../../Components/Text/TextStyle.dart';
import '../../../../Services/SettingServices/NumberFormatDatabase/NumberFormatDatabase.dart';
import '../../../../Utils/Constant/AppColors/AppColors.dart';
import '../../../../Utils/Constant/ColorConstants.dart';

class NumberFormattingScreen extends StatefulWidget {
  const NumberFormattingScreen({super.key});

  @override
  State<NumberFormattingScreen> createState() => _NumberFormattingScreenState();
}

class _NumberFormattingScreenState extends State<NumberFormattingScreen> {
  final ValueNotifier<int?> selectedIndexNotifier = ValueNotifier<int?>(null);
  final ValueNotifier<bool> isButtonEnabled = ValueNotifier<bool>(false);

  final List<Map<String, String>> formattingList = [
    {"title": "0 Decimal Places (e.g., 123)".tr()},
    {"title": "1 Decimal Places (e.g., 123.4)".tr()},
    {"title": "2 Decimal Places (e.g., 123.45)".tr()},
    {"title": "3 Decimal Places (e.g., 123.456)".tr()},
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedFormat();
  }

  Future<void> _loadSavedFormat() async {
    final savedIndex = await NumberFormatDatabase.instance.getSavedFormat();
    if (savedIndex != null) {
      selectedIndexNotifier.value = savedIndex;
      isButtonEnabled.value = true;
    }
  }

  Future<void> _saveFormat(int index) async {
    await NumberFormatDatabase.instance.saveFormat(index);
  }

  @override
  void dispose() {
    selectedIndexNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appColor = Theme.of(context).extension<AppColors>();

    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      appBar: CustomAppBarWidget(
        title: "Number Formatting".tr(),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.sp),
          child: Column(
            children: [
              ValueListenableBuilder<int?>(
                valueListenable: selectedIndexNotifier,
                builder: (context, selectedIndex, child) {
                  return ListView.builder(
                    itemCount: formattingList.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: CustomCardWidget(
                          padding: EdgeInsets.zero,
                          radius: 12.r,
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(start: 12.w),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                "${formattingList[index]["title"]}",
                                style: AppTextStyle().regularText().copyWith(color: appColor?.grey054),
                              ),
                              trailing: Radio<int>(
                                value: index,
                                groupValue: selectedIndex,
                                fillColor: WidgetStateProperty.resolveWith<Color>(
                                  (Set<WidgetState> states) {
                                    return states.contains(WidgetState.selected)
                                        ? ColorConstants.blue8E0
                                        : ColorConstants.color5DD;
                                  },
                                ),
                                onChanged: (value) async {
                                  selectedIndexNotifier.value = value;
                                  isButtonEnabled.value = true;
                                  if (value != null) {
                                    await _saveFormat(value); // Save in SQLite
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              ValueListenableBuilder<bool>(
                valueListenable: isButtonEnabled,
                builder: (context, isEnabled, child) {
                  return Visibility(
                    visible: isEnabled,
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomTextButtonWidget(
                            text: "Continue".tr(),
                            bgColor: ColorConstants.blue8E0,
                            textColor: ColorConstants.whiteColor,
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
