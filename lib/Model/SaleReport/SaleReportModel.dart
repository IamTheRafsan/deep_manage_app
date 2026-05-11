import 'package:json_annotation/json_annotation.dart';

part 'SaleReportModel.g.dart';

@JsonSerializable(explicitToJson: true)
class SaleReportResponseModel {
  final int totalSales;
  final double totalRevenue;
  final double totalQuantity;
  final List<SaleReportSaleModel> sales;

  SaleReportResponseModel({
    required this.totalSales,
    required this.totalRevenue,
    required this.totalQuantity,
    required this.sales,
  });

  factory SaleReportResponseModel.fromJson(Map<String, dynamic> json) =>
      _$SaleReportResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReportResponseModelToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SaleReportSaleModel {
  final int id;
  final String? reference;
  final String? saleDate;

  final String? customerId;
  final String? customerName;

  final String? soldById;
  final String? soldByName;

  final int? outletId;
  final String? outletName;

  final int? paymentTypeId;
  final String? paymentTypeName;

  final double totalQuantity;
  final double totalRevenue;

  final List<SaleReportItemModel> items;

  SaleReportSaleModel({
    required this.id,
    this.reference,
    this.saleDate,
    this.customerId,
    this.customerName,
    this.soldById,
    this.soldByName,
    this.outletId,
    this.outletName,
    this.paymentTypeId,
    this.paymentTypeName,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.items,
  });

  factory SaleReportSaleModel.fromJson(Map<String, dynamic> json) =>
      _$SaleReportSaleModelFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReportSaleModelToJson(this);
}

@JsonSerializable()
class SaleReportItemModel {
  final int id;
  final int? productId;
  final String? productName;
  final String? productCode;

  final String? brandName;
  final String? categoryName;

  final double price;
  final double quantity;
  final double total;

  SaleReportItemModel({
    required this.id,
    this.productId,
    this.productName,
    this.productCode,
    this.brandName,
    this.categoryName,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory SaleReportItemModel.fromJson(Map<String, dynamic> json) =>
      _$SaleReportItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReportItemModelToJson(this);
}