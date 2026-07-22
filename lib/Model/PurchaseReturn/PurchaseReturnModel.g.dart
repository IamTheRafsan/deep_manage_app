// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'PurchaseReturnModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PurchaseReturnModel _$PurchaseReturnModelFromJson(Map<String, dynamic> json) =>
    PurchaseReturnModel(
      id: (json['id'] as num?)?.toInt(),
      reference: json['reference'] as String?,
      purchaseId: (json['purchaseId'] as num?)?.toInt(),
      purchaseReference: json['purchaseReference'] as String?,
      returnDate: json['returnDate'] as String?,
      reason: json['reason'] as String?,
      items: (json['items'] as List<dynamic>)
          .map(
            (e) => PurchaseReturnItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      totalReturnAmount: (json['totalReturnAmount'] as num?)?.toDouble(),
      totalReturnQuantity: (json['totalReturnQuantity'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$PurchaseReturnModelToJson(
  PurchaseReturnModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'reference': instance.reference,
  'purchaseId': instance.purchaseId,
  'purchaseReference': instance.purchaseReference,
  'returnDate': instance.returnDate,
  'reason': instance.reason,
  'items': instance.items,
  'totalReturnAmount': instance.totalReturnAmount,
  'totalReturnQuantity': instance.totalReturnQuantity,
};

PurchaseReturnItemModel _$PurchaseReturnItemModelFromJson(
  Map<String, dynamic> json,
) => PurchaseReturnItemModel(
  id: (json['id'] as num?)?.toInt(),
  purchaseItemId: (json['purchaseItemId'] as num?)?.toInt(),
  productId: (json['productId'] as num?)?.toInt(),
  productName: json['productName'] as String?,
  productCode: json['productCode'] as String?,
  price: (json['price'] as num?)?.toDouble(),
  quantity: (json['quantity'] as num).toDouble(),
  total: (json['total'] as num?)?.toDouble(),
);

Map<String, dynamic> _$PurchaseReturnItemModelToJson(
  PurchaseReturnItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'purchaseItemId': instance.purchaseItemId,
  'productId': instance.productId,
  'productName': instance.productName,
  'productCode': instance.productCode,
  'price': instance.price,
  'quantity': instance.quantity,
  'total': instance.total,
};
