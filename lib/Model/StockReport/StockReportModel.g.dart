// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'StockReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockReportModel _$StockReportModelFromJson(Map<String, dynamic> json) =>
    StockReportModel(
      totalProducts: (json['totalProducts'] as num).toInt(),
      totalStockQuantity: (json['totalStockQuantity'] as num).toDouble(),
      totalStockValue: (json['totalStockValue'] as num).toDouble(),
      products: (json['products'] as List<dynamic>)
          .map((e) => StockProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$StockReportModelToJson(StockReportModel instance) =>
    <String, dynamic>{
      'totalProducts': instance.totalProducts,
      'totalStockQuantity': instance.totalStockQuantity,
      'totalStockValue': instance.totalStockValue,
      'products': instance.products,
    };

StockProductModel _$StockProductModelFromJson(Map<String, dynamic> json) =>
    StockProductModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String,
      brand: json['brand'] == null
          ? null
          : StockBrandModel.fromJson(json['brand'] as Map<String, dynamic>),
      category: json['category'] == null
          ? null
          : StockCategoryModel.fromJson(
              json['category'] as Map<String, dynamic>,
            ),
      description: json['description'] as String?,
      status: json['status'] as String,
      price: (json['price'] as num).toDouble(),
      stock: (json['stock'] as num).toDouble(),
      createdDate: json['created_date'] as String?,
      createdTime: json['created_time'] as String?,
    );

Map<String, dynamic> _$StockProductModelToJson(StockProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'brand': instance.brand,
      'category': instance.category,
      'description': instance.description,
      'status': instance.status,
      'price': instance.price,
      'stock': instance.stock,
      'created_date': instance.createdDate,
      'created_time': instance.createdTime,
    };

StockBrandModel _$StockBrandModelFromJson(Map<String, dynamic> json) =>
    StockBrandModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String,
    );

Map<String, dynamic> _$StockBrandModelToJson(StockBrandModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
    };

StockCategoryModel _$StockCategoryModelFromJson(Map<String, dynamic> json) =>
    StockCategoryModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      code: json['code'] as String,
    );

Map<String, dynamic> _$StockCategoryModelToJson(StockCategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
    };
