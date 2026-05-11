// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SaleReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleReportResponseModel _$SaleReportResponseModelFromJson(
  Map<String, dynamic> json,
) => SaleReportResponseModel(
  totalSales: (json['totalSales'] as num).toInt(),
  totalRevenue: (json['totalRevenue'] as num).toDouble(),
  totalQuantity: (json['totalQuantity'] as num).toDouble(),
  sales: (json['sales'] as List<dynamic>)
      .map((e) => SaleReportSaleModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SaleReportResponseModelToJson(
  SaleReportResponseModel instance,
) => <String, dynamic>{
  'totalSales': instance.totalSales,
  'totalRevenue': instance.totalRevenue,
  'totalQuantity': instance.totalQuantity,
  'sales': instance.sales.map((e) => e.toJson()).toList(),
};

SaleReportSaleModel _$SaleReportSaleModelFromJson(Map<String, dynamic> json) =>
    SaleReportSaleModel(
      id: (json['id'] as num).toInt(),
      reference: json['reference'] as String?,
      saleDate: json['saleDate'] as String?,
      customerId: json['customerId'] as String?,
      customerName: json['customerName'] as String?,
      soldById: json['soldById'] as String?,
      soldByName: json['soldByName'] as String?,
      outletId: (json['outletId'] as num?)?.toInt(),
      outletName: json['outletName'] as String?,
      paymentTypeId: (json['paymentTypeId'] as num?)?.toInt(),
      paymentTypeName: json['paymentTypeName'] as String?,
      totalQuantity: (json['totalQuantity'] as num).toDouble(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      items: (json['items'] as List<dynamic>)
          .map((e) => SaleReportItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SaleReportSaleModelToJson(
  SaleReportSaleModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'reference': instance.reference,
  'saleDate': instance.saleDate,
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'soldById': instance.soldById,
  'soldByName': instance.soldByName,
  'outletId': instance.outletId,
  'outletName': instance.outletName,
  'paymentTypeId': instance.paymentTypeId,
  'paymentTypeName': instance.paymentTypeName,
  'totalQuantity': instance.totalQuantity,
  'totalRevenue': instance.totalRevenue,
  'items': instance.items.map((e) => e.toJson()).toList(),
};

SaleReportItemModel _$SaleReportItemModelFromJson(Map<String, dynamic> json) =>
    SaleReportItemModel(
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

Map<String, dynamic> _$SaleReportItemModelToJson(
  SaleReportItemModel instance,
) => <String, dynamic>{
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
