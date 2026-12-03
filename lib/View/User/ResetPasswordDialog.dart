import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/Buttons/SecondaryButton.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

/// Asks an admin for a staff member's new password.
///
/// Returns the password, or null if they backed out. Deliberately knows nothing
/// about the bloc: the caller dispatches [ResetUserPassword] and reacts to the
/// result, so the dialog is closed before any snackbar appears and cannot be
/// left open over a failed request.
///
/// Every rule enforced here is also enforced by the server — the checks are for
/// telling the person which one they missed without a round trip, not for
/// deciding whether the reset is allowed.
Future<String?> showResetPasswordDialog(BuildContext context, String userName) {
  return showDialog<String>(
    context: context,
    builder: (context) => _ResetPasswordDialog(userName: userName),
  );
}

class _ResetPasswordDialog extends StatefulWidget {
  final String userName;

  const _ResetPasswordDialog({required this.userName});

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;

  /// The server's rule, restated: 8+ characters with an upper, a lower and a digit.
  static final RegExp _strongEnough =
      RegExp(r'^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z]).{8,}$');

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    final password = _passwordController.text.trim();

    if (password.isEmpty) {
      setState(() => _error = 'Enter a new password');
      return;
    }
    if (!_strongEnough.hasMatch(password)) {
      setState(() => _error =
          'Use at least 8 characters with an uppercase letter, a lowercase letter and a number');
      return;
    }
    if (password != _confirmController.text.trim()) {
      setState(() => _error = 'The two passwords do not match');
      return;
    }

    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: color.cardBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Row(
        children: [
          Icon(Icons.lock_reset, color: color.primaryColor),
          const SizedBox(width: 12),
          Expanded(child: Text(AppLocalizations.of(context).resetPassword, style: AppText.SubHeadingText())),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Named, because an admin resetting the wrong person's password
            // locks out someone who was working fine.
            Text(
              'Set a new password for ${widget.userName}. They will need it to '
              'sign in, so tell them what you chose — and their old password '
              'will stop working.',
              style: AppText.BodyText(),
            ),
            const SizedBox(height: 20),
            TextInputField(
              controller: _passwordController,
              label: AppLocalizations.of(context).newPassword,
              obscureText: _obscurePassword,
              autofocus: true,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: color.textMuted,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            const SizedBox(height: 16),
            TextInputField(
              controller: _confirmController,
              label: AppLocalizations.of(context).confirmNewPassword,
              obscureText: _obscureConfirm,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                  color: color.textMuted,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: AppText.BodyText().copyWith(color: Colors.red.shade700),
              ),
            ],
          ],
        ),
      ),
      // Both widths are explicit: these buttons default to double.infinity,
      // which an AlertDialog's action row cannot lay out.
      actions: [
        SecondaryButton(
          text: AppLocalizations.of(context).cancel,
          width: 110,
          height: 44,
          onPressed: () => Navigator.of(context).pop(),
        ),
        PrimaryButton(
          text: AppLocalizations.of(context).resetPassword,
          width: 160,
          height: 44,
          onPressed: _submit,
        ),
      ],
    );
  }
}
