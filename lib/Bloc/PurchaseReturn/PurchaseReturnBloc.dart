import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Repository/PurchaseReturnRepository.dart';
import 'PurchaseReturnEvent.dart';
import 'PurchaseReturnState.dart';

class PurchaseReturnBloc extends Bloc<PurchaseReturnEvent, PurchaseReturnState> {
  final PurchaseReturnRepository purchaseReturnRepository;

  PurchaseReturnBloc({required this.purchaseReturnRepository}) : super(PurchaseReturnInitial()) {
    on<LoadPurchaseReturns>(_onLoadPurchaseReturns);
    on<LoadPurchaseReturnById>(_onLoadPurchaseReturnById);
    on<CreatePurchaseReturn>(_onCreatePurchaseReturn);
    on<UpdatePurchaseReturn>(_onUpdatePurchaseReturn);
    on<DeletePurchaseReturn>(_onDeletePurchaseReturn);
  }

  Future<void> _onLoadPurchaseReturns(
      LoadPurchaseReturns event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      final returns = await purchaseReturnRepository.getPurchaseReturns();
      emit(PurchaseReturnLoaded(returns));
    } catch (e) {
      emit(PurchaseReturnError(e.toString()));
    }
  }

  Future<void> _onLoadPurchaseReturnById(
      LoadPurchaseReturnById event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      final returnModel = await purchaseReturnRepository.getPurchaseReturnById(event.id);
      emit(PurchaseReturnLoadedSingle(returnModel));
    } catch (e) {
      emit(PurchaseReturnError(e.toString()));
    }
  }

  Future<void> _onCreatePurchaseReturn(
      CreatePurchaseReturn event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      await purchaseReturnRepository.addPurchaseReturn(event.data);
      emit(PurchaseReturnCreated("Purchase return created successfully."));
    } catch (e) {
      emit(PurchaseReturnError(e.toString()));
    }
  }

  Future<void> _onUpdatePurchaseReturn(
      UpdatePurchaseReturn event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      await purchaseReturnRepository.updatePurchaseReturn(event.id, event.data);
      emit(PurchaseReturnUpdated("Purchase return updated successfully."));
    } catch (e) {
      emit(PurchaseReturnError(e.toString()));
    }
  }

  Future<void> _onDeletePurchaseReturn(
      DeletePurchaseReturn event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      await purchaseReturnRepository.deletePurchaseReturn(event.id);
      emit(PurchaseReturnDeleted("Purchase return deleted successfully."));
    } catch (e) {
      emit(PurchaseReturnError(e.toString()));
    }
  }
}
