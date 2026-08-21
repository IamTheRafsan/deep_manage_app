import 'package:deep_manage_app/Model/StockAdjustment/StockAdjustmentModel.dart';
import 'package:deep_manage_app/Model/PaginatedResponse.dart';
import '../../ApiService/StockAdjustmentApi/StockAdjustmentApi.dart';

class StockAdjustmentRepository {
  final StockAdjustmentApi stockAdjustmentApi;

  StockAdjustmentRepository({required this.stockAdjustmentApi});

  Future<void> addStockAdjustment(StockAdjustmentModel stockAdjustment) async {
    final data = stockAdjustment.toApiJson();
    await stockAdjustmentApi.addStockAdjustment(data);
  }

  Future<List<StockAdjustmentModel>> getAllStockAdjustments() async {
    final response = await stockAdjustmentApi.getStockAdjustments();
    if (response is List) {
      return response.map((json) => StockAdjustmentModel.fromJson(json as Map<String, dynamic>)).toList();
    } else if (response is Map<String, dynamic> && response['content'] != null) {
      final paginated = PaginatedResponse.fromJson(response, (json) => StockAdjustmentModel.fromJson(json));
      return paginated.content;
    }
    return [];
  }

  Future<StockAdjustmentModel> getStockAdjustmentById(String id) {
    return stockAdjustmentApi.getStockAdjustmentById(id);
  }

  Future<void> deleteStockAdjustment(String id) {
    return stockAdjustmentApi.deleteStockAdjustment(id);
  }

  Future<void> updateStockAdjustment(String id, StockAdjustmentModel stockAdjustment) {
    final data = stockAdjustment.toApiJson();
    return stockAdjustmentApi.updateStockAdjustment(id, data);
  }
}
