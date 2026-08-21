import 'package:json_annotation/json_annotation.dart';

part 'StockTransferModel.g.dart';

@JsonSerializable()
class StockTransferModel {
  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'reference')
  final String? reference;

  @JsonKey(name: 'fromWarehouseId')
  final int? fromWarehouseId;

  @JsonKey(name: 'fromWarehouseName')
  final String? fromWarehouseName;

  @JsonKey(name: 'fromOutletId')
  final int? fromOutletId;

  @JsonKey(name: 'fromOutletName')
  final String? fromOutletName;

  @JsonKey(name: 'toWarehouseId')
  final int? toWarehouseId;

  @JsonKey(name: 'toWarehouseName')
  final String? toWarehouseName;

  @JsonKey(name: 'toOutletId')
  final int? toOutletId;

  @JsonKey(name: 'toOutletName')
  final String? toOutletName;

  @JsonKey(name: 'transferDate')
  final String? transferDate;

  @JsonKey(name: 'reason')
  final String? reason;

  @JsonKey(name: 'transferredBy')
  final String? transferredBy; // for requests

  @JsonKey(name: 'transferredById')
  final String? transferredById; // from response

  @JsonKey(name: 'transferredByName')
  final String? transferredByName;

  @JsonKey(name: 'items')
  final List<StockTransferItemModel> items;

  StockTransferModel({
    this.id,
    this.reference,
    this.fromWarehouseId,
    this.fromWarehouseName,
    this.fromOutletId,
    this.fromOutletName,
    this.toWarehouseId,
    this.toWarehouseName,
    this.toOutletId,
    this.toOutletName,
    this.transferDate,
    this.reason,
    this.transferredBy,
    this.transferredById,
    this.transferredByName,
    required this.items,
  });

  factory StockTransferModel.fromJson(Map<String, dynamic> json) =>
      _$StockTransferModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockTransferModelToJson(this);

  Map<String, dynamic> toApiJson() {
    return {
      if (id != null) 'id': id,
      if (reference != null) 'reference': reference,
      if (fromWarehouseId != null) 'fromWarehouseId': fromWarehouseId,
      if (fromOutletId != null) 'fromOutletId': fromOutletId,
      if (toWarehouseId != null) 'toWarehouseId': toWarehouseId,
      if (toOutletId != null) 'toOutletId': toOutletId,
      if (transferDate != null) 'transferDate': transferDate,
      if (reason != null) 'reason': reason,
      if (transferredById != null) 'transferredBy': transferredById,
      'items': items.map((e) => e.toApiJson()).toList(),
    };
  }
}

@JsonSerializable()
class StockTransferItemModel {
  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'productId')
  final int? productId;

  @JsonKey(name: 'productName')
  final String? productName;

  @JsonKey(name: 'productCode')
  final String? productCode;

  @JsonKey(name: 'quantity')
  final double quantity;

  StockTransferItemModel({
    this.id,
    this.productId,
    this.productName,
    this.productCode,
    required this.quantity,
  });

  factory StockTransferItemModel.fromJson(Map<String, dynamic> json) =>
      _$StockTransferItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockTransferItemModelToJson(this);

  Map<String, dynamic> toApiJson() {
    return {
      if (id != null) 'id': id,
      if (productId != null) 'productId': productId,
      'quantity': quantity,
    };
  }
}
