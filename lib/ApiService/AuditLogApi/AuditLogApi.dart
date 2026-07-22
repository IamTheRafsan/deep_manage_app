import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'AuditLogApi.g.dart';

@RestApi()
abstract class AuditLogApi {
  factory AuditLogApi(Dio dio, {String baseUrl}) = _AuditLogApi;

  @GET("/audit-log")
  Future<dynamic> getAuditLogs({
    @Query("page") int page = 0,
    @Query("size") int size = 20,
    @Query("entityType") String? entityType,
    @Query("action") String? action,
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
  });
}
