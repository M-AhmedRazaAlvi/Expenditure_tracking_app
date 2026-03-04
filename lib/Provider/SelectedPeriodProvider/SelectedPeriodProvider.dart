import 'package:flutter/material.dart';

class SelectedPeriodProvider with ChangeNotifier {
  String _selectedPeriod = "This month";

  String get selectedPeriod => _selectedPeriod;

  void updateSelectedPeriod(String period) {
    _selectedPeriod = period;
    notifyListeners();
  }
}
