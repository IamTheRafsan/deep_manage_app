import 'package:dio/dio.dart';
import 'package:deep_manage_app/Model/Product/ProductModel.dart';
import 'package:deep_manage_app/Service/AppSetup.dart';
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

  /// Fetches outlet-specific stock for all products in one call.
  /// Returns a map of productId -> combinedStock (outlet + linked warehouse).
  /// Products not present in the map have 0 stock at the given outlet.
  Future<Map<String, double>> getPosStock(String outletId) async {
    try {
      final dio = AppSetup.createDio();
      final res = await dio.get('/product/pos-stock', queryParameters: {'outletId': outletId});
      final map = <String, double>{};
      if (res.data is Map) {
        (res.data as Map).forEach((key, value) {
          final stock = (value is num)
              ? value.toDouble()
              : (double.tryParse(value?.toString() ?? '0') ?? 0.0);
          if (stock > 0) {
            map[key.toString()] = stock;
          }
        });
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  Future<List<int>> downloadSampleTemplate({String format = 'xlsx'}) async {
    final dio = AppSetup.createDio();
    final res = await dio.get<List<int>>(
      '/product/sample-template',
      queryParameters: {'format': format},
      options: Options(responseType: ResponseType.bytes),
    );
    return res.data ?? [];
  }

  Future<Map<String, dynamic>> bulkUploadProducts({
    required List<int> fileBytes,
    required String fileName,
  }) async {
    final dio = AppSetup.createDio();
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(fileBytes, filename: fileName),
    });

    final res = await dio.post(
      '/product/bulk-upload',
      data: formData,
      options: Options(
        connectTimeout: const Duration(minutes: 2),
        receiveTimeout: const Duration(minutes: 2),
      ),
    );
    if (res.data is Map<String, dynamic>) {
      return res.data as Map<String, dynamic>;
    }
    return {'successCount': 0, 'totalRows': 0, 'errors': ['Unknown response format']};
  }
}
