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

  Future<PaginatedResponse<StockAdjustmentModel>> getStockAdjustments({int page = 0, int size = 10}) async {
    final response = await stockAdjustmentApi.getStockAdjustments(page: page, size: size);
    return PaginatedResponse.fromJson(response, (json) => StockAdjustmentModel.fromJson(json));
  }

  // Aggregates every page so the list keeps showing all records against the
  // now-paginated backend endpoint.
  Future<List<StockAdjustmentModel>> getAllStockAdjustments() async {
    final List<StockAdjustmentModel> all = [];
    int page = 0;
    const int size = 100;
    while (true) {
      final response = await getStockAdjustments(page: page, size: size);
      all.addAll(response.content);
      if (response.last || response.content.isEmpty) {
        break;
      }
      page++;
    }
    return all;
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
