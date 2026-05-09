import 'package:json_annotation/json_annotation.dart';

part 'StockReportModel.g.dart';

@JsonSerializable()
class StockReportModel {
  final int totalProducts;
  final double totalStockQuantity;
  final double totalStockValue;
  final List<StockProductModel> products;

  StockReportModel({
    required this.totalProducts,
    required this.totalStockQuantity,
    required this.totalStockValue,
    required this.products,
  });

  factory StockReportModel.fromJson(Map<String, dynamic> json) =>
      _$StockReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockReportModelToJson(this);
}

@JsonSerializable()
class StockProductModel {
  final int id;
  final String name;
  final String code;
  final StockBrandModel? brand;
  final StockCategoryModel? category;
  final String? description;
  final String status;
  final double price;
  final double stock;

  @JsonKey(name: 'created_date')
  final String? createdDate;

  @JsonKey(name: 'created_time')
  final String? createdTime;

  StockProductModel({
    required this.id,
    required this.name,
    required this.code,
    this.brand,
    this.category,
    this.description,
    required this.status,
    required this.price,
    required this.stock,
    this.createdDate,
    this.createdTime,
  });

  factory StockProductModel.fromJson(Map<String, dynamic> json) =>
      _$StockProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockProductModelToJson(this);
}

@JsonSerializable()
class StockBrandModel {
  final int id;
  final String name;
  final String code;

  StockBrandModel({
    required this.id,
    required this.name,
    required this.code,
  });

  factory StockBrandModel.fromJson(Map<String, dynamic> json) =>
      _$StockBrandModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockBrandModelToJson(this);
}

@JsonSerializable()
class StockCategoryModel {
  final int id;
  final String name;
  final String code;

  StockCategoryModel({
    required this.id,
    required this.name,
    required this.code,
  });

  factory StockCategoryModel.fromJson(Map<String, dynamic> json) =>
      _$StockCategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockCategoryModelToJson(this);
}