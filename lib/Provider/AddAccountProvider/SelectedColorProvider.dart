import 'package:flutter/material.dart';

class SelectedColorProvider with ChangeNotifier {
  Color _selectedColor = Colors.transparent;

  Color get selectedColor => _selectedColor;

  void updateSelectedColor(Color color) {
    _selectedColor = color;
    notifyListeners();
  }
}
