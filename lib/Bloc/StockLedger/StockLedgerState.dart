import '../../Model/StockLedger/StockLedgerModel.dart';

abstract class StockLedgerState {}

class StockLedgerInitial extends StockLedgerState {}

class StockLedgerLoading extends StockLedgerState {}

class StockLedgerLoaded extends StockLedgerState {
  final List<StockLedgerModel> ledgerEntries;
  final int totalPages;
  final int totalElements;

  StockLedgerLoaded(this.ledgerEntries, this.totalPages, this.totalElements);
}

class StockLedgerDetailLoaded extends StockLedgerState {
  final StockLedgerModel ledgerEntry;
  StockLedgerDetailLoaded(this.ledgerEntry);
}

class StockLedgerError extends StockLedgerState {
  final String message;
  StockLedgerError(this.message);
}
