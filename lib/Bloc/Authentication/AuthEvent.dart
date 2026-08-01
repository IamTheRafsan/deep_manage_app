import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object> get props => [];
}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;

  const LoginEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}

/// Creates a new business and signs its owner in.
class RegisterEvent extends AuthEvent {
  final String email;
  final String password;
  final String displayName;
  final String businessName;

  const RegisterEvent({
    required this.email,
    required this.password,
    required this.displayName,
    required this.businessName,
  });

  @override
  List<Object> get props => [email, password, displayName, businessName];
}

class LogoutEvent extends AuthEvent {}

class CheckLoginStatusEvent extends AuthEvent {}
