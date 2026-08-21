import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/TaxRate/TaxRateModel.dart';

part 'TaxRateApi.g.dart';

@RestApi()
abstract class TaxRateApi {
  factory TaxRateApi(Dio dio, {String baseUrl}) = _TaxRateApi;

  @GET("/tax-rate/view")
  Future<List<TaxRateModel>> getTaxRates();

  @GET("/tax-rate/view/{id}")
  Future<TaxRateModel> getTaxRateById(@Path("id") String id);

  @POST("/tax-rate/add")
  Future<TaxRateModel> addTaxRate(@Body() Map<String, dynamic> data);

  @PUT("/tax-rate/update/{id}")
  Future<TaxRateModel> updateTaxRate(@Path("id") String id, @Body() Map<String, dynamic> data);

  @DELETE("/tax-rate/delete/{id}")
  Future<void> deleteTaxRate(@Path("id") String id);
}
