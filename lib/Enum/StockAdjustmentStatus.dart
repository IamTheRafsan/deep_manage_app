enum StockAdjustmentStatus {
  INCREASE,
  DECREASE,
  CORRECTION;

  static StockAdjustmentStatus fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'INCREASE':
        return StockAdjustmentStatus.INCREASE;
      case 'DECREASE':
        return StockAdjustmentStatus.DECREASE;
      case 'CORRECTION':
        return StockAdjustmentStatus.CORRECTION;
      default:
        return StockAdjustmentStatus.INCREASE;
    }
  }
}
