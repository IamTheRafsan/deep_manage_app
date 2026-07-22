import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/Dashboard/DashboardModel.dart';

part 'DashboardApi.g.dart';

@RestApi()
abstract class DashboardApi {
  factory DashboardApi(Dio dio, {String baseUrl}) = _DashboardApi;

  @GET("/dashboard/summary")
  Future<DashboardModel> getDashboardSummary();
}
