import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:retrofit/error_logger.dart';

import '../../Model/StockReport/StockReportModel.dart';

part 'StockReportApi.g.dart';

@RestApi()
abstract class StockReportApi {
  factory StockReportApi(
      Dio dio, {
        String baseUrl,
        ParseErrorLogger? errorLogger,
      }) = _StockReportApi;

  @GET('/stock-report/products/all')
  Future<StockReportModel> getAllProductsStockReport();

  @GET('/stock-report/products/by-brand/{brandId}')
  Future<StockReportModel> getStockByBrand(
      @Path('brandId') int brandId,
      );

  @GET('/stock-report/products/by-category/{categoryId}')
  Future<StockReportModel> getStockByCategory(
      @Path('categoryId') int categoryId,
      );

  @GET('/stock-report/products/by-status/{status}')
  Future<StockReportModel> getStockByStatus(
      @Path('status') String status,
      );

  @GET('/stock-report/products/by-brand-category')
  Future<StockReportModel> getStockByBrandAndCategory(
      @Query('brandId') int brandId,
      @Query('categoryId') int categoryId,
      );

  @GET('/stock-report/products/low-stock')
  Future<StockReportModel> getLowStockReport(
      @Query('threshold') double threshold,
      );

  @GET('/stock-report/products/out-of-stock')
  Future<StockReportModel> getOutOfStockReport();
}