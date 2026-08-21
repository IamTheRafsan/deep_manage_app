import 'package:deep_manage_app/Model/PaymentCollection/PaymentCollectionModel.dart';

abstract class PaymentCollectionState {}

class PaymentCollectionInitial extends PaymentCollectionState {}

class PaymentCollectionLoading extends PaymentCollectionState {}

class PaymentCollectionLoaded extends PaymentCollectionState {
  final List<PaymentCollectionModel> paymentCollections;
  PaymentCollectionLoaded(this.paymentCollections);
}

class PaymentCollectionCreated extends PaymentCollectionState {}

class PaymentCollectionDeleted extends PaymentCollectionState {}

class PaymentCollectionError extends PaymentCollectionState {
  final String message;
  PaymentCollectionError(this.message);
}
