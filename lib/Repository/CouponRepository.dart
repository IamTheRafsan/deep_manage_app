import 'package:deep_manage_app/Model/Coupon/CouponModel.dart';
import '../ApiService/CouponApi/CouponApi.dart';

class CouponRepository {
  final CouponApi couponApi;

  CouponRepository({required this.couponApi});

  Future<List<CouponModel>> getCoupons() => couponApi.getCoupons();

  Future<CouponModel> addCoupon(Map<String, dynamic> data) =>
      couponApi.addCoupon(data);
}
