import '../../Model/StockTransfer/StockTransferModel.dart';

abstract class StockTransferState {}

class StockTransferInitial extends StockTransferState {}

class StockTransferLoading extends StockTransferState {}

class StockTransferLoaded extends StockTransferState {
  final List<StockTransferModel> stockTransfers;
  StockTransferLoaded(this.stockTransfers);
}

class StockTransferDetailLoaded extends StockTransferState {
  final StockTransferModel stockTransfer;
  StockTransferDetailLoaded(this.stockTransfer);
}

class StockTransferSuccess extends StockTransferState {
  final String message;
  StockTransferSuccess(this.message);
}

class StockTransferError extends StockTransferState {
  final String message;
  StockTransferError(this.message);
}
