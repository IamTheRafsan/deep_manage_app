import 'package:json_annotation/json_annotation.dart';

part "SaleReturnModel.g.dart";

@JsonSerializable()
class SaleReturnModel {
  final int id;
  final String reference;
  final int saleId;
  final String? saleReference;
  final String? returnDate;
  final String? reason;
  final List<SaleReturnItemModel> items;
  final double totalReturnAmount;
  final double totalReturnQuantity;

  SaleReturnModel({
    required this.id,
    required this.reference,
    required this.saleId,
    this.saleReference,
    this.returnDate,
    this.reason,
    required this.items,
    required this.totalReturnAmount,
    required this.totalReturnQuantity,
  });

  factory SaleReturnModel.fromJson(Map<String, dynamic> json) =>
      _$SaleReturnModelFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReturnModelToJson(this);
}

@JsonSerializable()
class SaleReturnItemModel {
  final int id;
  final int saleItemId;
  final int productId;
  final String? productName;
  final String? productCode;
  final double price;
  final double quantity;
  final double total;

  SaleReturnItemModel({
    required this.id,
    required this.saleItemId,
    required this.productId,
    this.productName,
    this.productCode,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory SaleReturnItemModel.fromJson(Map<String, dynamic> json) =>
      _$SaleReturnItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReturnItemModelToJson(this);
}