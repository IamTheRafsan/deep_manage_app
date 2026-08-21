// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'StockTransferModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockTransferModel _$StockTransferModelFromJson(Map<String, dynamic> json) =>
    StockTransferModel(
      id: (json['id'] as num?)?.toInt(),
      reference: json['reference'] as String?,
      fromWarehouseId: (json['fromWarehouseId'] as num?)?.toInt(),
      fromWarehouseName: json['fromWarehouseName'] as String?,
      fromOutletId: (json['fromOutletId'] as num?)?.toInt(),
      fromOutletName: json['fromOutletName'] as String?,
      toWarehouseId: (json['toWarehouseId'] as num?)?.toInt(),
      toWarehouseName: json['toWarehouseName'] as String?,
      toOutletId: (json['toOutletId'] as num?)?.toInt(),
      toOutletName: json['toOutletName'] as String?,
      transferDate: json['transferDate'] as String?,
      reason: json['reason'] as String?,
      transferredBy: json['transferredBy'] as String?,
      transferredById: json['transferredById'] as String?,
      transferredByName: json['transferredByName'] as String?,
      items: (json['items'] as List<dynamic>)
          .map(
            (e) => StockTransferItemModel.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$StockTransferModelToJson(StockTransferModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'reference': instance.reference,
      'fromWarehouseId': instance.fromWarehouseId,
      'fromWarehouseName': instance.fromWarehouseName,
      'fromOutletId': instance.fromOutletId,
      'fromOutletName': instance.fromOutletName,
      'toWarehouseId': instance.toWarehouseId,
      'toWarehouseName': instance.toWarehouseName,
      'toOutletId': instance.toOutletId,
      'toOutletName': instance.toOutletName,
      'transferDate': instance.transferDate,
      'reason': instance.reason,
      'transferredBy': instance.transferredBy,
      'transferredById': instance.transferredById,
      'transferredByName': instance.transferredByName,
      'items': instance.items,
    };

StockTransferItemModel _$StockTransferItemModelFromJson(
  Map<String, dynamic> json,
) => StockTransferItemModel(
  id: (json['id'] as num?)?.toInt(),
  productId: (json['productId'] as num?)?.toInt(),
  productName: json['productName'] as String?,
  productCode: json['productCode'] as String?,
  quantity: (json['quantity'] as num).toDouble(),
);

Map<String, dynamic> _$StockTransferItemModelToJson(
  StockTransferItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'productId': instance.productId,
  'productName': instance.productName,
  'productCode': instance.productCode,
  'quantity': instance.quantity,
};
