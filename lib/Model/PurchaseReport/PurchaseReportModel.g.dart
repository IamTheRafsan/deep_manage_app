// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'PurchaseReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PurchaseReportModel _$PurchaseReportModelFromJson(Map<String, dynamic> json) =>
    PurchaseReportModel(
      totalPurchases: (json['totalPurchases'] as num).toInt(),
      totalReturns: (json['totalReturns'] as num).toInt(),
      grossCost: (json['grossCost'] as num).toDouble(),
      returnCost: (json['returnCost'] as num).toDouble(),
      netCost: (json['netCost'] as num).toDouble(),
      purchasedQuantity: (json['purchasedQuantity'] as num).toDouble(),
      returnedQuantity: (json['returnedQuantity'] as num).toDouble(),
      netQuantity: (json['netQuantity'] as num).toDouble(),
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
  'totalReturns': instance.totalReturns,
  'grossCost': instance.grossCost,
  'returnCost': instance.returnCost,
  'netCost': instance.netCost,
  'purchasedQuantity': instance.purchasedQuantity,
  'returnedQuantity': instance.returnedQuantity,
  'netQuantity': instance.netQuantity,
  'purchases': instance.purchases.map((e) => e.toJson()).toList(),
};

PurchaseReportPurchase _$PurchaseReportPurchaseFromJson(
  Map<String, dynamic> json,
) => PurchaseReportPurchase(
  id: (json['id'] as num).toInt(),
  reference: json['reference'] as String?,
  purchaseDate: json['purchaseDate'] as String?,
  supplierId: json['supplierId'] as String?,
  supplierName: json['supplierName'] as String?,
  purchasedById: json['purchasedById'] as String?,
  purchasedByName: json['purchasedByName'] as String?,
  warehouseId: (json['warehouseId'] as num?)?.toInt(),
  warehouseName: json['warehouseName'] as String?,
  paymentTypeId: (json['paymentTypeId'] as num?)?.toInt(),
  paymentTypeName: json['paymentTypeName'] as String?,
  grossQuantity: (json['grossQuantity'] as num).toDouble(),
  returnedQuantity: (json['returnedQuantity'] as num).toDouble(),
  netQuantity: (json['netQuantity'] as num).toDouble(),
  grossCost: (json['grossCost'] as num).toDouble(),
  returnCost: (json['returnCost'] as num).toDouble(),
  netCost: (json['netCost'] as num).toDouble(),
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
  'grossQuantity': instance.grossQuantity,
  'returnedQuantity': instance.returnedQuantity,
  'netQuantity': instance.netQuantity,
  'grossCost': instance.grossCost,
  'returnCost': instance.returnCost,
  'netCost': instance.netCost,
  'items': instance.items.map((e) => e.toJson()).toList(),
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
      purchasedQuantity: (json['purchasedQuantity'] as num).toDouble(),
      returnedQuantity: (json['returnedQuantity'] as num).toDouble(),
      netQuantity: (json['netQuantity'] as num).toDouble(),
      grossTotal: (json['grossTotal'] as num).toDouble(),
      returnTotal: (json['returnTotal'] as num).toDouble(),
      netTotal: (json['netTotal'] as num).toDouble(),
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
      'purchasedQuantity': instance.purchasedQuantity,
      'returnedQuantity': instance.returnedQuantity,
      'netQuantity': instance.netQuantity,
      'grossTotal': instance.grossTotal,
      'returnTotal': instance.returnTotal,
      'netTotal': instance.netTotal,
    };
