abstract class CouponEvent {}

class LoadCoupons extends CouponEvent {}

class CreateCoupon extends CouponEvent {
  final Map<String, dynamic> data;
  CreateCoupon(this.data);
}
