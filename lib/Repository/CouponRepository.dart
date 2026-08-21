import 'package:deep_manage_app/Model/Coupon/CouponModel.dart';
import '../ApiService/CouponApi/CouponApi.dart';

class CouponRepository {
  final CouponApi couponApi;

  CouponRepository({required this.couponApi});

  Future<List<CouponModel>> getCoupons() => couponApi.getCoupons();

  Future<CouponModel> getCouponById(String id) => couponApi.getCouponById(id);

  Future<CouponModel> addCoupon(Map<String, dynamic> data) =>
      couponApi.addCoupon(data);

  Future<CouponModel> updateCoupon(String id, Map<String, dynamic> data) =>
      couponApi.updateCoupon(id, data);

  Future<void> deleteCoupon(String id) => couponApi.deleteCoupon(id);

  Future<CouponModel> validateCoupon(String code) => couponApi.validateCoupon(code);
}
