abstract class PaymentCollectionEvent {}

class LoadPaymentCollections extends PaymentCollectionEvent {}

class CreatePaymentCollection extends PaymentCollectionEvent {
  final Map<String, dynamic> data;
  CreatePaymentCollection(this.data);
}
