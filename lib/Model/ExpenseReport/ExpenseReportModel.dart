import 'package:json_annotation/json_annotation.dart';

part 'ExpenseReportModel.g.dart';

@JsonSerializable()
class ExpenseReportModel {
  final int totalExpenses;
  final double totalAmount;
  final double averageExpense;
  final double highestExpense;
  final double lowestExpense;
  final double paidAmount;
  final double unpaidAmount;
  final double dueAmount;
  final List<ExpenseReportItem> expenses;

  ExpenseReportModel({
    required this.totalExpenses,
    required this.totalAmount,
    required this.averageExpense,
    required this.highestExpense,
    required this.lowestExpense,
    required this.paidAmount,
    required this.unpaidAmount,
    required this.dueAmount,
    required this.expenses,
  });

  factory ExpenseReportModel.fromJson(Map<String, dynamic> json) =>
      _$ExpenseReportModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseReportModelToJson(this);
}

@JsonSerializable()
class ExpenseReportItem {
  final int id;
  final String name;
  final double amount;
  final String description;
  final String status;

  @JsonKey(fromJson: _categoryNameFromJson)
  final String categoryName;

  @JsonKey(fromJson: _paymentTypeNameFromJson)
  final String paymentTypeName;

  @JsonKey(fromJson: _warehouseNameFromJson)
  final String warehouseName;

  @JsonKey(fromJson: _outletNameFromJson)
  final String outletName;

  @JsonKey(name: 'created_date')
  final String createdDate;

  ExpenseReportItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.description,
    required this.status,
    required this.categoryName,
    required this.paymentTypeName,
    required this.warehouseName,
    required this.outletName,
    required this.createdDate,
  });

  factory ExpenseReportItem.fromJson(Map<String, dynamic> json) =>
      _$ExpenseReportItemFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseReportItemToJson(this);

  static String _categoryNameFromJson(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['name']?.toString() ?? 'N/A';
    }
    return 'N/A';
  }

  static String _paymentTypeNameFromJson(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['name']?.toString() ?? 'N/A';
    }
    return 'N/A';
  }

  static String _warehouseNameFromJson(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['name']?.toString() ?? 'N/A';
    }
    return 'N/A';
  }

  static String _outletNameFromJson(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value['name']?.toString() ?? 'N/A';
    }
    return 'N/A';
  }
}
