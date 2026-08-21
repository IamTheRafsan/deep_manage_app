import 'package:dio/dio.dart';
import 'package:dio/dio.dart' hide Headers;
import 'package:retrofit/http.dart';
import 'package:retrofit/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/Sale/SaleModel.dart';

part 'SaleApi.g.dart';

@RestApi()
abstract class SaleApi {
  factory SaleApi(Dio dio, {String baseUrl}) = _SaleApi;

  @POST("/sale/add")
  Future<void> addSale(@Body() Map<String, dynamic> data);

  @GET("/sale/view")
  Future<dynamic> getSales({
    @Query("page") int page = 0,
    @Query("size") int size = 10,
  });

  @GET("/sale/due-sales")
  Future<List<SaleModel>> getDueSales();

  @GET("/sale/view/{id}")
  Future<SaleModel> getSaleById(@Path("id") String id);

  @DELETE("/sale/delete/{id}")
  Future<void> deleteSale(@Path("id") String id);

  @PUT("/sale/update/{id}")
  Future<void> updateSale(@Path("id") String id, @Body() Map<String, dynamic> data);

  @GET("/sale/view/{id}/pdf")
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> getSalePdf(@Path("id") String id);

  @GET("/sale/export")
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> exportSalesCsv();
}