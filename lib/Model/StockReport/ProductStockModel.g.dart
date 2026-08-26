// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ProductStockModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductStockModel _$ProductStockModelFromJson(Map<String, dynamic> json) =>
    ProductStockModel(
      productId: (json['productId'] as num).toInt(),
      productName: json['productName'] as String,
      productCode: json['productCode'] as String,
      brandName: json['brandName'] as String?,
      categoryName: json['categoryName'] as String?,
      price: (json['price'] as num).toDouble(),
      costPrice: (json['costPrice'] as num).toDouble(),
      minimumStockLevel: (json['minimumStockLevel'] as num).toDouble(),
      openingStock: (json['openingStock'] as num).toDouble(),
      currentStock: (json['currentStock'] as num).toDouble(),
      stockValue: (json['stockValue'] as num).toDouble(),
      stockCostValue: (json['stockCostValue'] as num).toDouble(),
      totalPurchased: (json['totalPurchased'] as num).toDouble(),
      totalSold: (json['totalSold'] as num).toDouble(),
      totalReturned: (json['totalReturned'] as num).toDouble(),
      stockTransferredIn: (json['stockTransferredIn'] as num).toDouble(),
      stockTransferredOut: (json['stockTransferredOut'] as num).toDouble(),
      positiveAdjustment: (json['positiveAdjustment'] as num).toDouble(),
      negativeAdjustment: (json['negativeAdjustment'] as num).toDouble(),
      totalWeightLess: (json['totalWeightLess'] as num).toDouble(),
      totalWeightWastage: (json['totalWeightWastage'] as num).toDouble(),
      stockStatusString: json['stockStatus'] as String,
    );

Map<String, dynamic> _$ProductStockModelToJson(ProductStockModel instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'productName': instance.productName,
      'productCode': instance.productCode,
      'brandName': instance.brandName,
      'categoryName': instance.categoryName,
      'price': instance.price,
      'costPrice': instance.costPrice,
      'minimumStockLevel': instance.minimumStockLevel,
      'openingStock': instance.openingStock,
      'currentStock': instance.currentStock,
      'stockValue': instance.stockValue,
      'stockCostValue': instance.stockCostValue,
      'totalPurchased': instance.totalPurchased,
      'totalSold': instance.totalSold,
      'totalReturned': instance.totalReturned,
      'stockTransferredIn': instance.stockTransferredIn,
      'stockTransferredOut': instance.stockTransferredOut,
      'positiveAdjustment': instance.positiveAdjustment,
      'negativeAdjustment': instance.negativeAdjustment,
      'totalWeightLess': instance.totalWeightLess,
      'totalWeightWastage': instance.totalWeightWastage,
      'stockStatus': instance.stockStatusString,
    };
