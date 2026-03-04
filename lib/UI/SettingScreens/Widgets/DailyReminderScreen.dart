import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../Components/Button/CustomSwitchButton.dart';
import '../../../Services/SettingServices/ReminderDatabase/NotificationService.dart';
import '../../../Services/SettingServices/ReminderDatabase/ReminderDatabase.dart';

class DailyReminderScreen extends StatefulWidget {
  const DailyReminderScreen({Key? key}) : super(key: key);

  @override
  State<DailyReminderScreen> createState() => _DailyReminderScreenState();
}

class _DailyReminderScreenState extends State<DailyReminderScreen> {
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadReminder();
  }

  Future<void> _loadReminder() async {
    final data = await ReminderDatabase.instance.getReminder();
    if (data != null) {
      setState(() {
        _reminderEnabled = data['enabled'] == 1;
        _reminderTime = TimeOfDay(hour: data['hour'], minute: data['minute']);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() {
        _reminderTime = picked;
      });
      await ReminderDatabase.instance.saveReminder(_reminderEnabled, picked.hour, picked.minute);

      if (_reminderEnabled) {
        await NotificationService.scheduleDailyNotification(
          hour: picked.hour,
          minute: picked.minute,
          title: 'Expense Reminder',
          body: 'Time to log your expenses!',
        );
      }
    }
  }

  void _onToggle(bool value) async {
    setState(() {
      _reminderEnabled = value;
    });
    await ReminderDatabase.instance.saveReminder(_reminderEnabled, _reminderTime.hour, _reminderTime.minute);

    if (_reminderEnabled) {
      await NotificationService.scheduleDailyNotification(
        hour: _reminderTime.hour,
        minute: _reminderTime.minute,
        title: 'Expense Reminder',
        body: 'Time to log your expenses!',
      );
    } else {
      await NotificationService.cancelAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Reminder'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Never Miss Logging Your Expenses',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'The app will remind you to log your expenses at a time that fits your schedule.',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: const Color(0xFF7B7B7B),
                ),
              ),
              SizedBox(height: 32.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Reminder', style: TextStyle(fontSize: 15.sp)),
                  CustomSwitchButton(value: _reminderEnabled, onChange: _onToggle),
                ],
              ),
              SizedBox(height: 16.h),
              GestureDetector(
                onTap: _pickTime,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFE5E5E5)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Pick Time', style: TextStyle(fontSize: 15.sp)),
                      Text(
                        _reminderTime.format(context),
                        style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
