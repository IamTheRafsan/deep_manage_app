import 'package:json_annotation/json_annotation.dart';

import 'ProductStockModel.dart';

part 'StockReportModel.g.dart';

@JsonSerializable()
class StockReportModel {
  final List<ProductStockModel> content;
  final int totalElements;
  final int totalPages;
  final int number;
  final int size;
  final bool last;
  final bool first;
  final bool empty;

  StockReportModel({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
    required this.last,
    required this.first,
    required this.empty,
  });

  factory StockReportModel.fromJson(Map<String, dynamic> json) =>
      _$StockReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockReportModelToJson(this);

  List<ProductStockModel> get products => content;
}