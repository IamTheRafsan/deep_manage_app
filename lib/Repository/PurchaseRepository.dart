import 'package:deep_manage_app/Model/Purchase/PurchaseModel.dart';
import '../ApiService/PurchaseApi/PurchaseApi.dart';
import 'package:deep_manage_app/Model/PaginatedResponse.dart';

class PurchaseRepository {
  final PurchaseApi purchaseApi;

  PurchaseRepository({required this.purchaseApi});

  // Create new purchase
  Future<void> addPurchase(PurchaseModel purchase) async {
    final data = purchase.toApiJson();
    await purchaseApi.addPurchase(data);
  }

  // View all purchases (only non-deleted)
  Future<PaginatedResponse<PurchaseModel>> getPurchases({int page = 0, int size = 10}) async {
    final response = await purchaseApi.getPurchases(page: page, size: size);
    return PaginatedResponse.fromJson(response, (json) => PurchaseModel.fromJson(json));
  }

  // Aggregates every page so the purchases list keeps showing all records
  // against the now-paginated backend endpoint.
  Future<List<PurchaseModel>> getAllPurchases() async {
    final List<PurchaseModel> all = [];
    int page = 0;
    const int size = 100;
    while (true) {
      final response = await getPurchases(page: page, size: size);
      all.addAll(response.content);
      if (response.last || response.content.isEmpty) {
        break;
      }
      page++;
    }
    return all;
  }

  // View purchase by id
  Future<PurchaseModel> getPurchaseById(String id) {
    return purchaseApi.getPurchaseById(id);
  }

  // Delete purchase (soft delete handled by backend)
  Future<void> deletePurchase(String id) async {
    await purchaseApi.deletePurchase(id);
  }

  // Update purchase
  Future<void> updatePurchase(String id, PurchaseModel purchase) async {
    final data = purchase.toApiJson();
    return purchaseApi.updatePurchase(id, data);
  }

  // Restore soft deleted purchase
  Future<void> restorePurchase(String id) async {
    final data = {
      "deleted": false,
      "deletedById": null,
      "deletedByName": null,
      "deletedDate": null,
      "deletedTime": null,
    };

    return purchaseApi.updatePurchase(id, data);
  }
}