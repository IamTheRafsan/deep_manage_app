import 'package:deep_manage_app/Model/StockAdjustment/StockAdjustmentModel.dart';

abstract class StockAdjustmentState {}

class StockAdjustmentInitial extends StockAdjustmentState {}

class StockAdjustmentLoading extends StockAdjustmentState {}

class StockAdjustmentLoaded extends StockAdjustmentState {
  final List<StockAdjustmentModel> stockAdjustments;
  StockAdjustmentLoaded(this.stockAdjustments);
}

class StockAdjustmentLoadedSingle extends StockAdjustmentState {
  final StockAdjustmentModel stockAdjustment;
  StockAdjustmentLoadedSingle(this.stockAdjustment);
}

class StockAdjustmentCreated extends StockAdjustmentState {}

class StockAdjustmentUpdated extends StockAdjustmentState {}

class StockAdjustmentDeleted extends StockAdjustmentState {}

class StockAdjustmentError extends StockAdjustmentState {
  final String message;
  StockAdjustmentError(this.message);
}
