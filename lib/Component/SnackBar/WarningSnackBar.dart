import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../Styles/AppText.dart';
import '../../Styles/AppTokens.dart';
import '../../Styles/Color.dart';

class WarningSnackBar {
  static void show(
      BuildContext context, {
        required String message,
        Color backgroundColor = color.danger,
        Duration duration = const Duration(seconds: 3),
      }) {
    String displayMessage = message;
    if (_isPermissionError(message)) {
      displayMessage = AppLocalizations.of(context).noPermissionForAction;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                displayMessage,
                style: AppTextStyles.body.copyWith(
                    color: Colors.white, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        margin: const EdgeInsets.fromLTRB(
            AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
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
