import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/Notification/NotificationModel.dart';

part 'NotificationApi.g.dart';

@RestApi()
abstract class NotificationApi {
  factory NotificationApi(Dio dio, {String baseUrl}) = _NotificationApi;

  @GET("/api/notifications")
  Future<List<NotificationModel>> getNotifications();

  @POST("/api/notifications")
  Future<NotificationModel> addNotification(@Body() Map<String, dynamic> data);
}
