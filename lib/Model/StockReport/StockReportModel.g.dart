// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'StockReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockReportModel _$StockReportModelFromJson(Map<String, dynamic> json) =>
    StockReportModel(
      content: (json['content'] as List<dynamic>)
          .map((e) => ProductStockModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalElements: (json['totalElements'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      number: (json['number'] as num).toInt(),
      size: (json['size'] as num).toInt(),
      last: json['last'] as bool,
      first: json['first'] as bool,
      empty: json['empty'] as bool,
    );

Map<String, dynamic> _$StockReportModelToJson(StockReportModel instance) =>
    <String, dynamic>{
      'content': instance.content,
      'totalElements': instance.totalElements,
      'totalPages': instance.totalPages,
      'number': instance.number,
      'size': instance.size,
      'last': instance.last,
      'first': instance.first,
      'empty': instance.empty,
    };
