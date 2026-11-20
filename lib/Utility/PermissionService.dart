import 'package:deep_manage_app/Bloc/Authentication/AuthBloc.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reads the current user's granted permissions from [AuthBloc].
class PermissionService {
  PermissionService._();

  static Set<String> of(BuildContext context) {
    final state = context.read<AuthBloc>().state;
    if (state is AuthSuccess) return state.user.permissions.toSet();
    return <String>{};
  }

  static bool has(BuildContext context, String permission) =>
      of(context).contains(permission);

  /// True if the user has an empty permission set (owner — unrestricted).
  static bool isUnrestricted(BuildContext context) => of(context).isEmpty;
}
