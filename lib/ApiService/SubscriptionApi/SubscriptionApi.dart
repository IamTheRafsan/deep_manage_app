import 'package:dio/dio.dart';
import 'package:deep_manage_app/Model/Subscription/SubscriptionStatusModel.dart';

class SubscriptionApi {
  final Dio _dio;

  SubscriptionApi(this._dio);

  Future<SubscriptionStatusModel> getStatus() async {
    final response = await _dio.get('/subscription/status');
    return SubscriptionStatusModel.fromJson(
        response.data as Map<String, dynamic>);
  }

  Future<SubscriptionStatusModel> submitRequest({
    required String bkashSenderNumber,
    String? bkashTransactionRef,
    required double amount,
    int months = 1,
  }) async {
    final response = await _dio.post('/subscription/request', data: {
      'bkashSenderNumber': bkashSenderNumber,
      if (bkashTransactionRef != null)
        'bkashTransactionRef': bkashTransactionRef,
      'amount': amount,
      'months': months,
    });
    return SubscriptionStatusModel.fromJson(
        response.data as Map<String, dynamic>);
  }
}
