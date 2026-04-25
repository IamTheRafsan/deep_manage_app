import 'package:deep_manage_app/Model/Sale/SaleModel.dart';
import '../ApiService/SaleApi/SaleApi.dart';

class SaleRepository {
  final SaleApi saleApi;

  SaleRepository({required this.saleApi});

  // Create new sale
  Future<void> addSale(SaleModel sale) async {
    final data = sale.toApiJson();
    await saleApi.addSale(data);
  }

  // View all sales (only non-deleted)
  Future<List<SaleModel>> getSales() {
    return saleApi.getSales();
  }

  // View all sales including deleted (for admin)
  Future<List<SaleModel>> getAllSales() {
    return saleApi.getSales();
  }

  // View sale by id
  Future<SaleModel> getSaleById(String id) {
    return saleApi.getSaleById(id);
  }

  // Delete sale (soft delete handled by backend)
  Future<void> deleteSale(String id) async {
    await saleApi.deleteSale(id);
  }

  // Update sale
  Future<void> updateSale(String id, SaleModel sale) async {
    final data = sale.toApiJson();
    return saleApi.updateSale(id, data);
  }

  // Restore soft deleted sale
  Future<void> restoreSale(String id) async {
    final data = {
      "deleted": false,
      "deletedById": null,
      "deletedByName": null,
      "deletedDate": null,
      "deletedTime": null,
    };

    return saleApi.updateSale(id, data);
  }
}