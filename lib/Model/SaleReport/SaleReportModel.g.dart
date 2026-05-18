// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'SaleReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SaleReportResponseDto _$SaleReportResponseDtoFromJson(
  Map<String, dynamic> json,
) => SaleReportResponseDto(
  totalSales: (json['totalSales'] as num).toInt(),
  totalReturns: (json['totalReturns'] as num).toInt(),
  grossRevenue: (json['grossRevenue'] as num).toDouble(),
  returnRevenue: (json['returnRevenue'] as num).toDouble(),
  netRevenue: (json['netRevenue'] as num).toDouble(),
  soldQuantity: (json['soldQuantity'] as num).toDouble(),
  returnedQuantity: (json['returnedQuantity'] as num).toDouble(),
  netQuantity: (json['netQuantity'] as num).toDouble(),
  sales: (json['sales'] as List<dynamic>)
      .map((e) => SaleReportSaleDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$SaleReportResponseDtoToJson(
  SaleReportResponseDto instance,
) => <String, dynamic>{
  'totalSales': instance.totalSales,
  'totalReturns': instance.totalReturns,
  'grossRevenue': instance.grossRevenue,
  'returnRevenue': instance.returnRevenue,
  'netRevenue': instance.netRevenue,
  'soldQuantity': instance.soldQuantity,
  'returnedQuantity': instance.returnedQuantity,
  'netQuantity': instance.netQuantity,
  'sales': instance.sales.map((e) => e.toJson()).toList(),
};

SaleReportSaleDto _$SaleReportSaleDtoFromJson(Map<String, dynamic> json) =>
    SaleReportSaleDto(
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
      grossQuantity: (json['grossQuantity'] as num).toDouble(),
      returnedQuantity: (json['returnedQuantity'] as num).toDouble(),
      netQuantity: (json['netQuantity'] as num).toDouble(),
      grossRevenue: (json['grossRevenue'] as num).toDouble(),
      returnRevenue: (json['returnRevenue'] as num).toDouble(),
      netRevenue: (json['netRevenue'] as num).toDouble(),
      items: (json['items'] as List<dynamic>)
          .map((e) => SaleReportItemDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$SaleReportSaleDtoToJson(SaleReportSaleDto instance) =>
    <String, dynamic>{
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
      'grossQuantity': instance.grossQuantity,
      'returnedQuantity': instance.returnedQuantity,
      'netQuantity': instance.netQuantity,
      'grossRevenue': instance.grossRevenue,
      'returnRevenue': instance.returnRevenue,
      'netRevenue': instance.netRevenue,
      'items': instance.items.map((e) => e.toJson()).toList(),
    };

SaleReportItemDto _$SaleReportItemDtoFromJson(Map<String, dynamic> json) =>
    SaleReportItemDto(
      id: (json['id'] as num).toInt(),
      productId: (json['productId'] as num?)?.toInt(),
      productName: json['productName'] as String?,
      productCode: json['productCode'] as String?,
      brandName: json['brandName'] as String?,
      categoryName: json['categoryName'] as String?,
      price: (json['price'] as num).toDouble(),
      soldQuantity: (json['soldQuantity'] as num).toDouble(),
      returnedQuantity: (json['returnedQuantity'] as num).toDouble(),
      netQuantity: (json['netQuantity'] as num).toDouble(),
      grossTotal: (json['grossTotal'] as num).toDouble(),
      returnTotal: (json['returnTotal'] as num).toDouble(),
      netTotal: (json['netTotal'] as num).toDouble(),
    );

Map<String, dynamic> _$SaleReportItemDtoToJson(SaleReportItemDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'productName': instance.productName,
      'productCode': instance.productCode,
      'brandName': instance.brandName,
      'categoryName': instance.categoryName,
      'price': instance.price,
      'soldQuantity': instance.soldQuantity,
      'returnedQuantity': instance.returnedQuantity,
      'netQuantity': instance.netQuantity,
      'grossTotal': instance.grossTotal,
      'returnTotal': instance.returnTotal,
      'netTotal': instance.netTotal,
    };
