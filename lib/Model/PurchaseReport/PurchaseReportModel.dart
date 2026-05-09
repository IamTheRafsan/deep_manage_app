import 'package:json_annotation/json_annotation.dart';

part 'PurchaseReportModel.g.dart';

@JsonSerializable()
class PurchaseReportModel {
  final int totalPurchases;
  final double totalCost;
  final double totalQuantity;
  final List<PurchaseReportPurchase> purchases;

  PurchaseReportModel({
    required this.totalPurchases,
    required this.totalCost,
    required this.totalQuantity,
    required this.purchases,
  });

  factory PurchaseReportModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReportModelToJson(this);
}

@JsonSerializable()
class PurchaseReportPurchase {
  final int id;
  final String reference;
  final String purchaseDate;
  final String? supplierId;
  final String? supplierName;
  final String? purchasedById;
  final String? purchasedByName;
  final int? warehouseId;
  final String? warehouseName;
  final int? paymentTypeId;
  final String? paymentTypeName;
  final double totalQuantity;
  final double totalCost;
  final List<PurchaseReportItem> items;

  PurchaseReportPurchase({
    required this.id,
    required this.reference,
    required this.purchaseDate,
    this.supplierId,
    this.supplierName,
    this.purchasedById,
    this.purchasedByName,
    this.warehouseId,
    this.warehouseName,
    this.paymentTypeId,
    this.paymentTypeName,
    required this.totalQuantity,
    required this.totalCost,
    required this.items,
  });

  factory PurchaseReportPurchase.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReportPurchaseFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReportPurchaseToJson(this);
}

@JsonSerializable()
class PurchaseReportItem {
  final int id;
  final int? productId;
  final String? productName;
  final String? productCode;
  final String? brandName;
  final String? categoryName;
  final double price;
  final double quantity;
  final double total;

  PurchaseReportItem({
    required this.id,
    this.productId,
    this.productName,
    this.productCode,
    this.brandName,
    this.categoryName,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory PurchaseReportItem.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReportItemFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReportItemToJson(this);
}
