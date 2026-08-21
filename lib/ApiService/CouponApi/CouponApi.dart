import 'package:dio/dio.dart';
import 'package:retrofit/http.dart';
import 'package:retrofit/error_logger.dart';
import 'package:deep_manage_app/Model/Coupon/CouponModel.dart';

part 'CouponApi.g.dart';

@RestApi()
abstract class CouponApi {
  factory CouponApi(Dio dio, {String baseUrl}) = _CouponApi;

  @GET("/coupon/view")
  Future<List<CouponModel>> getCoupons();

  @GET("/coupon/view/{id}")
  Future<CouponModel> getCouponById(@Path("id") String id);

  @POST("/coupon/add")
  Future<CouponModel> addCoupon(@Body() Map<String, dynamic> data);

  @PUT("/coupon/update/{id}")
  Future<CouponModel> updateCoupon(@Path("id") String id, @Body() Map<String, dynamic> data);

  @DELETE("/coupon/delete/{id}")
  Future<void> deleteCoupon(@Path("id") String id);

  @POST("/coupon/validate")
  Future<CouponModel> validateCoupon(@Query("code") String code);
}
