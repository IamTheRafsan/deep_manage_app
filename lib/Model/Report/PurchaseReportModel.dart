class PurchaseReportModel {
  final int totalPurchases;
  final double totalCost;
  final double totalQuantity;
  final List<Purchase> purchases;

  PurchaseReportModel({
    required this.totalPurchases,
    required this.totalCost,
    required this.totalQuantity,
    required this.purchases,
  });

  factory PurchaseReportModel.fromJson(Map<String, dynamic> json) {
    return PurchaseReportModel(
      totalPurchases: json['totalPurchases'],
      totalCost: double.parse(json['totalCost'].toString()),
      totalQuantity: double.parse(json['totalQuantity'].toString()),
      purchases: (json['purchases'] as List)
          .map((e) => Purchase.fromJson(e))
          .toList(),
    );
  }
}

class Purchase {
  final String reference;
  final String supplierName;
  final String warehouseName;
  final double totalCost;

  Purchase({
    required this.reference,
    required this.supplierName,
    required this.warehouseName,
    required this.totalCost,
  });

  factory Purchase.fromJson(Map<String, dynamic> json) {
    return Purchase(
      reference: json['reference'],
      supplierName: json['supplierName'] ?? "Unknown",
      warehouseName: json['warehouseName'],
      totalCost: double.parse(json['totalCost'].toString()),
    );
  }
}