import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/TaxRate/TaxRateModel.dart';

part 'TaxRateApi.g.dart';

@RestApi()
abstract class TaxRateApi {
  factory TaxRateApi(Dio dio, {String baseUrl}) = _TaxRateApi;

  @GET("/api/tax-rates")
  Future<List<TaxRateModel>> getTaxRates();

  @POST("/api/tax-rates")
  Future<TaxRateModel> addTaxRate(@Body() Map<String, dynamic> data);
}
