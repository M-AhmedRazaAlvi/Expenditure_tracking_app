import 'package:flutter/material.dart';

class IncomeCategoryProvider with ChangeNotifier {
  bool _isChanged = false;

  bool get isChanged => _isChanged;

  void setChanged(bool value) {
    _isChanged = value;
    notifyListeners();
  }
}
