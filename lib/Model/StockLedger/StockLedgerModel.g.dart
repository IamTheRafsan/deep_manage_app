// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'StockLedgerModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockLedgerModel _$StockLedgerModelFromJson(Map<String, dynamic> json) =>
    StockLedgerModel(
      id: (json['id'] as num?)?.toInt(),
      reference: json['reference'] as String?,
      productId: (json['productId'] as num?)?.toInt(),
      productName: json['productName'] as String?,
      productCode: json['productCode'] as String?,
      warehouseId: (json['warehouseId'] as num?)?.toInt(),
      warehouseName: json['warehouseName'] as String?,
      outletId: (json['outletId'] as num?)?.toInt(),
      outletName: json['outletName'] as String?,
      transactionType: json['transactionType'] as String?,
      quantityIn: (json['quantityIn'] as num?)?.toDouble(),
      quantityOut: (json['quantityOut'] as num?)?.toDouble(),
      balanceAfter: (json['balanceAfter'] as num?)?.toDouble(),
      sourceReference: json['sourceReference'] as String?,
      reason: json['reason'] as String?,
      transactionDate: json['transactionDate'] as String?,
      transactionTime: json['transactionTime'] as String?,
    );

Map<String, dynamic> _$StockLedgerModelToJson(StockLedgerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'productId': instance.productId,
      'productName': instance.productName,
      'productCode': instance.productCode,
      'warehouseId': instance.warehouseId,
      'warehouseName': instance.warehouseName,
      'outletId': instance.outletId,
      'outletName': instance.outletName,
      'transactionType': instance.transactionType,
      'quantityIn': instance.quantityIn,
      'quantityOut': instance.quantityOut,
      'balanceAfter': instance.balanceAfter,
      'sourceReference': instance.sourceReference,
      'reason': instance.reason,
      'transactionDate': instance.transactionDate,
      'transactionTime': instance.transactionTime,
    };
