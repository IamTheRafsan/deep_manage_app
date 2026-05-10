// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SaleReturnModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleReturnModel _$SaleReturnModelFromJson(Map<String, dynamic> json) =>
    SaleReturnModel(
      id: (json['id'] as num).toInt(),
      reference: json['reference'] as String,
      saleId: (json['saleId'] as num).toInt(),
      saleReference: json['saleReference'] as String?,
      returnDate: json['returnDate'] as String?,
      reason: json['reason'] as String?,
      items: (json['items'] as List<dynamic>)
          .map((e) => SaleReturnItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalReturnAmount: (json['totalReturnAmount'] as num).toDouble(),
      totalReturnQuantity: (json['totalReturnQuantity'] as num).toDouble(),
    );

Map<String, dynamic> _$SaleReturnModelToJson(SaleReturnModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'saleId': instance.saleId,
      'saleReference': instance.saleReference,
      'returnDate': instance.returnDate,
      'reason': instance.reason,
      'items': instance.items,
      'totalReturnAmount': instance.totalReturnAmount,
      'totalReturnQuantity': instance.totalReturnQuantity,
    };

SaleReturnItemModel _$SaleReturnItemModelFromJson(Map<String, dynamic> json) =>
    SaleReturnItemModel(
      id: (json['id'] as num).toInt(),
      saleItemId: (json['saleItemId'] as num).toInt(),
      productId: (json['productId'] as num).toInt(),
      productName: json['productName'] as String?,
      productCode: json['productCode'] as String?,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );

Map<String, dynamic> _$SaleReturnItemModelToJson(
  SaleReturnItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'saleItemId': instance.saleItemId,
  'productId': instance.productId,
  'productName': instance.productName,
  'productCode': instance.productCode,
  'price': instance.price,
  'quantity': instance.quantity,
  'total': instance.total,
};
