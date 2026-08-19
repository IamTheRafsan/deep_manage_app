abstract class PurchaseReturnEvent {}

class LoadPurchaseReturns extends PurchaseReturnEvent {
  final String? searchQuery;
  LoadPurchaseReturns({this.searchQuery});
}

class LoadPurchaseReturnById extends PurchaseReturnEvent {
  final int id;
  LoadPurchaseReturnById(this.id);
}

class CreatePurchaseReturn extends PurchaseReturnEvent {
  final Map<String, dynamic> data;
  CreatePurchaseReturn(this.data);
}

class UpdatePurchaseReturn extends PurchaseReturnEvent {
  final int id;
  final Map<String, dynamic> data;
  UpdatePurchaseReturn(this.id, this.data);
}

class DeletePurchaseReturn extends PurchaseReturnEvent {
  final int id;
  DeletePurchaseReturn(this.id);
}
