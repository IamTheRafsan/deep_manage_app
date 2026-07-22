import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../Model/StockTransfer/StockTransferModel.dart';

part 'StockTransferApi.g.dart';

@RestApi()
abstract class StockTransferApi {
  factory StockTransferApi(Dio dio, {String baseUrl}) = _StockTransferApi;

  @GET("/stock-transfer/view")
  Future<List<StockTransferModel>> getStockTransfers();

  @GET("/stock-transfer/view/{id}")
  Future<StockTransferModel> getStockTransferById(@Path("id") int id);

  @POST("/stock-transfer/add")
  Future<StockTransferModel> createStockTransfer(@Body() Map<String, dynamic> body);

  @PUT("/stock-transfer/update/{id}")
  Future<StockTransferModel> updateStockTransfer(
      @Path("id") int id, @Body() Map<String, dynamic> body);

  @DELETE("/stock-transfer/delete/{id}")
  Future<void> deleteStockTransfer(@Path("id") int id);
}
