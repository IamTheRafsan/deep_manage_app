import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Utility/PermissionService.dart';
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Wraps [child] with a permission check.
/// If the user lacks [permission], renders child greyed out (opacity 0.38)
/// and intercepts taps to show a localized "no permission" snackbar.
/// Owner accounts (empty permission set) are always granted access.
class PermissionGuard extends StatelessWidget {
  final String permission;
  final Widget child;

  const PermissionGuard({
    super.key,
    required this.permission,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final allowed = PermissionService.isUnrestricted(context) ||
        PermissionService.has(context, permission);

    if (allowed) return child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => WarningSnackBar.show(
        context,
        message: AppLocalizations.of(context).noPermissionForAction,
      ),
      child: Opacity(
        opacity: 0.38,
        child: AbsorbPointer(child: child),
      ),
    );
  }
}
