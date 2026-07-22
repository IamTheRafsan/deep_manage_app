import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/Coupon/CouponModel.dart';

part 'CouponApi.g.dart';

@RestApi()
abstract class CouponApi {
  factory CouponApi(Dio dio, {String baseUrl}) = _CouponApi;

  @GET("/api/coupons")
  Future<List<CouponModel>> getCoupons();

  @POST("/api/coupons")
  Future<CouponModel> addCoupon(@Body() Map<String, dynamic> data);
}
