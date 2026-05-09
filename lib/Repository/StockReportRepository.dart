import 'package:deep_manage_app/ApiService/StockReportApi/StockReportApi.dart';
import 'package:deep_manage_app/Model/StockReport/StockReportModel.dart';

class StockReportRepository {
  final StockReportApi stockReportApi;

  StockReportRepository({
    required this.stockReportApi,
  });

  Future<StockReportModel> getAllProductsStockReport() {
    return stockReportApi.getAllProductsStockReport();
  }

  Future<StockReportModel> getStockByBrand({
    required int brandId,
  }) {
    return stockReportApi.getStockByBrand(brandId);
  }

  Future<StockReportModel> getStockByCategory({
    required int categoryId,
  }) {
    return stockReportApi.getStockByCategory(categoryId);
  }

  Future<StockReportModel> getStockByStatus({
    required String status,
  }) {
    return stockReportApi.getStockByStatus(status);
  }

  Future<StockReportModel> getStockByBrandAndCategory({
    required int brandId,
    required int categoryId,
  }) {
    return stockReportApi.getStockByBrandAndCategory(
      brandId,
      categoryId,
    );
  }

  Future<StockReportModel> getLowStockReport({
    double threshold = 10,
  }) {
    return stockReportApi.getLowStockReport(threshold);
  }

  Future<StockReportModel> getOutOfStockReport() {
    return stockReportApi.getOutOfStockReport();
  }
}