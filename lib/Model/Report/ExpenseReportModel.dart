class ExpenseReportModel {
  final int totalExpenses;
  final double totalAmount;
  final List<ExpenseReportItem> expenses;

  ExpenseReportModel({
    required this.totalExpenses,
    required this.totalAmount,
    required this.expenses,
  });

  factory ExpenseReportModel.fromJson(Map<String, dynamic> json) {
    return ExpenseReportModel(
      totalExpenses: json['totalExpenses'] ?? 0,
      totalAmount: double.tryParse((json['totalAmount'] ?? 0).toString()) ?? 0.0,
      expenses: (json['expenses'] as List?)
              ?.map((e) => ExpenseReportItem.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ExpenseReportItem {
  final int id;
  final String name;
  final double amount;
  final String description;
  final String status;
  final String categoryName;
  final String paymentTypeName;
  final String warehouseName;
  final String outletName;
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

  factory ExpenseReportItem.fromJson(Map<String, dynamic> json) {
    return ExpenseReportItem(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      amount: double.tryParse((json['amount'] ?? 0).toString()) ?? 0.0,
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      categoryName: json['category']?['name'] ?? 'N/A',
      paymentTypeName: json['paymentType']?['name'] ?? 'N/A',
      warehouseName: json['warehouse']?['name'] ?? 'N/A',
      outletName: json['outlet']?['name'] ?? 'N/A',
      createdDate: json['created_date'] ?? '',
    );
  }
}
