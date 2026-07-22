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

  factory StockReportModel.fromJson(Map<String, dynamic> json) {
    final content = (json['content'] as List<dynamic>?)
            ?.map((e) => ProductStockModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    // Page metadata is nested under "page" when the backend uses
    // page-serialization-mode=via_dto, flat otherwise.
    final Map<String, dynamic> meta =
        (json['page'] as Map<String, dynamic>?) ?? json;

    final totalPages = (meta['totalPages'] as num?)?.toInt() ?? 0;
    final number = (meta['number'] as num?)?.toInt() ?? 0;

    return StockReportModel(
      content: content,
      totalElements: (meta['totalElements'] as num?)?.toInt() ?? 0,
      totalPages: totalPages,
      number: number,
      size: (meta['size'] as num?)?.toInt() ?? 0,
      last: json['last'] as bool? ?? (number >= totalPages - 1),
      first: json['first'] as bool? ?? (number == 0),
      empty: json['empty'] as bool? ?? content.isEmpty,
    );
  }

  Map<String, dynamic> toJson() => _$StockReportModelToJson(this);

  List<ProductStockModel> get products => content;
}
