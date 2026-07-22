import 'package:deep_manage_app/Model/PaymentCollection/PaymentCollectionModel.dart';
import '../ApiService/PaymentCollectionApi/PaymentCollectionApi.dart';

class PaymentCollectionRepository {
  final PaymentCollectionApi paymentCollectionApi;

  PaymentCollectionRepository({required this.paymentCollectionApi});

  Future<List<PaymentCollectionModel>> getPaymentCollections() =>
      paymentCollectionApi.getPaymentCollections();

  Future<PaymentCollectionModel> addPaymentCollection(Map<String, dynamic> data) =>
      paymentCollectionApi.addPaymentCollection(data);
}
