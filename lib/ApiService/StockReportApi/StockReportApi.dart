import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:retrofit/error_logger.dart';

import '../../Model/StockReport/StockReportModel.dart';

part 'StockReportApi.g.dart';

@RestApi()
abstract class StockReportApi {
  factory StockReportApi(Dio dio, {String baseUrl}) = _StockReportApi;

  @GET("/stock-report")
  Future<StockReportModel> getStockReport({
    @Query("warehouseId") int? warehouseId,
    @Query("outletId") int? outletId,
    @Query("categoryId") int? categoryId,
    @Query("status") String? status,
    @Query("page") int? page,
    @Query("size") int? size,
    @Query("sort") String? sort,
  });

  @GET("/stock-report/dead-stock")
  Future<StockReportModel> getDeadStockReport({
    @Query("warehouseId") int? warehouseId,
    @Query("outletId") int? outletId,
    @Query("categoryId") int? categoryId,
    @Query("status") String? status,
    @Query("daysThreshold") int? daysThreshold,
    @Query("page") int? page,
    @Query("size") int? size,
    @Query("sort") String? sort,
  });
}