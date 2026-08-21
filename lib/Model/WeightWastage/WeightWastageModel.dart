import 'dart:convert';

import 'WeightWastageItemModel.dart';

class WeightWastageModel {
  final String id;
  final String? warehouseId;
  final String? warehouseName;
  final String? outletId;
  final String? outletName;
  final String? purchaseId;
  final String? purchaseReference;
  final String userId;
  final String? userName;
  final String reason;
  final List<WeightWastageItemModel> weightWastageItems;
  final String? createdDate;
  final String? createdTime;
  final String? updatedDate;
  final String? updatedTime;
  final bool deleted;
  final String? deletedById;
  final String? deletedByName;
  final String? deletedDate;
  final String? deletedTime;

  WeightWastageModel({
    required this.id,
    this.warehouseId,
    this.warehouseName,
    this.outletId,
    this.outletName,
    this.purchaseId,
    this.purchaseReference,
    required this.userId,
    this.userName,
    required this.reason,
    required this.weightWastageItems,
    this.createdDate,
    this.createdTime,
    this.updatedDate,
    this.updatedTime,
    this.deleted = false,
    this.deletedById,
    this.deletedByName,
    this.deletedDate,
    this.deletedTime,
  });

  factory WeightWastageModel.fromJson(Map<String, dynamic> json) {
    // Warehouse info
    final warehouse = json['warehouse'];
    final String? warehouseId = warehouse != null ? warehouse['id']?.toString() : null;
    final String? warehouseName = warehouse != null ? warehouse['name']?.toString() : null;

    // Outlet info
    final outlet = json['outlet'];
    final String? outletId = outlet != null ? outlet['id']?.toString() : null;
    final String? outletName = outlet != null ? outlet['name']?.toString() : null;

    // Parse purchase info
    final purchase = json['purchase'];
    final String? purchaseId = purchase != null ? purchase['id']?.toString() : null;
    final String? purchaseReference = purchase != null ? purchase['reference']?.toString() : null;

    // Parse user info
    final user = json['user'];
    final String userId = user != null ? user['user_id']?.toString() ?? '' : '';
    final String? userName = user != null
        ? "${user['firstName'] ?? ''} ${user['lastName'] ?? ''}".trim()
        : null;

    // Parse weight wastage items
    List<WeightWastageItemModel> items = [];
    if (json['weightWastageItem'] != null && json['weightWastageItem'] is List) {
      items = (json['weightWastageItem'] as List).map((item) {
        return WeightWastageItemModel.fromJson(item);
      }).toList();
    }

    return WeightWastageModel(
      id: json['id']?.toString() ?? '',
      warehouseId: warehouseId,
      warehouseName: warehouseName,
      outletId: outletId,
      outletName: outletName,
      purchaseId: purchaseId,
      purchaseReference: purchaseReference,
      userId: userId,
      userName: userName,
      reason: json['reason']?.toString() ?? '',
      weightWastageItems: items,
      createdDate: json['created_date']?.toString(),
      createdTime: json['created_time']?.toString(),
      updatedDate: json['updated_date']?.toString(),
      updatedTime: json['updated_time']?.toString(),
      deleted: json['deleted'] == true || json['deleted'] == 'true',
      deletedById: json['deletedById']?.toString(),
      deletedByName: json['deletedByName']?.toString(),
      deletedDate: json['deletedDate']?.toString(),
      deletedTime: json['deletedTime']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      if (warehouseId != null) 'warehouseId': warehouseId,
      if (outletId != null) 'outletId': outletId,
      if (purchaseId != null) 'purchaseId': purchaseId,
      'userId': userId,
      'reason': reason,
      'weightWastageItem': weightWastageItems.map((item) => item.toJson()).toList(),
      if (createdDate != null) 'created_date': createdDate,
      if (createdTime != null) 'created_time': createdTime,
      if (updatedDate != null) 'updated_date': updatedDate,
      if (updatedTime != null) 'updated_time': updatedTime,
      'deleted': deleted,
      if (deletedById != null) 'deletedById': deletedById,
      if (deletedByName != null) 'deletedByName': deletedByName,
      if (deletedDate != null) 'deletedDate': deletedDate,
      if (deletedTime != null) 'deletedTime': deletedTime,
    };
  }

  // Method to create JSON for API requests
  Map<String, dynamic> toApiJson() {
    return {
      if (warehouseId != null && warehouseId!.isNotEmpty) 'warehouseId': int.tryParse(warehouseId!),
      if (outletId != null && outletId!.isNotEmpty) 'outletId': int.tryParse(outletId!),
      if (purchaseId != null && purchaseId!.isNotEmpty) 'purchaseId': int.tryParse(purchaseId!),
      'userId': userId,
      'reason': reason,
      'weightWastageItem': weightWastageItems.map((item) => item.toApiJson()).toList(),
    };
  }
}