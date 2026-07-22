import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/ShopSettings/ShopSettingsModel.dart';

part 'ShopSettingsApi.g.dart';

@RestApi()
abstract class ShopSettingsApi {
  factory ShopSettingsApi(Dio dio, {String baseUrl}) = _ShopSettingsApi;

  @GET("/api/shop-settings")
  Future<ShopSettingsModel> getShopSettings();

  @POST("/api/shop-settings")
  Future<ShopSettingsModel> saveShopSettings(@Body() Map<String, dynamic> data);
}
