import 'package:deep_manage_app/ApiService/SubscriptionApi/SubscriptionApi.dart';
import 'package:deep_manage_app/Model/Subscription/SubscriptionStatusModel.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the current subscription status for the logged-in tenant.
///
/// Loaded once after login and refreshed when the subscription screen opens.
/// All premium-gated widgets read from this cubit to decide whether to show
/// the lock overlay.
class SubscriptionCubit extends Cubit<SubscriptionStatusModel> {
  final SubscriptionApi _api;

  SubscriptionCubit(this._api) : super(SubscriptionStatusModel.free());

  /// Fetches fresh subscription status from the backend.
  /// Safe to call multiple times — always overwrites with latest server state.
  Future<void> loadStatus() async {
    try {
      final status = await _api.getStatus();
      emit(status);
    } catch (_) {
      // Non-critical: if status fetch fails, keep existing state.
      // The app remains usable; premium features just stay locked.
    }
  }

  /// Submits a bKash payment request and updates state to PENDING.
  Future<void> submitRequest({
    required String bkashSenderNumber,
    String? bkashTransactionRef,
    required double amount,
    int months = 1,
  }) async {
    final updated = await _api.submitRequest(
      bkashSenderNumber: bkashSenderNumber,
      bkashTransactionRef: bkashTransactionRef,
      amount: amount,
      months: months,
    );
    emit(updated);
  }

  /// Resets to free state on logout.
  void reset() => emit(SubscriptionStatusModel.free());
}
