enum UnitOfMeasure {
  PIECE,
  KG,
  GRAM,
  LITER,
  ML,
  BOX,
  PACK,
  DOZEN,
  METER;

  static UnitOfMeasure fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'PIECE':
        return UnitOfMeasure.PIECE;
      case 'KG':
        return UnitOfMeasure.KG;
      case 'GRAM':
        return UnitOfMeasure.GRAM;
      case 'LITER':
        return UnitOfMeasure.LITER;
      case 'ML':
        return UnitOfMeasure.ML;
      case 'BOX':
        return UnitOfMeasure.BOX;
      case 'PACK':
        return UnitOfMeasure.PACK;
      case 'DOZEN':
        return UnitOfMeasure.DOZEN;
      case 'METER':
        return UnitOfMeasure.METER;
      default:
        return UnitOfMeasure.PIECE;
    }
  }
}
