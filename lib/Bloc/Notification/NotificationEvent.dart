abstract class NotificationEvent {}

class LoadNotifications extends NotificationEvent {}

class CreateNotification extends NotificationEvent {
  final Map<String, dynamic> data;
  CreateNotification(this.data);
}
