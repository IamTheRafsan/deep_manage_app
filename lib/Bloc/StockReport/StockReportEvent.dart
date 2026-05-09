abstract class StockReportEvent {}

class LoadAllProductsStockReport extends StockReportEvent {}

class LoadStockByBrand extends StockReportEvent {
  final int brandId;

  LoadStockByBrand({
    required this.brandId,
  });
}

class LoadStockByCategory extends StockReportEvent {
  final int categoryId;

  LoadStockByCategory({
    required this.categoryId,
  });
}

class LoadStockByStatus extends StockReportEvent {
  final String status;

  LoadStockByStatus({
    required this.status,
  });
}

class LoadStockByBrandAndCategory extends StockReportEvent {
  final int brandId;
  final int categoryId;

  LoadStockByBrandAndCategory({
    required this.brandId,
    required this.categoryId,
  });
}

class LoadLowStockReport extends StockReportEvent {
  final double threshold;

  LoadLowStockReport({
    this.threshold = 10,
  });
}

class LoadOutOfStockReport extends StockReportEvent {}