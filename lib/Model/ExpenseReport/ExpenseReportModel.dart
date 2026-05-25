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

  @JsonKey(name: 'created_date')
  final String createdDate;

  @JsonKey(name: 'category')
  final Map<String, dynamic>? category;

  @JsonKey(name: 'paymentType')
  final Map<String, dynamic>? paymentType;

  @JsonKey(name: 'warehouse')
  final Map<String, dynamic>? warehouse;

  @JsonKey(name: 'outlet')
  final Map<String, dynamic>? outlet;

  @JsonKey(name: 'userId')
  final Map<String, dynamic>? userId;

  ExpenseReportItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.description,
    required this.status,
    required this.createdDate,
    this.category,
    this.paymentType,
    this.warehouse,
    this.outlet,
    this.userId,
  });

  String get categoryName => category?['name']?.toString() ?? 'N/A';
  String get paymentTypeName => paymentType?['name']?.toString() ?? 'N/A';
  String get warehouseName => warehouse?['name']?.toString() ?? 'N/A';
  String get outletName => outlet?['name']?.toString() ?? 'N/A';
  String get userName {
    if (userId == null) return 'Unassigned';
    final firstName = userId?['firstName']?.toString() ?? '';
    final lastName = userId?['lastName']?.toString() ?? '';
    if (firstName.isEmpty && lastName.isEmpty) return 'Unassigned';
    return '$firstName $lastName'.trim();
  }

  factory ExpenseReportItem.fromJson(Map<String, dynamic> json) =>
      _$ExpenseReportItemFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseReportItemToJson(this);
}