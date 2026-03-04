// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// import '../../Components/AppImages/AppAssetsImage.dart';
// import '../../Components/CommonWidget/CustomCardWidget.dart';
// import '../../Components/CommonWidget/CustomContainerWidget.dart';
// import '../../Components/CommonWidget/ProgressDetailsWidget.dart';
// import '../../Components/Text/TextStyle.dart';
// import '../../Utils/Constant/AssetImages.dart';
// import '../../Utils/Constant/ColorConstants.dart';
//
// class SavingGoalsScreen extends StatelessWidget {
//   const SavingGoalsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     List<Map<String, dynamic>> savingsGoals = [
//       {
//         "title": "Emergency",
//         "savedAmount": "700",
//         "targetAmount": "2000",
//         "startDate": "Dec 24",
//         "endDate": "Feb 24",
//         "progress": 0.35,
//       },
//       {
//         "title": "Vacation",
//         "savedAmount": "500",
//         "targetAmount": "1500",
//         "startDate": "Jan 10",
//         "endDate": "Mar 10",
//         "progress": 0.33,
//       },
//     ];
//
//     return Scaffold(
//       backgroundColor: ColorConstants.whiteColor,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back_ios_new, size: 18.sp, color: Colors.black),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         title: Text(
//           "Savings Goals",
//           style: AppTextStyle().boldText().copyWith(fontSize: 18.sp, color: Colors.black),
//         ),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16.w),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             ListView.builder(
//               shrinkWrap: true,
//               physics: NeverScrollableScrollPhysics(),
//               itemCount: savingsGoals.length,
//               itemBuilder: (context, index) {
//                 final goal = savingsGoals[index];
//                 return Padding(
//                   padding: EdgeInsets.only(bottom: 12.h),
//                   child: CustomCardWidget(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Goal Title
//                         Text(goal["title"],
//                             style:
//                                 AppTextStyle().mediumText().copyWith(fontSize: 14.sp, color: ColorConstants.grey563)),
//                         SizedBox(height: 5.h),
//                         ProgressDetailsWidget(
//                           amount: goal["savedAmount"],
//                           textColor: ColorConstants.blue8E0,
//                           startDate: goal["startDate"],
//                           startDateColor: ColorConstants.grey151,
//                           TotalAmount: goal["targetAmount"],
//                           endDate: goal["endDate"],
//                           progressValue: goal["progress"],
//                         ),
//                         SizedBox(height: 10.h),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.end,
//                           children: [
//                             InkWell(
//                               onTap: () {
//                                 //   DeleteSavingGoalBottomSheet().showDeleteSavingGoalBottomSheet(context);
//                               },
//                               child: Container(
//                                 height: 20.h,
//                                 width: 20.w,
//                                 child: appAssetImage(
//                                   AssetsImages.deleteIcon,
//                                   double.infinity,
//                                   double.infinity,
//                                 ),
//                               ),
//                             ),
//                             SizedBox(
//                               width: 10.w,
//                             ),
//                             InkWell(
//                               onTap: () {
//                                 // SavingAddGoalBottomSheet().showSavingAddGoalBottomSheet(context, "Edit Goal");
//                               },
//                               child: Container(
//                                 height: 24.h,
//                                 width: 24.w,
//                                 child: appAssetImage(AssetsImages.editIcon, double.infinity, double.infinity,
//                                     svgColor: ColorConstants.grey563),
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 10.h),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: CustomContainerWidget(
//                                 padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 1.h),
//                                 borderColor: ColorConstants.transparent,
//                                 radius: 12.r,
//                                 bgColor: ColorConstants.green7EC,
//                                 child: Text("You're 35 % to your target! Keep saving!",
//                                     style: AppTextStyle()
//                                         .lightText()
//                                         .copyWith(fontSize: 10.sp, color: ColorConstants.grey828)),
//                               ),
//                             ),
//                           ],
//                         )
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
