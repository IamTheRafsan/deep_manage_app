enum StockStatus {
  IN_STOCK,
  LOW_STOCK,
  OUT_OF_STOCK;

  static StockStatus fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'IN_STOCK':
        return StockStatus.IN_STOCK;
      case 'LOW_STOCK':
        return StockStatus.LOW_STOCK;
      case 'OUT_OF_STOCK':
        return StockStatus.OUT_OF_STOCK;
      default:
        return StockStatus.IN_STOCK;
    }
  }
}
