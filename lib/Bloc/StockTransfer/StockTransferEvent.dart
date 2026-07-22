import '../../Model/StockTransfer/StockTransferModel.dart';

abstract class StockTransferEvent {}

class LoadStockTransfers extends StockTransferEvent {}

class LoadStockTransferById extends StockTransferEvent {
  final int id;
  LoadStockTransferById(this.id);
}

class CreateStockTransfer extends StockTransferEvent {
  final StockTransferModel model;
  CreateStockTransfer(this.model);
}

class UpdateStockTransfer extends StockTransferEvent {
  final int id;
  final StockTransferModel model;
  UpdateStockTransfer(this.id, this.model);
}

class DeleteStockTransfer extends StockTransferEvent {
  final int id;
  DeleteStockTransfer(this.id);
}
