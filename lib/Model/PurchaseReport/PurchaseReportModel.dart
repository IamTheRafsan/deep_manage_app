import 'package:json_annotation/json_annotation.dart';

part 'PurchaseReportModel.g.dart';

@JsonSerializable(explicitToJson: true)
class PurchaseReportModel {
  final int totalPurchases;
  final int totalReturns;
  final double grossCost;
  final double returnCost;
  final double netCost;
  final double purchasedQuantity;
  final double returnedQuantity;
  final double netQuantity;
  final List<PurchaseReportPurchase> purchases;

  PurchaseReportModel({
    required this.totalPurchases,
    required this.totalReturns,
    required this.grossCost,
    required this.returnCost,
    required this.netCost,
    required this.purchasedQuantity,
    required this.returnedQuantity,
    required this.netQuantity,
    required this.purchases,
  });

  factory PurchaseReportModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReportModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PurchaseReportPurchase {
  final int id;
  final String? reference;
  final String? purchaseDate;
  final String? supplierId;
  final String? supplierName;
  final String? purchasedById;
  final String? purchasedByName;
  final int? warehouseId;
  final String? warehouseName;
  final int? paymentTypeId;
  final String? paymentTypeName;
  final double grossQuantity;
  final double returnedQuantity;
  final double netQuantity;
  final double grossCost;
  final double returnCost;
  final double netCost;
  final List<PurchaseReportItem> items;

  PurchaseReportPurchase({
    required this.id,
    this.reference,
    this.purchaseDate,
    this.supplierId,
    this.supplierName,
    this.purchasedById,
    this.purchasedByName,
    this.warehouseId,
    this.warehouseName,
    this.paymentTypeId,
    this.paymentTypeName,
    required this.grossQuantity,
    required this.returnedQuantity,
    required this.netQuantity,
    required this.grossCost,
    required this.returnCost,
    required this.netCost,
    required this.items,
  });

  factory PurchaseReportPurchase.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReportPurchaseFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReportPurchaseToJson(this);
}

@JsonSerializable(explicitToJson: true)
class PurchaseReportItem {
  final int id;
  final int? productId;
  final String? productName;
  final String? productCode;
  final String? brandName;
  final String? categoryName;
  final double price;
  final double purchasedQuantity;
  final double returnedQuantity;
  final double netQuantity;
  final double grossTotal;
  final double returnTotal;
  final double netTotal;

  PurchaseReportItem({
    required this.id,
    this.productId,
    this.productName,
    this.productCode,
    this.brandName,
    this.categoryName,
    required this.price,
    required this.purchasedQuantity,
    required this.returnedQuantity,
    required this.netQuantity,
    required this.grossTotal,
    required this.returnTotal,
    required this.netTotal,
  });

  factory PurchaseReportItem.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReportItemFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReportItemToJson(this);
}
