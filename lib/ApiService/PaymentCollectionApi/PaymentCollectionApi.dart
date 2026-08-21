import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/PaymentCollection/PaymentCollectionModel.dart';

part 'PaymentCollectionApi.g.dart';

@RestApi()
abstract class PaymentCollectionApi {
  factory PaymentCollectionApi(Dio dio, {String baseUrl}) = _PaymentCollectionApi;

  @GET("/payment-collection/view")
  Future<List<PaymentCollectionModel>> getPaymentCollections();

  @GET("/payment-collection/sale/{saleId}")
  Future<List<PaymentCollectionModel>> getCollectionsBySaleId(@Path("saleId") String saleId);

  @POST("/payment-collection/add")
  Future<PaymentCollectionModel> addPaymentCollection(@Body() Map<String, dynamic> data);

  @DELETE("/payment-collection/delete/{id}")
  Future<void> deletePaymentCollection(@Path("id") String id);
}
