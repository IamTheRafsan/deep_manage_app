import 'package:deep_manage_app/Model/Notification/NotificationModel.dart';
import '../ApiService/NotificationApi/NotificationApi.dart';

class NotificationRepository {
  final NotificationApi notificationApi;

  NotificationRepository({required this.notificationApi});

  Future<List<NotificationModel>> getNotifications() {
    return notificationApi.getNotifications();
  }

  Future<NotificationModel> addNotification(Map<String, dynamic> data) {
    return notificationApi.addNotification(data);
  }
}
