import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../Styles/Color.dart';

class WarningSnackBar {
  static void show(
      BuildContext context, {
        required String message,
        Color backgroundColor = color.warningColor,
        Duration duration = const Duration(seconds: 3),
      }) {
    String displayMessage = message;
    if (_isPermissionError(message)) {
      displayMessage = AppLocalizations.of(context).noPermissionForAction;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          displayMessage,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  static bool _isPermissionError(String msg) {
    final lower = msg.toLowerCase();
    return lower.contains('permission') ||
           lower.contains('forbidden') ||
           lower.contains('403') ||
           lower.contains('not authorized') ||
           lower.contains('অনুমতি');
  }
}
