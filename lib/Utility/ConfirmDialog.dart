import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

/// Shows a confirmation dialog before performing a destructive action.
///
/// Returns `true` if the user confirmed, `false` if they cancelled.
class ConfirmDialog {
  /// Shows a destructive-action confirmation dialog.
  ///
  /// [title]   – Dialog header (defaults to localized 'Are you sure?')
  /// [message] – Body text describing what will happen (defaults to localized generic delete warning)
  /// [confirmLabel] – Label for the destructive confirm button (defaults to localized 'Yes, Delete')
  /// [cancelLabel]  – Label for the cancel button (defaults to localized 'Cancel')
  /// [isDangerous]  – When true the confirm button uses red color (default true)
  static Future<bool> show(
    BuildContext context, {
    String? title,
    String? message,
    String? confirmLabel,
    String? cancelLabel,
    bool isDangerous = true,
  }) async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _ConfirmDialogWidget(
        title: title ?? l10n?.confirmDeleteTitle ?? 'Are you sure?',
        message: message ?? l10n?.confirmDeleteBody ?? 'This item will be permanently deleted. This action cannot be undone.',
        confirmLabel: confirmLabel ?? l10n?.yesDelete ?? 'Yes, Delete',
        cancelLabel: cancelLabel ?? l10n?.cancel ?? 'Cancel',
        isDangerous: isDangerous,
      ),
    );
    return result ?? false;
  }

  /// Convenience variant for restoring a soft-deleted record.
  static Future<bool> showRestore(
    BuildContext context, {
    String? title,
    String? message,
    String? confirmLabel,
    String? cancelLabel,
  }) async {
    final l10n = AppLocalizations.of(context);
    return show(
      context,
      title: title ?? l10n?.confirmRestoreTitle ?? 'Restore record?',
      message: message ?? l10n?.confirmRestoreBody ?? 'This record will be restored.',
      confirmLabel: confirmLabel ?? l10n?.yesRestore ?? 'Yes, Restore',
      cancelLabel: cancelLabel ?? l10n?.cancel ?? 'Cancel',
      isDangerous: false,
    );
  }
}

class _ConfirmDialogWidget extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool isDangerous;

  const _ConfirmDialogWidget({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.isDangerous,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isDangerous
                    ? const Color(0xFFFFEBEE)
                    : colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDangerous ? Icons.warning_amber_rounded : Icons.restore_rounded,
                color: isDangerous ? const Color(0xFFD32F2F) : colorScheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Message
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.7),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      side: BorderSide(color: colorScheme.outline),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        cancelLabel,
                        style: TextStyle(color: colorScheme.onSurface),
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDangerous
                          ? const Color(0xFFD32F2F)
                          : colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        confirmLabel,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
