import 'package:json_annotation/json_annotation.dart';

import 'StockStatus.dart';

part 'ProductStockModel.g.dart';

@JsonSerializable()
class ProductStockModel {
  final int productId;
  final String productName;
  final String productCode;
  final String? brandName;
  final String? categoryName;
  final double price;
  final double costPrice;
  final double minimumStockLevel;
  final double openingStock;
  final double currentStock;
  final double stockValue;
  final double stockCostValue;

  final double totalPurchased;
  final double totalSold;
  final double totalReturned;
  final double stockTransferredIn;
  final double stockTransferredOut;
  final double positiveAdjustment;
  final double negativeAdjustment;
  final double totalWeightLess;
  final double totalWeightWastage;

  @JsonKey(name: 'stockStatus')
  final String stockStatusString;

  ProductStockModel({
    required this.productId,
    required this.productName,
    required this.productCode,
    this.brandName,
    this.categoryName,
    required this.price,
    required this.costPrice,
    required this.minimumStockLevel,
    required this.openingStock,
    required this.currentStock,
    required this.stockValue,
    required this.stockCostValue,
    required this.totalPurchased,
    required this.totalSold,
    required this.totalReturned,
    required this.stockTransferredIn,
    required this.stockTransferredOut,
    required this.positiveAdjustment,
    required this.negativeAdjustment,
    required this.totalWeightLess,
    required this.totalWeightWastage,
    required this.stockStatusString,
  });

  factory ProductStockModel.fromJson(Map<String, dynamic> json) =>
      _$ProductStockModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductStockModelToJson(this);

  StockStatus get stockStatus => StockStatus.fromString(stockStatusString);

  String get formattedCurrentStock {
    if (currentStock == currentStock.toInt()) {
      return currentStock.toInt().toString();
    }
    return currentStock.toStringAsFixed(3);
  }

  String get formattedStockValue {
    return '৳ ${stockValue.toStringAsFixed(2)}';
  }

  String get formattedStockCostValue {
    return '৳ ${stockCostValue.toStringAsFixed(2)}';
  }

  String get formattedPrice {
    return '৳ ${price.toStringAsFixed(2)}';
  }

  String get formattedCostPrice {
    return '৳ ${costPrice.toStringAsFixed(2)}';
  }
}