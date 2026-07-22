import 'package:json_annotation/json_annotation.dart';

part 'StockLedgerModel.g.dart';

@JsonSerializable()
class StockLedgerModel {
  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'reference')
  final String? reference;

  @JsonKey(name: 'productId')
  final int? productId;

  @JsonKey(name: 'productName')
  final String? productName;

  @JsonKey(name: 'productCode')
  final String? productCode;

  @JsonKey(name: 'warehouseId')
  final int? warehouseId;

  @JsonKey(name: 'warehouseName')
  final String? warehouseName;

  @JsonKey(name: 'outletId')
  final int? outletId;

  @JsonKey(name: 'outletName')
  final String? outletName;

  @JsonKey(name: 'transactionType')
  final String? transactionType;

  @JsonKey(name: 'quantityIn')
  final double? quantityIn;

  @JsonKey(name: 'quantityOut')
  final double? quantityOut;

  @JsonKey(name: 'balanceAfter')
  final double? balanceAfter;

  @JsonKey(name: 'sourceReference')
  final String? sourceReference;

  @JsonKey(name: 'reason')
  final String? reason;

  @JsonKey(name: 'transactionDate')
  final String? transactionDate;

  @JsonKey(name: 'transactionTime')
  final String? transactionTime;

  StockLedgerModel({
    this.id,
    this.reference,
    this.productId,
    this.productName,
    this.productCode,
    this.warehouseId,
    this.warehouseName,
    this.outletId,
    this.outletName,
    this.transactionType,
    this.quantityIn,
    this.quantityOut,
    this.balanceAfter,
    this.sourceReference,
    this.reason,
    this.transactionDate,
    this.transactionTime,
  });

  factory StockLedgerModel.fromJson(Map<String, dynamic> json) =>
      _$StockLedgerModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockLedgerModelToJson(this);
}
