enum ProductStatus {
  AVAILABLE,
  OUT_OF_STOCK,
  LOW_STOCK;

  static ProductStatus fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'AVAILABLE':
        return ProductStatus.AVAILABLE;
      case 'OUT_OF_STOCK':
        return ProductStatus.OUT_OF_STOCK;
      case 'LOW_STOCK':
        return ProductStatus.LOW_STOCK;
      default:
        return ProductStatus.AVAILABLE;
    }
  }
}
