import 'package:dio/dio.dart';
import '../../ApiService/StockTransferApi/StockTransferApi.dart';
import '../../Model/StockTransfer/StockTransferModel.dart';

class StockTransferRepository {
  final StockTransferApi api;

  StockTransferRepository(this.api);

  Future<List<StockTransferModel>> getStockTransfers() async {
    try {
      return await api.getStockTransfers();
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map) {
          throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to load stock transfers");
        } else {
          throw Exception(e.response?.data.toString());
        }
      } else {
        throw Exception(e.message ?? "Failed to load stock transfers");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<StockTransferModel> getStockTransferById(int id) async {
    try {
      return await api.getStockTransferById(id);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to load stock transfer");
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<StockTransferModel> createStockTransfer(StockTransferModel model) async {
    try {
      return await api.createStockTransfer(model.toApiJson());
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to create stock transfer");
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<StockTransferModel> updateStockTransfer(int id, StockTransferModel model) async {
    try {
      return await api.updateStockTransfer(id, model.toApiJson());
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to update stock transfer");
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> deleteStockTransfer(int id) async {
    try {
      await api.deleteStockTransfer(id);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to delete stock transfer");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
