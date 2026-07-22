import 'package:json_annotation/json_annotation.dart';

part 'PurchaseReturnModel.g.dart';

@JsonSerializable()
class PurchaseReturnModel {
  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'reference')
  final String? reference;

  @JsonKey(name: 'purchaseId')
  final int? purchaseId;

  @JsonKey(name: 'purchaseReference')
  final String? purchaseReference;

  @JsonKey(name: 'returnDate')
  final String? returnDate;

  @JsonKey(name: 'reason')
  final String? reason;

  @JsonKey(name: 'items')
  final List<PurchaseReturnItemModel> items;

  @JsonKey(name: 'totalReturnAmount')
  final double? totalReturnAmount;

  @JsonKey(name: 'totalReturnQuantity')
  final double? totalReturnQuantity;

  PurchaseReturnModel({
    this.id,
    this.reference,
    this.purchaseId,
    this.purchaseReference,
    this.returnDate,
    this.reason,
    required this.items,
    this.totalReturnAmount,
    this.totalReturnQuantity,
  });

  factory PurchaseReturnModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReturnModelFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReturnModelToJson(this);

  Map<String, dynamic> toApiJson() {
    return {
      if (id != null) 'id': id,
      if (reference != null) 'reference': reference,
      if (purchaseId != null) 'purchaseId': purchaseId,
      if (returnDate != null) 'returnDate': returnDate,
      if (reason != null) 'reason': reason,
      'items': items.map((e) => e.toApiJson()).toList(),
    };
  }
}

@JsonSerializable()
class PurchaseReturnItemModel {
  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'purchaseItemId')
  final int? purchaseItemId;

  @JsonKey(name: 'productId')
  final int? productId;

  @JsonKey(name: 'productName')
  final String? productName;

  @JsonKey(name: 'productCode')
  final String? productCode;

  @JsonKey(name: 'price')
  final double? price;

  @JsonKey(name: 'quantity')
  final double quantity;

  @JsonKey(name: 'total')
  final double? total;

  PurchaseReturnItemModel({
    this.id,
    this.purchaseItemId,
    this.productId,
    this.productName,
    this.productCode,
    this.price,
    required this.quantity,
    this.total,
  });

  factory PurchaseReturnItemModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseReturnItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$PurchaseReturnItemModelToJson(this);

  Map<String, dynamic> toApiJson() {
    return {
      if (id != null) 'id': id,
      if (purchaseItemId != null) 'purchaseItemId': purchaseItemId,
      'quantity': quantity,
    };
  }
}
