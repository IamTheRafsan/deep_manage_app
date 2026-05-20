// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'CustomerReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerReportModel _$CustomerReportModelFromJson(Map<String, dynamic> json) =>
    CustomerReportModel(
      saleId: (json['saleId'] as num).toInt(),
      reference: json['reference'] as String,
      saleDate: json['saleDate'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
      outletId: (json['outletId'] as num?)?.toInt(),
      outletName: json['outletName'] as String,
      paymentTypeId: (json['paymentTypeId'] as num?)?.toInt(),
      paymentTypeName: json['paymentTypeName'] as String,
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );

Map<String, dynamic> _$CustomerReportModelToJson(
  CustomerReportModel instance,
) => <String, dynamic>{
  'saleId': instance.saleId,
  'reference': instance.reference,
  'saleDate': instance.saleDate,
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'outletId': instance.outletId,
  'outletName': instance.outletName,
  'paymentTypeId': instance.paymentTypeId,
  'paymentTypeName': instance.paymentTypeName,
  'totalAmount': instance.totalAmount,
};

CustomerSummaryModel _$CustomerSummaryModelFromJson(
  Map<String, dynamic> json,
) => CustomerSummaryModel(
  customerId: json['customerId'] as String,
  customerName: json['customerName'] as String,
  totalSales: (json['totalSales'] as num).toInt(),
  totalAmount: (json['totalAmount'] as num).toDouble(),
);

Map<String, dynamic> _$CustomerSummaryModelToJson(
  CustomerSummaryModel instance,
) => <String, dynamic>{
  'customerId': instance.customerId,
  'customerName': instance.customerName,
  'totalSales': instance.totalSales,
  'totalAmount': instance.totalAmount,
};
