import 'package:equatable/equatable.dart';

import '../../Model/User/UserModel.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

/// Fully authenticated with a tenant-scoped token.
class AuthSuccess extends AuthState {
  final String token;
  final UserModel user;

  const AuthSuccess({
    required this.token,
    required this.user,
  });

  @override
  List<Object> get props => [token];
}

class AuthFailure extends AuthState {
  final String error;

  const AuthFailure({required this.error});

  @override
  List<Object> get props => [error];
}

/// A failed sign-up, kept separate from [AuthFailure] on purpose.
///
/// Everything listening for [AuthFailure] answers it with "check your email and
/// password" — the right thing for a rejected login and actively misleading for
/// a rejected registration, where the real reason is usually a taken email or a
/// short password. Carrying the server's own wording avoids sending someone to
/// re-check credentials that were never the problem.
class AuthRegistrationFailure extends AuthState {
  final String error;

  const AuthRegistrationFailure({required this.error});

  @override
  List<Object> get props => [error];
}

class AuthLoggedOut extends AuthState {}

/// Emitted when the session expires due to an invalid/expired token (401).
/// Distinct from [AuthLoggedOut] (user-initiated). AuthGate shows a message.
class AuthSessionExpired extends AuthLoggedOut {}

/// Emitted on startup when no valid saved session is found.
class AuthUnauthenticated extends AuthState {}