import 'package:flutter/material.dart';

class AppBottomNavProvider extends ChangeNotifier {
  int _currentBottomTabIndex = 0;

  AppBottomNavProvider() {
    _currentBottomTabIndex = 0;
  }

  int get currentBottomTabIndex => _currentBottomTabIndex;

  void setCurrentBottomTabIndex(int index) {
    _currentBottomTabIndex = index;
    notifyListeners();
  }
}
