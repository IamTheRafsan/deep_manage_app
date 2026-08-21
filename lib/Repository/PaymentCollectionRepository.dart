import 'package:deep_manage_app/Model/PaymentCollection/PaymentCollectionModel.dart';
import '../ApiService/PaymentCollectionApi/PaymentCollectionApi.dart';

class PaymentCollectionRepository {
  final PaymentCollectionApi paymentCollectionApi;

  PaymentCollectionRepository({required this.paymentCollectionApi});

  Future<List<PaymentCollectionModel>> getPaymentCollections() =>
      paymentCollectionApi.getPaymentCollections();

  Future<List<PaymentCollectionModel>> getCollectionsBySaleId(String saleId) =>
      paymentCollectionApi.getCollectionsBySaleId(saleId);

  Future<PaymentCollectionModel> addPaymentCollection(Map<String, dynamic> data) =>
      paymentCollectionApi.addPaymentCollection(data);

  Future<void> deletePaymentCollection(String id) =>
      paymentCollectionApi.deletePaymentCollection(id);
}
