import 'package:deep_manage_app/Bloc/Authentication/AuthBloc.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:deep_manage_app/Bloc/Subscription/SubscriptionCubit.dart';
import 'package:deep_manage_app/Component/PremiumGate/PremiumGate.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Rectangular "Add …" button shown at the bottom-right of list screens
/// (pass it to `GlobalScaffold.floatingActionButton`).
///
/// - Hidden when the user lacks [permission] (null = not permission-gated).
/// - When [premium] is true and the shop is not on the Professional plan, it
///   shows a lock and opens the paywall instead.
/// - After the add screen closes, [onReturn] runs so the list can reload.
class ListAddButton extends StatelessWidget {
  final String label;
  final String? permission;
  final bool premium;
  final Widget Function() screen;
  final VoidCallback? onReturn;

  const ListAddButton({
    super.key,
    required this.label,
    required this.screen,
    this.permission,
    this.premium = false,
    this.onReturn,
  });

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final Set<String> perms = (authState is AuthSuccess)
        ? authState.user.permissions.toSet()
        : <String>{};
    if (permission != null && !perms.contains(permission)) {
      return const SizedBox.shrink();
    }

    final bool locked =
        premium && !context.watch<SubscriptionCubit>().state.isProfessional;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: AppRadius.controlAll,
        boxShadow: AppShadows.button,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.controlAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            if (locked) {
              PremiumGate.showPaywall(context);
              return;
            }
            await Navigator.push(context, AppPageRoute(builder: (_) => screen()));
            if (context.mounted) onReturn?.call();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(locked ? Icons.lock_rounded : Icons.add_rounded,
                    color: Colors.white, size: 22),
                const SizedBox(width: AppSpacing.sm),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.55,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.button.copyWith(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
