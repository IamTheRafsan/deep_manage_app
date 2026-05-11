import 'package:json_annotation/json_annotation.dart';

part 'SupplierReportModel.g.dart';

@JsonSerializable()
class SupplierReportDetailsModel {
  final int purchaseId;
  final String? reference;
  final String? purchaseDate;

  final String? supplierId;
  final String? supplierName;

  final int? productId;
  final String? productName;

  final double price;
  final double quantity;
  final double subTotal;

  SupplierReportDetailsModel({
    required this.purchaseId,
    this.reference,
    this.purchaseDate,
    this.supplierId,
    this.supplierName,
    this.productId,
    this.productName,
    required this.price,
    required this.quantity,
    required this.subTotal,
  });

  factory SupplierReportDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$SupplierReportDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$SupplierReportDetailsModelToJson(this);
}

@JsonSerializable()
class SupplierReportSummaryModel {
  final String? supplierId;
  final String? supplierName;

  final int? productId;
  final String? productName;

  final double totalQuantity;
  final double totalAmount;

  SupplierReportSummaryModel({
    this.supplierId,
    this.supplierName,
    this.productId,
    this.productName,
    required this.totalQuantity,
    required this.totalAmount,
  });

  factory SupplierReportSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$SupplierReportSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$SupplierReportSummaryModelToJson(this);
}