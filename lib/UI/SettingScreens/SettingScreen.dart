import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../Components/AppImages/AppAssetsImage.dart';
import '../../Components/Button/CustomSwitchButton.dart';
import '../../Components/CommonWidget/CustomCardWidget.dart';
import '../../Components/CommonWidget/CustomRowIconText.dart';
import '../../Components/ConfirmDialog/ConfirmDialog.dart';
import '../../Components/Text/TextStyle.dart';
import '../../Provider/ThemeProvider/ThemeProvider.dart';
import '../../Utils/Constant/AppColors/AppColors.dart';
import '../../Utils/Constant/AssetImages.dart';
import '../../Utils/Constant/ColorConstants.dart';
import '../../Utils/Constant/RouteConstant.dart';
import '../../Utils/HelperFunction/BackupHelper.dart';
import '../../Utils/HelperFunction/CsvBackupHelper.dart';
import 'Widgets/ClearData/ClearDataBottomSheet.dart';
import 'Widgets/MonthlyCommitments/MonthlyCommitments.dart';
import 'Widgets/RecurringIncome/RecurringIncome.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> isEnglish = ValueNotifier<bool>(context.locale.languageCode == 'en');
    ;
    List<Map<String, dynamic>> menuItems = [
      {
        "name": "Income Categories".tr(),
        "icon": AssetsImages.dollarIcon,
      },
      {
        "name": "Expense Categories".tr(),
        "icon": AssetsImages.cash,
      },
      {
        "name": "Recurring Income".tr(),
        "icon": AssetsImages.dollarIcon,
      },
      {
        "name": "Monthly Commitments".tr(),
        "icon": AssetsImages.infoIcon,
      },
      {
        "name": "Export Data CSV".tr(),
        "icon": AssetsImages.exportIcon,
      },
      {
        "name": "Import Data".tr(),
        "icon": AssetsImages.importIcon,
      },
      {
        "name": "Number Formatting".tr(),
        "icon": AssetsImages.numberIcon,
      },
      {
        "name": "Tips".tr(),
        "icon": AssetsImages.bulbIcon,
      },
      {
        "name": "Language".tr(),
        "icon": AssetsImages.languageIcon,
      },
      {
        "name": "Display Mode".tr(),
        "icon": AssetsImages.modeIcon,
      },
      {
        "name": "Daily Reminder".tr(),
        "icon": AssetsImages.circleChartIcon,
      },
    ];
    final appColor = Theme.of(context).extension<AppColors>();
    return Scaffold(
      backgroundColor: appColor?.colorAFB,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: false,
            snap: false,
            elevation: 0,
            backgroundColor: appColor?.colorAFB,
            title: Text("Settings".tr()),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(12.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Data Management".tr(),
                    style: AppTextStyle().mediumText().copyWith(color: appColor?.grey937),
                  ),
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListView.separated(
                          itemCount: menuItems.length,
                          physics: NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          separatorBuilder: (_, __) => Divider(color: Colors.transparent),
                          itemBuilder: (context, index) {
                            return CustomRowIconText(
                              image: menuItems[index]["icon"],
                              text: menuItems[index]["name"],
                              onTap: () {
                                onTap(context, index, menuItems[index]["name"]);
                              },
                              iconWidget: index == 8 || index == 9
                                  ? index == 8
                                      ? ValueListenableBuilder<bool>(
                                          valueListenable: isEnglish,
                                          builder: (context, value, _) {
                                            final isRtl = Directionality.of(context) == TextDirection.RTL;

                                            return Row(
                                              children: isRtl
                                                  ? _buildLangSwitch(context, value, isEnglish, appColor)
                                                  : _buildLangSwitch(context, value, isEnglish, appColor)
                                                      .reversed
                                                      .toList(),
                                            );
                                          },
                                        )
                                      : index == 9
                                          ? Row(
                                              children: [
                                                Text(
                                                  "Light".tr(),
                                                  style: AppTextStyle()
                                                      .regularText()
                                                      .copyWith(fontSize: 12.sp, color: appColor?.grey280),
                                                ),
                                                CustomSwitchButton(
                                                  value: context.watch<ThemeProvider>().isDarkMode,
                                                  onChange: (value) {
                                                    context.read<ThemeProvider>().toggleTheme(value);
                                                  },
                                                ),
                                                Text(
                                                  "Dark".tr(),
                                                  style: AppTextStyle()
                                                      .regularText()
                                                      .copyWith(fontSize: 12.sp, color: appColor?.grey280),
                                                ),
                                              ],
                                            )
                                          : null
                                  : Icon(
                                      Icons.arrow_forward_ios,
                                      color: ColorConstants.color5DD,
                                      size: 18.sp,
                                    ),
                            );
                          },
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          "Account Management".tr(),
                          style: AppTextStyle().mediumText().copyWith(color: appColor?.grey937),
                        ),
                        SizedBox(height: 10.h),
                        CustomRowIconText(
                          image: AssetsImages.importIcon,
                          text: "Refer App to friend".tr(),
                          onTap: () {
                            _shareContent(context);
                          },
                        ),
                        InkWell(
                          onTap: () {},
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.h),
                            child: Row(
                              children: [
                                Flexible(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(30),
                                    child: Container(
                                      height: 48.h,
                                      width: MediaQuery.sizeOf(context).width * 0.9,
                                      child: appAssetImage(
                                        AssetsImages.buttonTextImage,
                                        double.infinity,
                                        double.infinity,
                                        svgColor: ColorConstants.grey563,
                                        boxFit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        CustomCardWidget(
                            bgColor: appColor?.cardColor,
                            radius: 12,
                            padding: EdgeInsets.symmetric(horizontal: 15.w) + EdgeInsets.only(bottom: 15.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomRowIconText(
                                  padding: EdgeInsets.symmetric(vertical: 10.h),
                                  image: AssetsImages.questionIcon,
                                  text: "Need Help?".tr(),
                                  iconWidget: SizedBox(),
                                  onTap: () {},
                                ),
                                Text(
                                  "If you have any questions or need assistance, reach out to us!".tr(),
                                  style:
                                      AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey054),
                                ),
                                SizedBox(
                                  height: 15.h,
                                ),
                                Row(
                                  children: [
                                    _buildSocialIcon(AssetsImages.instagram),
                                    _buildSocialIcon(AssetsImages.xFactor),
                                    _buildSocialIcon(AssetsImages.whatsapp),
                                    _buildSocialIcon(AssetsImages.facebookIcons),
                                  ],
                                )
                              ],
                            )),
                        SizedBox(
                          height: 15.h,
                        ),
                        CustomRowIconText(
                          image: AssetsImages.clearDataIcon,
                          text: "Clear Data".tr(),
                          textColor: ColorConstants.red626,
                          imageColor: ColorConstants.red626,
                          onTap: () {
                            ClearDataBottomSheet().showClearDataBottomSheet(context);
                          },
                        ),
                        SizedBox(
                          height: 15.h,
                        ),
                      ],
                    ),
                  ),
                ],
              ), // tumhara pura Column code yahan aa jayega
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildLangSwitch(BuildContext context, bool value, ValueNotifier<bool> isEnglish, AppColors? appColor) {
    return [
      Text(
        "AR",
        style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey280),
      ),
      GestureDetector(
        onTap: () async {
          bool? confirmChange = await ConfirmDialog.show(
            context,
            "Change Language".tr(),
            value
                ? "Are you sure you want to switch the app language to Arabic?".tr()
                : "Are you sure you want to switch the app language to English?".tr(),
            confirmText: "Yes".tr(),
          );

          if (confirmChange == true) {
            isEnglish.value = !value;
            Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.homePageUI, (route) => true);
            context.setLocale(
              isEnglish.value ? const Locale('en', 'EN') : const Locale('ar', 'AR'),
            );
          }
        },
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w),
          width: 46.w,
          height: 22.h,
          padding: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            color: ColorConstants.color4F6,
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
              )
            ],
          ),
          child: AnimatedAlign(
            duration: Duration(milliseconds: 10),
            alignment: Alignment.centerLeft,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(50),
              child: SizedBox(
                height: 25.h,
                width: 25.w,
                child: appAssetImage(
                  value ? AssetsImages.enIcon : AssetsImages.arIcon,
                  double.infinity,
                  double.infinity,
                ),
              ),
            ),
          ),
        ),
      ),
      Text(
        "EN",
        style: AppTextStyle().regularText().copyWith(fontSize: 12.sp, color: appColor?.grey280),
      ),
    ];
  }

  void _shareContent(BuildContext context) {
    final String shareText =
        "Hello, I've recently installed this expenditure tracking app. It's really good. Check it out ${"your_dynamic_link_here"}";

    final RenderBox? box = context.findRenderObject() is RenderBox ? context.findRenderObject() as RenderBox? : null;

    Share.share(
      shareText,
      subject: "Expenditure Tracking App",
      sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : Rect.zero,
    );
  }

  Widget _buildSocialIcon(String icon) {
    return Container(
        height: 24.h,
        width: 24.w,
        margin: EdgeInsetsDirectional.only(end: 20.w),
        child: appAssetImage(
          icon,
          double.infinity,
          double.infinity,
        ));
  }

  void onTap(BuildContext context, int index, String title) {
    if (index == 0) {
      Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.incomeCategories, (route) => true);
    } else if (index == 1) {
      Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.expenseCategoryScreen, (route) => true);
    } else if (index == 2) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => RecurringIncome(),
        ),
      );
    } else if (index == 3) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => MonthlyCommitments(),
        ),
      );
    } else if (index == 6) {
      Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.numberFormattingScreen, (route) => true);
    } else if (index == 7) {
      Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.tipsScreen, (route) => true);
    } else if (index == 4) {
      // Export Data CSV
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export started...'.tr())));
      CsvBackupHelper.exportToCsv().then((path) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exported to: '.tr() + path)));
      }).catchError((e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: '.tr() + e.toString())));
      });
    } else if (index == 5) {
      // Import Data from default CSV in Downloads/Documents
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Import started...'.tr())));
      CsvBackupHelper.importFromDownloads().then((count) async {
        // Then import expenses via JSON backup if present (optional)
        try {
          final jsonCount = await BackupHelper.importAllData();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Imported items: '.tr() + (count + jsonCount).toString())),
          );
        } catch (_) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Imported items: '.tr() + count.toString())));
        }
      }).catchError((e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Import failed: '.tr() + e.toString())));
      });
    } else if (index == 10) {
      Navigator.of(context).pushNamedAndRemoveUntil(RouteConstant.dailyReminderScreen, (route) => true);
    }
  }
}
