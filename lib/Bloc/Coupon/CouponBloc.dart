import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/CouponRepository.dart';
import 'CouponEvent.dart';
import 'CouponState.dart';

class CouponBloc extends Bloc<CouponEvent, CouponState> {
  final CouponRepository couponRepository;

  CouponBloc({required this.couponRepository}) : super(CouponInitial()) {
    on<LoadCoupons>((event, emit) async {
      emit(CouponLoading());
      try {
        final coupons = await couponRepository.getCoupons();
        final filtered = coupons.where((c) => !c.deleted).toList();
        emit(CouponLoaded(filtered));
      } catch (e) {
        emit(CouponError(e.toString()));
      }
    });

    on<CreateCoupon>((event, emit) async {
      emit(CouponLoading());
      try {
        await couponRepository.addCoupon(event.data);
        emit(CouponCreated());
      } catch (e) {
        emit(CouponError(e.toString()));
      }
    });
  }
}
