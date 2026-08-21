class StockAdjustmentModel {
  final String id;
  final String reference;
  final String warehouseId;
  final String? warehouseName;
  final String outletId;
  final String? outletName;
  final List<Map<String, dynamic>> stockItems;
  final String? adjustedById;
  final String? adjustedByName;
  final String? reason;
  final String adjustmentType; // INCREASE, DECREASE, CORRECTION

  StockAdjustmentModel({
    required this.id,
    required this.reference,
    required this.warehouseId,
    this.warehouseName,
    required this.outletId,
    this.outletName,
    required this.stockItems,
    this.adjustedById,
    this.adjustedByName,
    this.reason,
    required this.adjustmentType,
  });

  factory StockAdjustmentModel.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> items = [];
    if (json['stockItems'] != null && json['stockItems'] is List) {
      items = (json['stockItems'] as List).map((item) {
        final product = item['product'] ?? {};
        final qty = item['adjustQuantity'] ?? item['quantity'] ?? 0;
        return {
          'id': item['id']?.toString() ?? '',
          'productId': product['id']?.toString() ?? '',
          'productName': product['name']?.toString() ?? 'Unknown Product',
          'quantity': (qty as num).toDouble(),
          'type': item['type']?.toString() ?? '',
        };
      }).toList().cast<Map<String, dynamic>>();
    }

    final warehouse = json['warehouse'];
    final outlet = json['outlet'];
    final adjustedBy = json['adjustedBy'];

    return StockAdjustmentModel(
      id: json['id']?.toString() ?? '',
      reference: json['reference']?.toString() ?? '',
      warehouseId: warehouse != null ? warehouse['id']?.toString() ?? '' : '',
      warehouseName: warehouse != null ? warehouse['name']?.toString() : null,
      outletId: outlet != null ? outlet['id']?.toString() ?? '' : '',
      outletName: outlet != null ? outlet['name']?.toString() : null,
      stockItems: items,
      adjustedById: adjustedBy != null ? adjustedBy['user_id']?.toString() : null,
      adjustedByName: adjustedBy != null
          ? "${adjustedBy['firstName'] ?? ''} ${adjustedBy['lastName'] ?? ''}".trim()
          : null,
      reason: json['reason']?.toString(),
      adjustmentType: json['adjustmentType']?.toString() ?? 'INCREASE',
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'reference': reference,
      'warehouse': (warehouseId.isNotEmpty && warehouseId != '0') ? int.tryParse(warehouseId) : null,
      'outlet': (outletId.isNotEmpty && outletId != '0') ? int.tryParse(outletId) : null,
      'reason': reason,
      'adjustmentType': adjustmentType,
      'adjustedBy': adjustedById != null ? int.tryParse(adjustedById!) : null,
      'stockItems': stockItems.map((item) {
        return {
          'product': {
            'id': int.tryParse(item['productId'].toString()) ?? 0,
          },
          'adjustQuantity': item['quantity'] ?? 0.0,
          'type': item['type'],
        };
      }).toList(),
    };
  }
}
