import 'package:deep_manage_app/Model/Coupon/CouponModel.dart';

abstract class CouponState {}

class CouponInitial extends CouponState {}

class CouponLoading extends CouponState {}

class CouponLoaded extends CouponState {
  final List<CouponModel> coupons;
  CouponLoaded(this.coupons);
}

class CouponCreated extends CouponState {}

class CouponUpdated extends CouponState {}

class CouponDeleted extends CouponState {}

class CouponValidated extends CouponState {
  final CouponModel coupon;
  CouponValidated(this.coupon);
}

class CouponError extends CouponState {
  final String message;
  CouponError(this.message);
}
