class WarehouseStockModel {
  final int productId;
  final String productName;
  final String productCode;
  final double stock;

  WarehouseStockModel({
    required this.productId,
    required this.productName,
    required this.productCode,
    required this.stock,
  });

  factory WarehouseStockModel.fromJson(Map<String, dynamic> json) {
    return WarehouseStockModel(
      productId: json['productId'] is int
          ? json['productId']
          : int.tryParse(json['productId'].toString()) ?? 0,
      productName: json['productName'] ?? '',
      productCode: json['productCode'] ?? '',
      stock: (json['stock'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
