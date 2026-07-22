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
