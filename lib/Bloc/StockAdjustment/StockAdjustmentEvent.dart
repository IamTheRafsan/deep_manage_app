import 'package:deep_manage_app/Model/StockAdjustment/StockAdjustmentModel.dart';

abstract class StockAdjustmentEvent {}

class LoadStockAdjustments extends StockAdjustmentEvent {}

class LoadStockAdjustmentById extends StockAdjustmentEvent {
  final String id;
  LoadStockAdjustmentById(this.id);
}

class CreateStockAdjustment extends StockAdjustmentEvent {
  final StockAdjustmentModel data;
  CreateStockAdjustment(this.data);
}

class UpdateStockAdjustment extends StockAdjustmentEvent {
  final String id;
  final StockAdjustmentModel updatedData;
  UpdateStockAdjustment(this.id, this.updatedData);
}

class DeleteStockAdjustment extends StockAdjustmentEvent {
  final String id;
  DeleteStockAdjustment(this.id);
}
