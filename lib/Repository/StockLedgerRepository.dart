import 'package:dio/dio.dart';
import '../../ApiService/StockLedgerApi/StockLedgerApi.dart';
import '../../Model/StockLedger/StockLedgerModel.dart';

class StockLedgerRepository {
  final StockLedgerApi api;

  StockLedgerRepository(this.api);

  Future<Map<String, dynamic>> getLedger({
    int? productId,
    int? warehouseId,
    int? outletId,
    String? transactionType,
    String? fromDate,
    String? toDate,
    String? sourceReference,
    int page = 0,
    int size = 20,
  }) async {
    try {
      return await api.getLedger(
          productId, warehouseId, outletId, transactionType, fromDate, toDate, sourceReference, page, size);
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map) {
          throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to load stock ledger");
        } else {
          throw Exception(e.response?.data.toString());
        }
      } else {
        throw Exception(e.message ?? "Failed to load stock ledger");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<StockLedgerModel> getLedgerById(int id) async {
    try {
      return await api.getLedgerById(id);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to load stock ledger");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
