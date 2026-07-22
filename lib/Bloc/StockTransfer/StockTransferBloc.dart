import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Repository/StockTransferRepository.dart';
import 'StockTransferEvent.dart';
import 'StockTransferState.dart';

class StockTransferBloc extends Bloc<StockTransferEvent, StockTransferState> {
  final StockTransferRepository repository;

  StockTransferBloc(this.repository) : super(StockTransferInitial()) {
    on<LoadStockTransfers>(_onLoadStockTransfers);
    on<LoadStockTransferById>(_onLoadStockTransferById);
    on<CreateStockTransfer>(_onCreateStockTransfer);
    on<UpdateStockTransfer>(_onUpdateStockTransfer);
    on<DeleteStockTransfer>(_onDeleteStockTransfer);
  }

  Future<void> _onLoadStockTransfers(
      LoadStockTransfers event, Emitter<StockTransferState> emit) async {
    emit(StockTransferLoading());
    try {
      final transfers = await repository.getStockTransfers();
      emit(StockTransferLoaded(transfers));
    } catch (e) {
      emit(StockTransferError(e.toString()));
    }
  }

  Future<void> _onLoadStockTransferById(
      LoadStockTransferById event, Emitter<StockTransferState> emit) async {
    emit(StockTransferLoading());
    try {
      final transfer = await repository.getStockTransferById(event.id);
      emit(StockTransferDetailLoaded(transfer));
    } catch (e) {
      emit(StockTransferError(e.toString()));
    }
  }

  Future<void> _onCreateStockTransfer(
      CreateStockTransfer event, Emitter<StockTransferState> emit) async {
    emit(StockTransferLoading());
    try {
      await repository.createStockTransfer(event.model);
      emit(StockTransferSuccess("Stock transfer created successfully"));
    } catch (e) {
      emit(StockTransferError(e.toString()));
    }
  }

  Future<void> _onUpdateStockTransfer(
      UpdateStockTransfer event, Emitter<StockTransferState> emit) async {
    emit(StockTransferLoading());
    try {
      await repository.updateStockTransfer(event.id, event.model);
      emit(StockTransferSuccess("Stock transfer updated successfully"));
    } catch (e) {
      emit(StockTransferError(e.toString()));
    }
  }

  Future<void> _onDeleteStockTransfer(
      DeleteStockTransfer event, Emitter<StockTransferState> emit) async {
    emit(StockTransferLoading());
    try {
      await repository.deleteStockTransfer(event.id);
      emit(StockTransferSuccess("Stock transfer deleted successfully"));
    } catch (e) {
      emit(StockTransferError(e.toString()));
    }
  }
}
