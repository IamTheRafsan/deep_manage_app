// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'PurchaseReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PurchaseReportModel _$PurchaseReportModelFromJson(Map<String, dynamic> json) =>
    PurchaseReportModel(
      totalPurchases: (json['totalPurchases'] as num).toInt(),
      totalCost: (json['totalCost'] as num).toDouble(),
      totalQuantity: (json['totalQuantity'] as num).toDouble(),
      purchases: (json['purchases'] as List<dynamic>)
          .map(
            (e) => PurchaseReportPurchase.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    );

Map<String, dynamic> _$PurchaseReportModelToJson(
  PurchaseReportModel instance,
) => <String, dynamic>{
  'totalPurchases': instance.totalPurchases,
  'totalCost': instance.totalCost,
  'totalQuantity': instance.totalQuantity,
  'purchases': instance.purchases,
};

PurchaseReportPurchase _$PurchaseReportPurchaseFromJson(
  Map<String, dynamic> json,
) => PurchaseReportPurchase(
  id: (json['id'] as num).toInt(),
  reference: json['reference'] as String,
  purchaseDate: json['purchaseDate'] as String,
  supplierId: json['supplierId'] as String?,
  supplierName: json['supplierName'] as String?,
  purchasedById: json['purchasedById'] as String?,
  purchasedByName: json['purchasedByName'] as String?,
  warehouseId: (json['warehouseId'] as num?)?.toInt(),
  warehouseName: json['warehouseName'] as String?,
  paymentTypeId: (json['paymentTypeId'] as num?)?.toInt(),
  paymentTypeName: json['paymentTypeName'] as String?,
  totalQuantity: (json['totalQuantity'] as num).toDouble(),
  totalCost: (json['totalCost'] as num).toDouble(),
  items: (json['items'] as List<dynamic>)
      .map((e) => PurchaseReportItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$PurchaseReportPurchaseToJson(
  PurchaseReportPurchase instance,
) => <String, dynamic>{
  'id': instance.id,
  'reference': instance.reference,
  'purchaseDate': instance.purchaseDate,
  'supplierId': instance.supplierId,
  'supplierName': instance.supplierName,
  'purchasedById': instance.purchasedById,
  'purchasedByName': instance.purchasedByName,
  'warehouseId': instance.warehouseId,
  'warehouseName': instance.warehouseName,
  'paymentTypeId': instance.paymentTypeId,
  'paymentTypeName': instance.paymentTypeName,
  'totalQuantity': instance.totalQuantity,
  'totalCost': instance.totalCost,
  'items': instance.items,
};

PurchaseReportItem _$PurchaseReportItemFromJson(Map<String, dynamic> json) =>
    PurchaseReportItem(
      id: (json['id'] as num).toInt(),
      productId: (json['productId'] as num?)?.toInt(),
      productName: json['productName'] as String?,
      productCode: json['productCode'] as String?,
      brandName: json['brandName'] as String?,
      categoryName: json['categoryName'] as String?,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );

Map<String, dynamic> _$PurchaseReportItemToJson(PurchaseReportItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'productName': instance.productName,
      'productCode': instance.productCode,
      'brandName': instance.brandName,
      'categoryName': instance.categoryName,
      'price': instance.price,
      'quantity': instance.quantity,
      'total': instance.total,
    };
