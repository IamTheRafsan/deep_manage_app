abstract class SaleReturnEvent {}

class LoadSaleReturns extends SaleReturnEvent {}

class LoadSaleReturnById extends SaleReturnEvent {
  final int id;

  LoadSaleReturnById(this.id);
}

class CreateSaleReturn extends SaleReturnEvent {
  final Map<String, dynamic> data;

  CreateSaleReturn(this.data);
}

class UpdateSaleReturn extends SaleReturnEvent {
  final int id;
  final Map<String, dynamic> data;

  UpdateSaleReturn(this.id, this.data);
}

class DeleteSaleReturn extends SaleReturnEvent {
  final int id;

  DeleteSaleReturn(this.id);
}