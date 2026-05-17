// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SupplierReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupplierReportSummaryModel _$SupplierReportSummaryModelFromJson(
  Map<String, dynamic> json,
) => SupplierReportSummaryModel(
  supplierId: json['supplierId'] as String?,
  supplierName: json['supplierName'] as String?,
  productId: (json['productId'] as num?)?.toInt(),
  productName: json['productName'] as String?,
  totalQuantity: (json['totalQuantity'] as num?)?.toDouble() ?? 0,
  totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$SupplierReportSummaryModelToJson(
  SupplierReportSummaryModel instance,
) => <String, dynamic>{
  'supplierId': instance.supplierId,
  'supplierName': instance.supplierName,
  'productId': instance.productId,
  'productName': instance.productName,
  'totalQuantity': instance.totalQuantity,
  'totalAmount': instance.totalAmount,
};

SupplierReportDetailsModel _$SupplierReportDetailsModelFromJson(
  Map<String, dynamic> json,
) => SupplierReportDetailsModel(
  purchaseId: (json['purchaseId'] as num?)?.toInt(),
  reference: json['reference'] as String?,
  purchaseDate: json['purchaseDate'] as String?,
  supplierId: json['supplierId'] as String?,
  supplierName: json['supplierName'] as String?,
  productId: (json['productId'] as num?)?.toInt(),
  productName: json['productName'] as String?,
  price: (json['price'] as num?)?.toDouble() ?? 0,
  quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
  subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$SupplierReportDetailsModelToJson(
  SupplierReportDetailsModel instance,
) => <String, dynamic>{
  'purchaseId': instance.purchaseId,
  'reference': instance.reference,
  'purchaseDate': instance.purchaseDate,
  'supplierId': instance.supplierId,
  'supplierName': instance.supplierName,
  'productId': instance.productId,
  'productName': instance.productName,
  'price': instance.price,
  'quantity': instance.quantity,
  'subTotal': instance.subTotal,
};
