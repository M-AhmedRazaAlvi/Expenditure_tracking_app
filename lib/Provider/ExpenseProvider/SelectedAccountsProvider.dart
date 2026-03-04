import 'package:flutter/material.dart';

class SelectedAccountsProvider extends ChangeNotifier {
  bool _accountChecked = false;

  bool get accountChecked => _accountChecked;

  void toggleAccountChecked() {
    _accountChecked = !_accountChecked;
    notifyListeners();
  }
}
