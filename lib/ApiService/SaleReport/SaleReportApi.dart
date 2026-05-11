import 'package:deep_manage_app/Model/Report/SaleReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

import '../../Model/SaleReport/SaleReportModel.dart';

part 'SaleReportApi.g.dart';

@RestApi()
abstract class SaleReportApi {
  factory SaleReportApi(Dio dio, {String baseUrl}) = _SaleReportApi;

  @GET('/sale-report/all')
  Future<SaleReportResponseModel> getAllSalesReport();

  @GET('/sale-report/by-date')
  Future<SaleReportResponseModel> getSalesByDateRange({
    @Query('startDate') required String startDate,
    @Query('endDate') required String endDate,
  });

  @GET('/sale-report/by-outlet/{outletId}')
  Future<SaleReportResponseModel> getSalesByOutlet({
    @Path('outletId') required int outletId,
  });

  @GET('/sale-report/by-customer/{customerId}')
  Future<SaleReportResponseModel> getSalesByCustomer({
    @Path('customerId') required String customerId,
  });

  @GET('/sale-report/by-sold-by/{soldById}')
  Future<SaleReportResponseModel> getSalesBySoldBy({
    @Path('soldById') required String soldById,
  });

  @GET('/sale-report/by-product/{productId}')
  Future<SaleReportResponseModel> getSalesByProduct({
    @Path('productId') required int productId,
  });

  @GET('/sale-report/by-payment-type/{paymentTypeId}')
  Future<SaleReportResponseModel> getSalesByPaymentType({
    @Path('paymentTypeId') required int paymentTypeId,
  });

  @GET('/sale-report/by-date-outlet')
  Future<SaleReportResponseModel> getSalesByDateRangeAndOutlet({
    @Query('startDate') required String startDate,
    @Query('endDate') required String endDate,
    @Query('outletId') required int outletId,
  });

  @GET('/sale-report/by-date-customer')
  Future<SaleReportResponseModel> getSalesByDateRangeAndCustomer({
    @Query('startDate') required String startDate,
    @Query('endDate') required String endDate,
    @Query('customerId') required String customerId,
  });

  @GET('/sale-report/by-date-sold-by')
  Future<SaleReportResponseModel> getSalesByDateRangeAndSoldBy({
    @Query('startDate') required String startDate,
    @Query('endDate') required String endDate,
    @Query('soldById') required String soldById,
  });

  @GET('/sale-report/by-date-payment-type')
  Future<SaleReportResponseModel> getSalesByDateRangeAndPaymentType({
    @Query('startDate') required String startDate,
    @Query('endDate') required String endDate,
    @Query('paymentTypeId') required int paymentTypeId,
  });
}