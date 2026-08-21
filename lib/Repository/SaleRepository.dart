import 'package:deep_manage_app/Model/Sale/SaleModel.dart';
import '../ApiService/SaleApi/SaleApi.dart';
import 'package:deep_manage_app/Model/PaginatedResponse.dart';

class SaleRepository {
  final SaleApi saleApi;

  SaleRepository({required this.saleApi});

  // Create new sale
  Future<void> addSale(SaleModel sale) async {
    final data = sale.toApiJson();
    await saleApi.addSale(data);
  }

  // View all sales (only non-deleted)
  Future<PaginatedResponse<SaleModel>> getSales({int page = 0, int size = 10}) async {
    final response = await saleApi.getSales(page: page, size: size);
    return PaginatedResponse.fromJson(response, (json) => SaleModel.fromJson(json));
  }

  // Aggregates every page so the sales list keeps showing all records
  // against the now-paginated backend endpoint.
  Future<List<SaleModel>> getAllSales() async {
    final List<SaleModel> all = [];
    int page = 0;
    const int size = 100;
    while (true) {
      final response = await getSales(page: page, size: size);
      all.addAll(response.content);
      if (response.last || response.content.isEmpty) {
        break;
      }
      page++;
    }
    return all;
  }

  Future<List<SaleModel>> getDueSales() {
    return saleApi.getDueSales();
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

  Future<List<int>> getSalePdf(String id) {
    return saleApi.getSalePdf(id);
  }

  Future<List<int>> exportSalesCsv() {
    return saleApi.exportSalesCsv();
  }
}