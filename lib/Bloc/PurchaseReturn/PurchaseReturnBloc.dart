import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Repository/PurchaseReturnRepository.dart';
import '../../Utility/ErrorHandler.dart';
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
      var returns = await purchaseReturnRepository.getPurchaseReturns();
      if (event.searchQuery != null && event.searchQuery!.isNotEmpty) {
        final query = event.searchQuery!.toLowerCase();
        returns = returns.where((r) {
          final refMatch = r.reference != null && r.reference!.toLowerCase().contains(query);
          final reasonMatch = r.reason != null && r.reason!.toLowerCase().contains(query);
          return refMatch || reasonMatch;
        }).toList();
      }
      emit(PurchaseReturnLoaded(returns));
    } catch (e) {
      emit(PurchaseReturnError(ErrorHandler.parseErrorMessage(e)));
    }
  }

  Future<void> _onLoadPurchaseReturnById(
      LoadPurchaseReturnById event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      final returnModel = await purchaseReturnRepository.getPurchaseReturnById(event.id);
      emit(PurchaseReturnLoadedSingle(returnModel));
    } catch (e) {
      emit(PurchaseReturnError(ErrorHandler.parseErrorMessage(e)));
    }
  }

  Future<void> _onCreatePurchaseReturn(
      CreatePurchaseReturn event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      await purchaseReturnRepository.addPurchaseReturn(event.data);
      emit(PurchaseReturnCreated("Purchase return created successfully."));
    } catch (e) {
      emit(PurchaseReturnError(ErrorHandler.parseErrorMessage(e)));
    }
  }

  Future<void> _onUpdatePurchaseReturn(
      UpdatePurchaseReturn event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      await purchaseReturnRepository.updatePurchaseReturn(event.id, event.data);
      emit(PurchaseReturnUpdated("Purchase return updated successfully."));
    } catch (e) {
      emit(PurchaseReturnError(ErrorHandler.parseErrorMessage(e)));
    }
  }

  Future<void> _onDeletePurchaseReturn(
      DeletePurchaseReturn event, Emitter<PurchaseReturnState> emit) async {
    emit(PurchaseReturnLoading());
    try {
      await purchaseReturnRepository.deletePurchaseReturn(event.id);
      emit(PurchaseReturnDeleted("Purchase return deleted successfully."));
    } catch (e) {
      emit(PurchaseReturnError(ErrorHandler.parseErrorMessage(e)));
    }
  }
}
