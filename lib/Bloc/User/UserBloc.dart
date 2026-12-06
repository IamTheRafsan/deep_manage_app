import 'dart:async';

import '../../Utility/ErrorHandler.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';
import 'package:deep_manage_app/Model/User/UserModel.dart';
import 'package:deep_manage_app/Repository/UserRepository.dart';
import 'package:deep_manage_app/Service/ConnectivityService.dart';
import 'package:deep_manage_app/Service/OfflineDatabaseService.dart';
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
        // Only the full active list is the offline copy (customers, staff).
        final query = event.searchQuery?.trim() ?? '';
        if (query.isEmpty && !event.showDeleted) {
          unawaited(OfflineDatabaseService.cacheList(
              OfflineDatabaseService.users, users.map((u) => u.toJson()).toList()));
        }
        emit(UserLoaded(users));
      } catch (e) {
        if (!event.showDeleted && OfflineDatabaseService.canServeFromCache(e)) {
          final cached = await OfflineDatabaseService.getCachedList(OfflineDatabaseService.users);
          if (cached.isNotEmpty) {
            final users = cached
                .map(UserModel.fromJson)
                .where((u) => !u.deleted && _matches(u, event.searchQuery))
                .toList();
            emit(UserLoaded(users));
            return;
          }
        }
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
      ConnectivityService.reportRequestFailure();
    }
    return ErrorHandler.parseErrorMessage(e);
  }

  /// Local stand-in for the server search while offline.
  static bool _matches(UserModel u, String? query) {
    final q = query?.trim().toLowerCase() ?? '';
    if (q.isEmpty) return true;
    return '${u.firstName} ${u.lastName}'.toLowerCase().contains(q) ||
        u.email.toLowerCase().contains(q) ||
        u.mobile.toLowerCase().contains(q);
  }
}
