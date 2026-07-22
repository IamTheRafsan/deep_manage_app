

import '../ApiService/StockReportApi/StockReportApi.dart';
import '../Model/StockReport/StockReportModel.dart';

class StockReportRepository {
  final StockReportApi stockReportApi;

  StockReportRepository({required this.stockReportApi});

  Future<StockReportModel> getStockReport({
    int? warehouseId,
    int? outletId,
    int? categoryId,
    String? status,
    int? page,
    int? size,
    String? sort,
  }) {
    return stockReportApi.getStockReport(
      warehouseId: warehouseId,
      outletId: outletId,
      categoryId: categoryId,
      status: status,
      page: page,
      size: size,
      sort: sort,
    );
  }

  Future<StockReportModel> getDeadStockReport({
    int? warehouseId,
    int? outletId,
    int? categoryId,
    String? status,
    int? daysThreshold,
    int? page,
    int? size,
    String? sort,
  }) {
    return stockReportApi.getDeadStockReport(
      warehouseId: warehouseId,
      outletId: outletId,
      categoryId: categoryId,
      status: status,
      daysThreshold: daysThreshold,
      page: page,
      size: size,
      sort: sort,
    );
  }
}