import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Repository/SaleReturnRepository.dart';
import 'SaleReturnEvent.dart';
import 'SaleReturnState.dart';

class SaleReturnBloc extends Bloc<SaleReturnEvent, SaleReturnState> {
  final SaleReturnRepository saleReturnRepository;

  SaleReturnBloc({
    required this.saleReturnRepository,
  }) : super(SaleReturnInitial()) {
    on<LoadSaleReturns>(_loadSaleReturns);
    on<LoadSaleReturnById>(_loadSaleReturnById);
    on<CreateSaleReturn>(_createSaleReturn);
    on<UpdateSaleReturn>(_updateSaleReturn);
    on<DeleteSaleReturn>(_deleteSaleReturn);
  }

  Future<void> _loadSaleReturns(
      LoadSaleReturns event,
      Emitter<SaleReturnState> emit,
      ) async {
    emit(SaleReturnLoading());

    try {
      final result = await saleReturnRepository.getSaleReturns();
      emit(SaleReturnLoaded(result));
    } catch (e) {
      emit(SaleReturnError("Failed to load sale returns"));
    }
  }

  Future<void> _loadSaleReturnById(
      LoadSaleReturnById event,
      Emitter<SaleReturnState> emit,
      ) async {
    emit(SaleReturnLoading());

    try {
      final result = await saleReturnRepository.getSaleReturnById(event.id);
      emit(SaleReturnLoadedSingle(result));
    } catch (e) {
      emit(SaleReturnError("Failed to load sale return"));
    }
  }

  Future<void> _createSaleReturn(
      CreateSaleReturn event,
      Emitter<SaleReturnState> emit,
      ) async {
    emit(SaleReturnLoading());

    try {
      await saleReturnRepository.addSaleReturn(event.data);
      emit(SaleReturnCreated());
    } catch (e) {
      emit(SaleReturnError("Failed to create sale return"));
    }
  }

  Future<void> _updateSaleReturn(
      UpdateSaleReturn event,
      Emitter<SaleReturnState> emit,
      ) async {
    emit(SaleReturnLoading());

    try {
      await saleReturnRepository.updateSaleReturn(event.id, event.data);
      emit(SaleReturnUpdated());
    } catch (e) {
      emit(SaleReturnError("Failed to update sale return"));
    }
  }

  Future<void> _deleteSaleReturn(
      DeleteSaleReturn event,
      Emitter<SaleReturnState> emit,
      ) async {
    emit(SaleReturnLoading());

    try {
      await saleReturnRepository.deleteSaleReturn(event.id);
      emit(SaleReturnDeleted());
    } catch (e) {
      emit(SaleReturnError("Failed to delete sale return"));
    }
  }
}