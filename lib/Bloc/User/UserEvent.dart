abstract class UserEvent {}

class LoadUser extends UserEvent {
  final String? searchQuery;
  final bool showDeleted;
  LoadUser({this.searchQuery, this.showDeleted = false});
}

class LoadUserById extends UserEvent {
  final String userId;
  LoadUserById(this.userId);
}

class CreateUser extends UserEvent {
  final Map<String, dynamic> data;
  CreateUser(this.data);
}

class DeleteUser extends UserEvent {
  final String userId;
  DeleteUser(this.userId);
}

class UpdateUser extends UserEvent {
  final String userId;
  final Map<String, dynamic> updatedData;
  UpdateUser(this.userId, this.updatedData);
}

class ChangeUserPassword extends UserEvent {
  final Map<String, dynamic> passwordData;
  ChangeUserPassword(this.passwordData);
}

/// An admin setting someone else's password, with no current one to supply.
class ResetUserPassword extends UserEvent {
  final String userId;
  final String newPassword;
  ResetUserPassword(this.userId, this.newPassword);
}

class RestoreUser extends UserEvent {
  final String userId;
  RestoreUser(this.userId);
}
