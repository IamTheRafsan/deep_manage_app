import 'package:dio/dio.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';
import 'package:deep_manage_app/Repository/UserRepository.dart';
import 'package:deep_manage_app/Service/ConnectivityService.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository userRepository;

  UserBloc({required this.userRepository}) : super(UserInitial()) {
    on<LoadUser>((event, emit) async {
      emit(UserLoading());
      try {
        final users = await userRepository.getAllUsers(
          searchQuery: event.searchQuery,
          showDeleted: event.showDeleted,
        );
        emit(UserLoaded(users));
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });

    on<LoadUserById>((event, emit) async {
      emit(UserLoading());
      try {
        final user = await userRepository.getUserById(event.userId);
        emit(UserLoadedSingle(user));
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });

    on<CreateUser>((event, emit) async {
      emit(UserLoading());
      try {
        await userRepository.userApi.addUser(event.data);
        emit(UserCreated());
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });

    on<DeleteUser>((event, emit) async {
      emit(UserLoading());
      try {
        await userRepository.deleteUser(event.userId);
        emit(UserDeleted());
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });

    on<RestoreUser>((event, emit) async {
      emit(UserLoading());
      try {
        await userRepository.restoreUser(event.userId);
        emit(UserRestored());
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });

    on<UpdateUser>((event, emit) async {
      emit(UserLoading());
      try {
        await userRepository.updateUser(event.userId, event.updatedData);
        emit(UserUpdated());
        try {
          final updatedUser = await userRepository.getUserById(event.userId);
          emit(UserLoadedSingle(updatedUser));
        } catch (_) {}
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });

    on<ChangeUserPassword>((event, emit) async {
      emit(UserLoading());
      try {
        await userRepository.changePassword(event.passwordData);
        emit(UserPasswordChanged());
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });

    on<ResetUserPassword>((event, emit) async {
      emit(UserLoading());
      try {
        await userRepository.resetPassword(event.userId, event.newPassword);
        emit(UserPasswordReset());
      } catch (e) {
        emit(UserError(_cleanError(e)));
      }
    });
  }

  String _cleanError(dynamic e) {
    if (ConnectivityService.isConnectionError(e)) {
      ConnectivityService.setOnline(false);
    }
    if (e is DioException) {
      if (e.response?.statusCode == 403) {
        return 'You do not have permission to view or manage user details.';
      }
      if (e.response?.data is Map && e.response?.data['message'] != null) {
        return e.response?.data['message'].toString() ?? 'An error occurred';
      }
      return 'Failed to connect to server. Please try again.';
    }
    String message = e.toString();
    if (message.startsWith('Exception: ')) {
      message = message.substring('Exception: '.length).trim();
    }
    return message;
  }
}
