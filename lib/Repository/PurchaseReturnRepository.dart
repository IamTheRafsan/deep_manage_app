import 'package:dio/dio.dart';
import '../../ApiService/PurchaseReturnApi/PurchaseReturnApi.dart';
import '../../Model/PurchaseReturn/PurchaseReturnModel.dart';

class PurchaseReturnRepository {
  final PurchaseReturnApi purchaseReturnApi;

  PurchaseReturnRepository({required this.purchaseReturnApi});

  Future<PurchaseReturnModel> addPurchaseReturn(Map<String, dynamic> data) async {
    try {
      return await purchaseReturnApi.addPurchaseReturn(data);
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map) {
          throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to add purchase return");
        } else {
          throw Exception(e.response?.data.toString());
        }
      } else {
        throw Exception(e.message ?? "Failed to add purchase return");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<List<PurchaseReturnModel>> getPurchaseReturns() async {
    try {
      return await purchaseReturnApi.getPurchaseReturns();
    } on DioException catch (e) {
      if (e.response != null && e.response?.data != null) {
        if (e.response?.data is Map) {
          throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to load purchase returns");
        } else {
          throw Exception(e.response?.data.toString());
        }
      } else {
        throw Exception(e.message ?? "Failed to load purchase returns");
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<PurchaseReturnModel> getPurchaseReturnById(int id) async {
    try {
      return await purchaseReturnApi.getPurchaseReturnById(id);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to load purchase return");
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<PurchaseReturnModel> updatePurchaseReturn(int id, Map<String, dynamic> data) async {
    try {
      return await purchaseReturnApi.updatePurchaseReturn(id, data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to update purchase return");
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> deletePurchaseReturn(int id) async {
    try {
      await purchaseReturnApi.deletePurchaseReturn(id);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? e.response?.data['error'] ?? "Failed to delete purchase return");
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
