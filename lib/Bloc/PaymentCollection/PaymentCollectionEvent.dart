abstract class PaymentCollectionEvent {}

class LoadPaymentCollections extends PaymentCollectionEvent {}

class LoadCollectionsBySale extends PaymentCollectionEvent {
  final String saleId;
  LoadCollectionsBySale(this.saleId);
}

class CreatePaymentCollection extends PaymentCollectionEvent {
  final Map<String, dynamic> data;
  CreatePaymentCollection(this.data);
}

class DeletePaymentCollection extends PaymentCollectionEvent {
  final String id;
  DeletePaymentCollection(this.id);
}
