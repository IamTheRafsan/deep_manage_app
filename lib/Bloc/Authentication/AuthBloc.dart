import 'package:deep_manage_app/Bloc/Authentication/AuthEvent.dart';
import 'package:deep_manage_app/Bloc/Authentication/AuthState.dart';
import 'package:deep_manage_app/Repository/AuthRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckLoginStatusEvent>(_onCheckLoginStatus);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    print('🟡 [AuthBloc] AuthLoading emitted');

    try {
      print('📞 [AuthBloc] Calling authRepository.login()...');
      final token = await authRepository.login(event.email, event.password);
      print('✅ [AuthBloc] Login successful, token received');

      final user = await authRepository.getUserData();
      print('getUserData result: ${user != null ? "User found" : "User is NULL"}');

      if (user == null) {
        print('getUserData returned null!');
        throw Exception('User data not found after login');
      }

      print('🟢 [AuthBloc] Emitting AuthSuccess');

      emit(AuthSuccess(token: token, user: user));
      print('✅ [AuthBloc] AuthSuccess emitted');
    } catch (e) {
      print('❌ [AuthBloc] Error: $e');
      emit(AuthFailure(error: e.toString()));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    try {
      await authRepository.logout();
    } catch (e) {
      print('❌ [AuthBloc] Logout error: $e');
    }
    // Always emit, even if clearing storage failed: the user asked to leave.
    emit(AuthLoggedOut());
  }

  Future<void> _onCheckLoginStatus(
      CheckLoginStatusEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());

    final token = await authRepository.getToken();
    final user = await authRepository.getUserData();

    // No token or user → logged out
    if (token == null || token.isEmpty || user == null) {
      emit(AuthLoggedOut());
      return;
    }

    final isValid = await authRepository.validateToken();

    if (isValid) {
      emit(AuthSuccess(token: token, user: user));
    } else {
      await authRepository.logout();
      emit(AuthLoggedOut());
    }
  }
}