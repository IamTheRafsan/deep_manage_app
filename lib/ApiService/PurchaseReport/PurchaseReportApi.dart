import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'PurchaseReportApi.g.dart';

@RestApi()
abstract class PurchaseReportApi {
  factory PurchaseReportApi(Dio dio, {String baseUrl}) = _PurchaseReportApi;

  @GET("/purchase-report/all")
  Future<PurchaseReportModel> getPurchaseReport();

  @GET("/purchase-report/by-date")
  Future<PurchaseReportModel> getPurchaseReportByDate(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
  );

  @GET("/purchase-report/by-warehouse/{warehouseId}")
  Future<PurchaseReportModel> getPurchaseReportByWarehouse(
    @Path('warehouseId') int warehouseId,
  );

  @GET("/purchase-report/by-supplier/{supplierId}")
  Future<PurchaseReportModel> getPurchaseReportBySupplier(
    @Path('supplierId') String supplierId,
  );

  @GET("/purchase-report/by-purchased-by/{userId}")
  Future<PurchaseReportModel> getPurchaseReportByPurchasedBy(
    @Path('userId') String userId,
  );

  @GET("/purchase-report/by-product/{productId}")
  Future<PurchaseReportModel> getPurchaseReportByProduct(
    @Path('productId') int productId,
  );

  @GET("/purchase-report/by-payment-type/{paymentTypeId}")
  Future<PurchaseReportModel> getPurchaseReportByPaymentType(
    @Path('paymentTypeId') int paymentTypeId,
  );

  @GET("/purchase-report/by-date-warehouse")
  Future<PurchaseReportModel> getPurchaseReportByDateAndWarehouse(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('warehouseId') int warehouseId,
  );

  @GET("/purchase-report/by-date-supplier")
  Future<PurchaseReportModel> getPurchaseReportByDateAndSupplier(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('supplierId') String supplierId,
  );

  @GET("/purchase-report/by-date-purchased-by")
  Future<PurchaseReportModel> getPurchaseReportByDateAndPurchasedBy(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('userId') String userId,
  );

  @GET("/purchase-report/by-date-payment-type")
  Future<PurchaseReportModel> getPurchaseReportByDateAndPaymentType(
    @Query('startDate') String startDate,
    @Query('endDate') String endDate,
    @Query('paymentTypeId') int paymentTypeId,
  );
}
