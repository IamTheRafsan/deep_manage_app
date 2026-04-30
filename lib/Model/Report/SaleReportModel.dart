class SaleReportModel {
  final int totalSales;
  final double totalAmount;
  final double totalQuantity;
  final List<SaleReportItem> sales;

  SaleReportModel({
    required this.totalSales,
    required this.totalAmount,
    required this.totalQuantity,
    required this.sales,
  });

  factory SaleReportModel.fromJson(Map<String, dynamic> json) {
    return SaleReportModel(
      totalSales: json['totalSales'] ?? json['totalPurchases'] ?? 0,
      totalAmount: double.tryParse((json['totalAmount'] ?? json['totalRevenue'] ?? json['totalCost'] ?? 0).toString()) ?? 0.0,
      totalQuantity: double.tryParse((json['totalQuantity'] ?? 0).toString()) ?? 0.0,
      sales: (json['sales'] ?? json['sale'] ?? [])
          .map<SaleReportItem>((e) => SaleReportItem.fromJson(e))
          .toList(),
    );
  }
}

class SaleReportItem {
  final String reference;
  final String customerName;
  final String outletName;
  final double totalAmount;

  SaleReportItem({
    required this.reference,
    required this.customerName,
    required this.outletName,
    required this.totalAmount,
  });

  factory SaleReportItem.fromJson(Map<String, dynamic> json) {
    return SaleReportItem(
      reference: json['reference'] ?? '',
      customerName: json['customerName'] ?? json['supplierName'] ?? "Unknown",
      outletName: json['outletName'] ?? json['warehouseName'] ?? "Unknown",
      totalAmount: double.tryParse((json['totalAmount'] ?? json['totalRevenue'] ?? json['totalCost'] ?? json['totalPrice'] ?? 0).toString()) ?? 0.0,
    );
  }
}
