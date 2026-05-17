class SaleItemModel {
  final String id;
  final String saleId;
  final String productId;
  final double quantity;
  final double price;
  final String? productName;
  final String? productCode;
  final double? itemTotal;

  SaleItemModel({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.quantity,
    required this.price,
    this.productName,
    this.productCode,
    this.itemTotal
  });

  factory SaleItemModel.fromJson(Map<String, dynamic> json) {
    return SaleItemModel(
      id: (json['id'] ?? json['saleItemId'] ?? json['sale_item_id'] ?? '').toString(),

      saleId: (json['saleId'] ?? json['sale_id'] ?? '').toString(),

      productId: (json['productId'] ?? json['product_id'] ?? '').toString(),

      quantity: double.tryParse(
        (json['quantity'] ?? 0).toString(),
      ) ??
          0.0,

      price: double.tryParse(
        (json['price'] ?? json['salePrice'] ?? json['sale_price'] ?? 0)
            .toString(),
      ) ??
          0.0,

      productName: json['productName'] ??
          json['product_name'] ??
          json['name'],

      productCode: json['productCode'] ??
          json['product_code'] ??
          json['code'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'saleId': saleId,
      'productId': productId,
      'quantity': quantity,
      'price': price,
      'productName': productName,
      'productCode': productCode,
      'itemTotal' : itemTotal
    };
  }
}