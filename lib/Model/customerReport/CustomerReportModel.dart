import 'package:json_annotation/json_annotation.dart';

part 'CustomerReportModel.g.dart';

@JsonSerializable()
class CustomerReportModel {
  final int saleId;
  final String reference;
  final String saleDate;
  final String customerId;
  final String customerName;
  final int outletId;
  final String outletName;
  final int paymentTypeId;
  final String paymentTypeName;
  final double totalAmount;

  CustomerReportModel({
    required this.saleId,
    required this.reference,
    required this.saleDate,
    required this.customerId,
    required this.customerName,
    required this.outletId,
    required this.outletName,
    required this.paymentTypeId,
    required this.paymentTypeName,
    required this.totalAmount,
  });

  factory CustomerReportModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerReportModelToJson(this);
}

@JsonSerializable()
class CustomerSummaryModel {
  final String customerId;
  final String customerName;
  final int totalSales;
  final double totalAmount;

  CustomerSummaryModel({
    required this.customerId,
    required this.customerName,
    required this.totalSales,
    required this.totalAmount,
  });

  factory CustomerSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerSummaryModelToJson(this);
}
