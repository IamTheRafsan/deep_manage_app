import 'package:deep_manage_app/Model/Product/ProductModel.dart';
import '../ApiService/ProductApi/ProductApi.dart';
import 'package:deep_manage_app/Model/PaginatedResponse.dart';
import 'dart:io';

class ProductRepository {
  final ProductApi productApi;

  ProductRepository({required this.productApi});

  Future<ProductModel> addProduct(Map<String, dynamic> data) async {
    return productApi.addProduct(data);
  }

  Future<PaginatedResponse<ProductModel>> getProduct({
    int page = 0,
    int size = 10,
    String? searchQuery,
    bool showDeleted = false,
  }) async {
    final response = await productApi.getProduct(
      page: page,
      size: size,
      searchQuery: searchQuery,
      showDeleted: showDeleted,
    );
    return PaginatedResponse.fromJson(
      response,
      (json) => ProductModel.fromJson(json),
    );
  }

  // Aggregates every page so list screens keep showing the full catalog
  // even though the backend endpoint is now paginated.
  Future<List<ProductModel>> getAllProducts({
    String? searchQuery,
    bool showDeleted = false,
  }) async {
    final List<ProductModel> all = [];
    int page = 0;
    const int size = 100;
    while (true) {
      final response = await getProduct(
        page: page,
        size: size,
        searchQuery: searchQuery,
        showDeleted: showDeleted,
      );
      all.addAll(response.content);
      if (response.last || response.content.isEmpty) {
        break;
      }
      page++;
    }
    return all;
  }

  Future<ProductModel> getProductById(String id) {
    return productApi.getProductById(id);
  }

  Future<List<dynamic>> getProductStockBreakdown(String id) async {
    try {
      final res = await productApi.getProductStockBreakdown(id);
      if (res is List) {
        return res;
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> deleteProduct(String id) {
    return productApi.deleteProduct(id);
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) {
    return productApi.updateProduct(id, data);
  }

  Future<ProductModel> getProductByBarcode(String barcode) {
    return productApi.getProductByBarcode(barcode);
  }

  Future<ProductModel> uploadImage(String id, File file) {
    return productApi.uploadImage(id, file);
  }
}
