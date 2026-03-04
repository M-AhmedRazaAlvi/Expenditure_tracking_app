import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Provider/AppExitProvider/AppExitProvider.dart';

class Utils {
  static Future<bool> onWillPopFunc(
    BuildContext context,
    AppExitProvider exitProvider,
  ) async {
    final shouldExit = await customConfirmationDialog(
      context,
      'Are you sure you want to exit this app?',
      'Yes',
      'No',
    );

    if (shouldExit) {
      exitProvider.handleExitLogic();
      SystemNavigator.pop(); // Close the app
    }

    return false; // Don't pop automatically
  }
}

Future<bool> customConfirmationDialog(
  BuildContext context,
  String message,
  String yesText,
  String noText,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) {
      return AlertDialog(
        title: Text("Confirm Exit"),
        content: Text(message),
        actions: [
          TextButton(
            child: Text(noText),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton(
            child: Text(yesText),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
