import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Model/StockLedger/StockLedgerModel.dart';
import '../../Repository/StockLedgerRepository.dart';
import 'StockLedgerEvent.dart';
import 'StockLedgerState.dart';

class StockLedgerBloc extends Bloc<StockLedgerEvent, StockLedgerState> {
  final StockLedgerRepository repository;

  StockLedgerBloc(this.repository) : super(StockLedgerInitial()) {
    on<LoadStockLedger>(_onLoadStockLedger);
    on<LoadStockLedgerById>(_onLoadStockLedgerById);
  }

  Future<void> _onLoadStockLedger(
      LoadStockLedger event, Emitter<StockLedgerState> emit) async {
    emit(StockLedgerLoading());
    try {
      final response = await repository.getLedger(
        productId: event.productId,
        warehouseId: event.warehouseId,
        outletId: event.outletId,
        transactionType: event.transactionType,
        fromDate: event.fromDate,
        toDate: event.toDate,
        sourceReference: event.sourceReference,
        page: event.page,
        size: event.size,
      );
      
      final content = response['content'] as List? ?? [];
      // Page metadata is nested under "page" when the backend uses
      // page-serialization-mode=via_dto, flat otherwise.
      final meta = (response['page'] as Map<String, dynamic>?) ?? response;
      final totalPages = (meta['totalPages'] as num?)?.toInt() ?? 0;
      final totalElements = (meta['totalElements'] as num?)?.toInt() ?? 0;
      
      final ledgerEntries = content
          .map((json) => StockLedgerModel.fromJson(json as Map<String, dynamic>))
          .toList();
          
      emit(StockLedgerLoaded(ledgerEntries, totalPages, totalElements));
    } catch (e) {
      emit(StockLedgerError(e.toString()));
    }
  }

  Future<void> _onLoadStockLedgerById(
      LoadStockLedgerById event, Emitter<StockLedgerState> emit) async {
    emit(StockLedgerLoading());
    try {
      final ledger = await repository.getLedgerById(event.id);
      emit(StockLedgerDetailLoaded(ledger));
    } catch (e) {
      emit(StockLedgerError(e.toString()));
    }
  }
}
