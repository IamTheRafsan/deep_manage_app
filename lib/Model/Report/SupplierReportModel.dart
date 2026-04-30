class SupplierReportModel {
  final int purchaseId;
  final String reference;
  final String purchaseDate;
  final String supplierId;
  final String supplierName;
  final int productId;
  final String productName;
  final double price;
  final double quantity;
  final double subTotal;

  SupplierReportModel({
    required this.purchaseId,
    required this.reference,
    required this.purchaseDate,
    required this.supplierId,
    required this.supplierName,
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.subTotal,
  });

  factory SupplierReportModel.fromJson(Map<String, dynamic> json) {
    return SupplierReportModel(
      purchaseId: json['purchaseId'] ?? 0,
      reference: json['reference'] ?? '',
      purchaseDate: json['purchaseDate'] ?? '',
      supplierId: json['supplierId'] ?? '',
      supplierName: json['supplierName'] ?? 'Unknown',
      productId: json['productId'] ?? 0,
      productName: json['productName'] ?? 'Unknown',
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0.0,
      quantity: double.tryParse((json['quantity'] ?? 0).toString()) ?? 0.0,
      subTotal: double.tryParse((json['subTotal'] ?? 0).toString()) ?? 0.0,
    );
  }
}
