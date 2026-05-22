import 'package:flutter/material.dart';

class AppUtils {

  // Show snackbar message
  static void showSnackBar(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // Generate unique task id
  static String generateTaskId() {
    return DateTime.now()
        .millisecondsSinceEpoch
        .toString();
  }
}