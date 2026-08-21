import 'dart:convert';

class SaleModel {
  final String id;
  final String? customerId;
  final String? customerName;
  final String? soldById;
  final String? soldByName;
  final String outletId;
  final String? outletName;
  final String reference;
  final String? saleDate;
  final String? paymentTypeId;
  final String? paymentTypeName;
  final List<Map<String, dynamic>> saleItems;
  final String? paymentStatus;
  final double? paidAmount;
  final double? totalAmount;
  final double? totalDiscountPercent;
  final double? totalDiscountAmount;
  final String? couponId;
  final String? createdDate;
  final String? createdTime;
  final String? createdById;
  final String? updatedDate;
  final String? updatedTime;
  final String? updatedById;
  final bool deleted;
  final String? deletedById;
  final String? deletedDate;
  final String? deletedTime;

  SaleModel({
    required this.id,
    this.customerId,
    this.customerName,
    this.soldById,
    this.soldByName,
    required this.outletId,
    this.outletName,
    required this.reference,
    this.saleDate,
    this.paymentTypeId,
    this.paymentTypeName,
    required this.saleItems,
    this.paymentStatus,
    this.paidAmount,
    this.totalAmount,
    this.totalDiscountPercent,
    this.totalDiscountAmount,
    this.couponId,
    this.createdDate,
    this.createdTime,
    this.createdById,
    this.updatedDate,
    this.updatedTime,
    this.updatedById,
    this.deleted = false,
    this.deletedById,
    this.deletedDate,
    this.deletedTime,
  });

  factory SaleModel.fromJson(Map<String, dynamic> json) {

    List<Map<String, dynamic>> items = [];

    if (json['saleItem'] != null && json['saleItem'] is List) {
      items = (json['saleItem'] as List).map((item) {

        final product = item['product'] ?? {};

        return {
          'id': item['id']?.toString() ?? '',
          'saleItemId': item['id']?.toString() ?? '',

          'productId': product['id']?.toString() ?? '',

          'productName':
          product['name']?.toString() ?? 'Unknown Product',

          'productCode':
          product['code']?.toString() ?? '',

          'quantity':
          double.tryParse(
            (item['quantity'] ?? 0).toString(),
          ) ??
              0.0,

          'salePrice':
          double.tryParse(
            (item['price'] ?? 0).toString(),
          ) ??
              0.0,

          'price':
          double.tryParse(
            (item['price'] ?? 0).toString(),
          ) ??
              0.0,
          'discountPercent': double.tryParse((item['discountPercent'] ?? 0).toString()) ?? 0.0,
          'discountAmount': double.tryParse((item['discountAmount'] ?? 0).toString()) ?? 0.0,
          'taxPercent': double.tryParse((item['taxPercent'] ?? 0).toString()) ?? 0.0,
          'taxAmount': double.tryParse((item['taxAmount'] ?? 0).toString()) ?? 0.0,

          'itemTotal':
          double.tryParse(
            (item['itemTotal'] ?? 0).toString(),
          ) ??
              0.0,
        };
      }).toList().cast<Map<String, dynamic>>();
    }

    // Customer parsing
    final customer = json['customer'];

    final String? customerId =
    customer != null ? customer['user_id']?.toString() : null;

    final String? customerName = customer != null
        ? "${customer['firstName'] ?? ''} ${customer['lastName'] ?? ''}".trim()
        : null;

    // Sold By parsing
    final soldBy = json['soldBy'];

    final String? soldById =
    soldBy != null ? soldBy['user_id']?.toString() : null;

    final String? soldByName = soldBy != null
        ? "${soldBy['firstName'] ?? ''} ${soldBy['lastName'] ?? ''}".trim()
        : null;

    // Outlet parsing
    final outlet = json['outlet'];

    final String outletId =
    outlet != null ? outlet['id']?.toString() ?? '' : '';

    final String? outletName =
    outlet != null ? outlet['name']?.toString() : null;

    // Payment Type parsing
    final paymentType = json['paymentType'];

    final String? paymentTypeId =
    paymentType != null ? paymentType['id']?.toString() : null;

    final String? paymentTypeName =
    paymentType != null ? paymentType['name']?.toString() : null;

    return SaleModel(
      id: json['id']?.toString() ?? '',
      customerId: customerId,
      customerName: customerName,
      soldById: soldById,
      soldByName: soldByName,
      outletId: outletId,
      outletName: outletName,
      reference: json['reference']?.toString() ?? '',
      saleDate: json['saleDate']?.toString(),
      paymentTypeId: paymentTypeId,
      paymentTypeName: paymentTypeName,
      saleItems: items,
      paymentStatus: json['paymentStatus']?.toString(),
      paidAmount: double.tryParse((json['paidAmount'] ?? 0).toString()) ?? 0.0,
      totalAmount:
      double.tryParse(
        (json['totalAmount'] ?? 0).toString(),
      ) ??
          0.0,
      totalDiscountPercent: double.tryParse((json['totalDiscountPercent'] ?? 0).toString()),
      totalDiscountAmount: double.tryParse((json['totalDiscountAmount'] ?? 0).toString()),

      createdDate: json['created_date']?.toString(),
      createdTime: json['created_time']?.toString(),
      createdById: json['created_by_id']?.toString(),
      updatedDate: json['updated_date']?.toString(),
      updatedTime: json['updated_time']?.toString(),
      updatedById: json['updated_by_id']?.toString(),
      deleted: json['deleted'] == true || json['deleted'] == 'true',
      deletedById: json['deletedById']?.toString(),
      deletedDate: json['deletedDate']?.toString(),
      deletedTime: json['deletedTime']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      if (customerId != null) 'customer': customerId,
      if (soldById != null) 'soldBy': soldById,
      'outlet': int.tryParse(outletId) ?? 0,
      'reference': reference,
      if (saleDate != null) 'saleDate': saleDate,
      if (paymentTypeId != null)
        'paymentType': int.tryParse(paymentTypeId!),

      'saleItem': saleItems,
      if (paymentStatus != null) 'paymentStatus': paymentStatus,
      'paidAmount': paidAmount,
      'totalAmount': totalAmount,
      'totalDiscountPercent': totalDiscountPercent,
      'totalDiscountAmount': totalDiscountAmount,

      if (createdDate != null) 'created_date': createdDate,
      if (createdTime != null) 'created_time': createdTime,
      if (createdById != null) 'created_by_id': createdById,
      if (updatedDate != null) 'updated_date': updatedDate,
      if (updatedTime != null) 'updated_time': updatedTime,
      if (updatedById != null) 'updated_by_id': updatedById,

      'deleted': deleted,

      if (deletedById != null) 'deletedById': deletedById,
      if (deletedDate != null) 'deletedDate': deletedDate,
      if (deletedTime != null) 'deletedTime': deletedTime,
    };
  }

  Map<String, dynamic> toApiJson() {
    return {
      if (customerId != null && customerId!.isNotEmpty) 'customer': customerId,
      if (soldById != null && soldById!.isNotEmpty) 'soldBy': soldById,
      'outlet': int.tryParse(outletId) ?? 0,
      'reference': reference,

      if (saleDate != null && saleDate!.isNotEmpty)
        'saleDate': saleDate,

      if (paymentTypeId != null)
        'paymentType': int.tryParse(paymentTypeId!),

      if (paymentStatus != null) 'paymentStatus': paymentStatus,
      'paidAmount': paidAmount ?? 0.0,

      if (totalDiscountPercent != null) 'totalDiscountPercent': totalDiscountPercent,
      if (totalDiscountAmount != null) 'totalDiscountAmount': totalDiscountAmount,
      if (couponId != null) 'couponId': int.tryParse(couponId!),

      'saleItem': saleItems.map((item) {
        return {
          'product': {
            'id': int.tryParse(
              item['productId'].toString(),
            ) ??
                0,
          },

          'price': item['salePrice'] ?? 0.0,

          'quantity': item['quantity'] ?? 0.0,
          'discountPercent': item['discountPercent'] ?? 0.0,
          'discountAmount': item['discountAmount'] ?? 0.0,
          'taxPercent': item['taxPercent'] ?? 0.0,
          'taxAmount': item['taxAmount'] ?? 0.0,
          'itemTotal': item['itemTotal'] ?? 0.0,
        };
      }).toList(),
    };
  }
}