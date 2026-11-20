import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../Styles/Color.dart';

class ErrorSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    Color backgroundColor = color.warningColor,
    Duration duration = const Duration(seconds: 4),
  }) {
    String displayMessage = message;
    final lower = message.toLowerCase();
    if (lower.contains('permission') || lower.contains('forbidden') || lower.contains('403') || lower.contains('not authorized')) {
      displayMessage = AppLocalizations.of(context).noPermissionForAction;
    }

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                displayMessage,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ],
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
}
