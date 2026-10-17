import 'package:deep_manage_app/Bloc/Authentication/AuthEvent.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:deep_manage_app/Model/LoginModel/RegisterRequest.dart';
import 'package:deep_manage_app/Repository/AuthRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<RegisterEvent>(_onRegister);
    on<LogoutEvent>(_onLogout);
    on<CheckLoginStatusEvent>(_onCheckLoginStatus);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final authResponse = await authRepository.login(event.email, event.password);

      // Signing in lands in the one business this account belongs to; the token
      // is already scoped to it.
      final user = await authRepository.getUserData();
      if (user == null) throw Exception('User data not found after login');

      emit(AuthSuccess(token: authResponse.accessToken!, user: user));
    } catch (e) {
      emit(AuthFailure(error: e.toString()));
    }
  }

  /// Signs up a new business and lands the owner inside it.
  ///
  /// Ends in the same [AuthSuccess] a normal login produces, which is what lets
  /// `AuthGate` treat sign-up and sign-in identically: it pops back to the root
  /// route — discarding the pushed RegisterScreen — and shows the app.
  Future<void> _onRegister(RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final authResponse = await authRepository.register(
        RegisterRequest(
          email: event.email,
          password: event.password,
          displayName: event.displayName,
          businessName: event.businessName,
          phoneNumber: event.phoneNumber,
        ),
      );

      final user = await authRepository.getUserData();
      if (user == null) throw Exception('User data not found after registration');

      emit(AuthSuccess(token: authResponse.accessToken!, user: user));
    } catch (e) {
      emit(AuthRegistrationFailure(error: _reason(e)));
    }
  }

  /// `Exception.toString()` prefixes everything with "Exception: ". Showing that
  /// to the user leaks the implementation into the snackbar.
  String _reason(Object error) =>
      error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '');

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    try {
      await authRepository.logout();
    } catch (_) {}
    emit(AuthLoggedOut());
  }

  Future<void> _onCheckLoginStatus(
      CheckLoginStatusEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    final token = await authRepository.getToken();
    final user = await authRepository.getUserData();

    if (token == null || token.isEmpty || user == null) {
      emit(AuthLoggedOut());
      return;
    }

    final isValid = await authRepository.validateToken();
    if (isValid) {
      // Re-read rather than reusing the one above: validating an expired token
      // now renews it, and the token read a moment ago is the expired one.
      // Emitting that would hand every screen a token the server refuses.
      emit(AuthSuccess(token: await authRepository.getToken() ?? token, user: user));
    } else {
      await authRepository.logout();
      emit(AuthLoggedOut());
    }
  }
}