abstract class CouponEvent {}

class LoadCoupons extends CouponEvent {}

class CreateCoupon extends CouponEvent {
  final Map<String, dynamic> data;
  CreateCoupon(this.data);
}

class UpdateCoupon extends CouponEvent {
  final String id;
  final Map<String, dynamic> data;
  UpdateCoupon({required this.id, required this.data});
}

class DeleteCoupon extends CouponEvent {
  final String id;
  DeleteCoupon(this.id);
}

class ValidateCoupon extends CouponEvent {
  final String code;
  ValidateCoupon(this.code);
}
