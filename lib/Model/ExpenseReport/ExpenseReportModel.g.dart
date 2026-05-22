// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ExpenseReportModel.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ExpenseReportModel _$ExpenseReportModelFromJson(Map<String, dynamic> json) =>
    ExpenseReportModel(
      totalExpenses: (json['totalExpenses'] as num).toInt(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      averageExpense: (json['averageExpense'] as num).toDouble(),
      highestExpense: (json['highestExpense'] as num).toDouble(),
      lowestExpense: (json['lowestExpense'] as num).toDouble(),
      paidAmount: (json['paidAmount'] as num).toDouble(),
      unpaidAmount: (json['unpaidAmount'] as num).toDouble(),
      dueAmount: (json['dueAmount'] as num).toDouble(),
      expenses: (json['expenses'] as List<dynamic>)
          .map((e) => ExpenseReportItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ExpenseReportModelToJson(ExpenseReportModel instance) =>
    <String, dynamic>{
      'totalExpenses': instance.totalExpenses,
      'totalAmount': instance.totalAmount,
      'averageExpense': instance.averageExpense,
      'highestExpense': instance.highestExpense,
      'lowestExpense': instance.lowestExpense,
      'paidAmount': instance.paidAmount,
      'unpaidAmount': instance.unpaidAmount,
      'dueAmount': instance.dueAmount,
      'expenses': instance.expenses,
    };

ExpenseReportItem _$ExpenseReportItemFromJson(Map<String, dynamic> json) =>
    ExpenseReportItem(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String,
      status: json['status'] as String,
      categoryName: ExpenseReportItem._categoryNameFromJson(
        json['categoryName'],
      ),
      paymentTypeName: ExpenseReportItem._paymentTypeNameFromJson(
        json['paymentTypeName'],
      ),
      warehouseName: ExpenseReportItem._warehouseNameFromJson(
        json['warehouseName'],
      ),
      outletName: ExpenseReportItem._outletNameFromJson(json['outletName']),
      createdDate: json['created_date'] as String,
    );

Map<String, dynamic> _$ExpenseReportItemToJson(ExpenseReportItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'amount': instance.amount,
      'description': instance.description,
      'status': instance.status,
      'categoryName': instance.categoryName,
      'paymentTypeName': instance.paymentTypeName,
      'warehouseName': instance.warehouseName,
      'outletName': instance.outletName,
      'created_date': instance.createdDate,
    };
