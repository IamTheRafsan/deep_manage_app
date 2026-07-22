abstract class StockLedgerEvent {}

class LoadStockLedger extends StockLedgerEvent {
  final int? productId;
  final int? warehouseId;
  final int? outletId;
  final String? transactionType;
  final String? fromDate;
  final String? toDate;
  final String? sourceReference;
  final int page;
  final int size;

  LoadStockLedger({
    this.productId,
    this.warehouseId,
    this.outletId,
    this.transactionType,
    this.fromDate,
    this.toDate,
    this.sourceReference,
    this.page = 0,
    this.size = 20,
  });
}

class LoadStockLedgerById extends StockLedgerEvent {
  final int id;
  LoadStockLedgerById(this.id);
}
