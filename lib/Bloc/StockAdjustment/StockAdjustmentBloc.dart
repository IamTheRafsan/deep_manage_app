import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/StockAdjustmentRepository.dart';
import 'StockAdjustmentEvent.dart';
import 'StockAdjustmentState.dart';

class StockAdjustmentBloc extends Bloc<StockAdjustmentEvent, StockAdjustmentState> {
  final StockAdjustmentRepository stockAdjustmentRepository;

  StockAdjustmentBloc({required this.stockAdjustmentRepository}) : super(StockAdjustmentInitial()) {
    on<LoadStockAdjustments>((event, emit) async {
      emit(StockAdjustmentLoading());
      try {
        final adjustments = await stockAdjustmentRepository.getAllStockAdjustments();
        emit(StockAdjustmentLoaded(adjustments));
      } catch (e) {
        emit(StockAdjustmentError(e.toString()));
      }
    });

    on<LoadStockAdjustmentById>((event, emit) async {
      emit(StockAdjustmentLoading());
      try {
        final data = await stockAdjustmentRepository.getStockAdjustmentById(event.id);
        emit(StockAdjustmentLoadedSingle(data));
      } catch (e) {
        emit(StockAdjustmentError(e.toString()));
      }
    });

    on<CreateStockAdjustment>((event, emit) async {
      emit(StockAdjustmentLoading());
      try {
        await stockAdjustmentRepository.addStockAdjustment(event.data);
        emit(StockAdjustmentCreated());
      } catch (e) {
        emit(StockAdjustmentError(e.toString()));
      }
    });

    on<UpdateStockAdjustment>((event, emit) async {
      emit(StockAdjustmentLoading());
      try {
        await stockAdjustmentRepository.updateStockAdjustment(event.id, event.updatedData);
        emit(StockAdjustmentUpdated());
      } catch (e) {
        emit(StockAdjustmentError(e.toString()));
      }
    });

    on<DeleteStockAdjustment>((event, emit) async {
      emit(StockAdjustmentLoading());
      try {
        await stockAdjustmentRepository.deleteStockAdjustment(event.id);
        emit(StockAdjustmentDeleted());
      } catch (e) {
        emit(StockAdjustmentError(e.toString()));
      }
    });
  }
}
