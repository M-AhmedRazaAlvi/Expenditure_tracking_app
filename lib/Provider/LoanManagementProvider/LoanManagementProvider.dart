import 'package:flutter/material.dart';

class LoanManagementProvider extends ChangeNotifier {
  bool loanDetailAutoPlay = true;

  setLoanDetailAutoPlay() {
    loanDetailAutoPlay = !loanDetailAutoPlay;

    notifyListeners();
  }
}
