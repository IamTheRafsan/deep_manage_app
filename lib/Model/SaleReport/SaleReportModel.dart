import 'package:json_annotation/json_annotation.dart';

part 'SaleReportModel.g.dart';


@JsonSerializable(explicitToJson: true)
class SaleReportResponseDto {
  final int totalSales;
  final int totalReturns;
  final double grossRevenue;
  final double returnRevenue;
  final double netRevenue;
  final double soldQuantity;
  final double returnedQuantity;
  final double netQuantity;
  final List<SaleReportSaleDto> sales;

  SaleReportResponseDto({
    required this.totalSales,
    required this.totalReturns,
    required this.grossRevenue,
    required this.returnRevenue,
    required this.netRevenue,
    required this.soldQuantity,
    required this.returnedQuantity,
    required this.netQuantity,
    required this.sales,
  });

  factory SaleReportResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SaleReportResponseDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReportResponseDtoToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SaleReportSaleDto {
  final int id;
  final String? reference;
  @JsonKey(name: 'saleDate')
  final String? saleDate;
  final String? customerId;
  final String? customerName;
  final String? soldById;
  final String? soldByName;
  final int? outletId;
  final String? outletName;
  final int? paymentTypeId;
  final String? paymentTypeName;
  final double grossQuantity;
  final double returnedQuantity;
  final double netQuantity;
  final double grossRevenue;
  final double returnRevenue;
  final double netRevenue;
  final List<SaleReportItemDto> items;

  SaleReportSaleDto({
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
    required this.grossQuantity,
    required this.returnedQuantity,
    required this.netQuantity,
    required this.grossRevenue,
    required this.returnRevenue,
    required this.netRevenue,
    required this.items,
  });

  factory SaleReportSaleDto.fromJson(Map<String, dynamic> json) =>
      _$SaleReportSaleDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReportSaleDtoToJson(this);
}

@JsonSerializable(explicitToJson: true)
class SaleReportItemDto {
  final int id;
  final int? productId;
  final String? productName;
  final String? productCode;
  final String? brandName;
  final String? categoryName;
  final double price;
  final double soldQuantity;
  final double returnedQuantity;
  final double netQuantity;
  final double grossTotal;
  final double returnTotal;
  final double netTotal;

  SaleReportItemDto({
    required this.id,
    this.productId,
    this.productName,
    this.productCode,
    this.brandName,
    this.categoryName,
    required this.price,
    required this.soldQuantity,
    required this.returnedQuantity,
    required this.netQuantity,
    required this.grossTotal,
    required this.returnTotal,
    required this.netTotal,
  });

  factory SaleReportItemDto.fromJson(Map<String, dynamic> json) =>
      _$SaleReportItemDtoFromJson(json);

  Map<String, dynamic> toJson() => _$SaleReportItemDtoToJson(this);
}
