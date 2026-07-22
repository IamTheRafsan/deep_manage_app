import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/PaymentCollection/PaymentCollectionModel.dart';

part 'PaymentCollectionApi.g.dart';

@RestApi()
abstract class PaymentCollectionApi {
  factory PaymentCollectionApi(Dio dio, {String baseUrl}) = _PaymentCollectionApi;

  @GET("/api/payment-collections")
  Future<List<PaymentCollectionModel>> getPaymentCollections();

  @POST("/api/payment-collections")
  Future<PaymentCollectionModel> addPaymentCollection(@Body() Map<String, dynamic> data);
}
