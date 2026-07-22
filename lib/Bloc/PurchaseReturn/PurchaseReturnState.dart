import '../../Model/PurchaseReturn/PurchaseReturnModel.dart';

abstract class PurchaseReturnState {}

class PurchaseReturnInitial extends PurchaseReturnState {}

class PurchaseReturnLoading extends PurchaseReturnState {}

class PurchaseReturnLoaded extends PurchaseReturnState {
  final List<PurchaseReturnModel> purchaseReturns;
  PurchaseReturnLoaded(this.purchaseReturns);
}

class PurchaseReturnLoadedSingle extends PurchaseReturnState {
  final PurchaseReturnModel purchaseReturn;
  PurchaseReturnLoadedSingle(this.purchaseReturn);
}

class PurchaseReturnCreated extends PurchaseReturnState {
  final String message;
  PurchaseReturnCreated(this.message);
}

class PurchaseReturnUpdated extends PurchaseReturnState {
  final String message;
  PurchaseReturnUpdated(this.message);
}

class PurchaseReturnDeleted extends PurchaseReturnState {
  final String message;
  PurchaseReturnDeleted(this.message);
}

class PurchaseReturnError extends PurchaseReturnState {
  final String message;
  PurchaseReturnError(this.message);
}
