import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/StockAdjustment/StockAdjustmentModel.dart';

part 'StockAdjustmentApi.g.dart';

@RestApi()
abstract class StockAdjustmentApi {
  factory StockAdjustmentApi(Dio dio, {String baseUrl}) = _StockAdjustmentApi;

  @POST("/stock-adjustment/add")
  Future<void> addStockAdjustment(@Body() Map<String, dynamic> data);

  @GET("/stock-adjustment/view")
  Future<dynamic> getStockAdjustments({
    @Query("page") int page = 0,
    @Query("size") int size = 10,
  });

  @GET("/stock-adjustment/view/{id}")
  Future<StockAdjustmentModel> getStockAdjustmentById(@Path("id") String id);

  @DELETE("/stock-adjustment/delete/{id}")
  Future<void> deleteStockAdjustment(@Path("id") String id);

  @PUT("/stock-adjustment/update/{id}")
  Future<void> updateStockAdjustment(@Path("id") String id, @Body() Map<String, dynamic> data);
}
