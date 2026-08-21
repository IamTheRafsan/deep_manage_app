class WeightWastageItemModel {
  final String id;
  final String weightWastageId;
  final String? purchaseItemId;
  final String? productId;
  final double quantity;
  final String? reason;
  final String? productName;
  final String? productCode;
  final double? originalQuantity;

  WeightWastageItemModel({
    required this.id,
    required this.weightWastageId,
    this.purchaseItemId,
    this.productId,
    required this.quantity,
    this.reason,
    this.productName,
    this.productCode,
    this.originalQuantity,
  });

  factory WeightWastageItemModel.fromJson(Map<String, dynamic> json) {
    final purchaseItem = json['purchaseItem'];
    final String? purchaseItemId = purchaseItem != null ? purchaseItem['id']?.toString() : null;

    final productJson = json['product'] ?? (purchaseItem != null ? purchaseItem['product'] : null);
    final String? productId = productJson != null ? productJson['id']?.toString() : null;
    final String? productName = productJson != null ? productJson['name']?.toString() : null;
    final String? productCode = productJson != null ? productJson['code']?.toString() : null;

    double? originalQuantity;
    if (purchaseItem != null && purchaseItem['quantity'] != null) {
      originalQuantity = double.tryParse(purchaseItem['quantity'].toString());
    } else if (productJson != null && productJson['stock'] != null) {
      originalQuantity = double.tryParse(productJson['stock'].toString());
    }

    return WeightWastageItemModel(
      id: json['id']?.toString() ?? '',
      weightWastageId: json['weightWastage'] != null ? json['weightWastage']['id']?.toString() ?? '' : '',
      purchaseItemId: purchaseItemId,
      productId: productId,
      quantity: json['quantity'] != null ? double.tryParse(json['quantity'].toString()) ?? 0.0 : 0.0,
      reason: json['reason']?.toString(),
      productName: productName,
      productCode: productCode,
      originalQuantity: originalQuantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'weightWastageId': weightWastageId,
      if (purchaseItemId != null) 'purchaseItemId': purchaseItemId,
      if (productId != null) 'productId': productId,
      'quantity': quantity,
      if (reason != null) 'reason': reason,
      if (productName != null) 'productName': productName,
      if (productCode != null) 'productCode': productCode,
      if (originalQuantity != null) 'originalQuantity': originalQuantity,
    };
  }

  Map<String, dynamic> toApiJson() {
    final Map<String, dynamic> data = {
      'quantity': quantity,
      if (reason != null && reason!.isNotEmpty) 'reason': reason,
    };
    if (productId != null && productId!.isNotEmpty) {
      data['product'] = {'id': int.tryParse(productId!) ?? 0};
    } else if (purchaseItemId != null && purchaseItemId!.isNotEmpty) {
      data['purchaseItem'] = {'id': int.tryParse(purchaseItemId!) ?? 0};
    }
    return data;
  }
}