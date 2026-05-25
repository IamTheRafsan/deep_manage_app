import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';

part 'ProfitLossReportApi.g.dart';

@RestApi()
abstract class ProfitLossReportApi {
  factory ProfitLossReportApi(Dio dio, {String baseUrl}) = _ProfitLossReportApi;

  @GET("/profit-loss-report")
  Future<ProfitLossReportModel> getProfitLossReport({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("outletId") int? outletId,
    @Query("warehouseId") int? warehouseId,
    @Query("expenseCategoryId") int? expenseCategoryId,
    @Query("depositCategoryId") int? depositCategoryId,
  });
}