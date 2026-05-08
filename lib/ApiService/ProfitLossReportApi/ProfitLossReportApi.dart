import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';

part 'ProfitLossReportApi.g.dart';

@RestApi()
abstract class ProfitLossReportApi {
  factory ProfitLossReportApi(Dio dio, {String baseUrl}) = _ProfitLossReportApi;

  @GET('/profit-loss-report/all')
  Future<ProfitLossReportModel> getOverallProfitLoss();

  @GET('/profit-loss-report/by-date')
  Future<ProfitLossReportModel> getProfitLossByDateRange(
      @Query('startDate') String startDate,
      @Query('endDate') String endDate,
      );

  @GET('/profit-loss-report/by-outlet/{outletId}')
  Future<ProfitLossReportModel> getProfitLossByOutlet(
      @Path('outletId') int outletId,
      );

  @GET('/profit-loss-report/by-date-outlet')
  Future<ProfitLossReportModel> getProfitLossByDateAndOutlet(
      @Query('startDate') String startDate,
      @Query('endDate') String endDate,
      @Query('outletId') int outletId,
      );
}