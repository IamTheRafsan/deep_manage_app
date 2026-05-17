import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'PurchaseReportApi.g.dart';

@RestApi()
abstract class PurchaseReportApi {
  factory PurchaseReportApi(Dio dio, {String baseUrl}) = _PurchaseReportApi;

  @GET("/purchase-report")
  Future<PurchaseReportModel> getPurchaseReport({
    @Query("startDate") String? startDate,
    @Query("endDate") String? endDate,
    @Query("warehouseId") int? warehouseId,
    @Query("supplierId") String? supplierId,
    @Query("purchasedById") String? purchasedById,
    @Query("productId") int? productId,
    @Query("paymentTypeId") int? paymentTypeId,
    @Query("reference") String? reference,
  });

}
