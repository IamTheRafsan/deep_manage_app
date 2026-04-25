import 'package:deep_manage_app/Model/Sale/SaleModel.dart';

abstract class SaleEvent {}

class LoadSales extends SaleEvent {
  final bool showDeleted;
  LoadSales({this.showDeleted = false});
}

class LoadSaleById extends SaleEvent {
  final String saleId;
  LoadSaleById(this.saleId);
}

class CreateSale extends SaleEvent {
  final SaleModel sale;
  CreateSale(this.sale);
}

class DeleteSale extends SaleEvent {
  final String saleId;
  DeleteSale(this.saleId);
}

class UpdateSale extends SaleEvent {
  final String saleId;
  final SaleModel sale;
  UpdateSale(this.saleId, this.sale);
}

class RestoreSale extends SaleEvent {
  final String saleId;
  RestoreSale(this.saleId);
}