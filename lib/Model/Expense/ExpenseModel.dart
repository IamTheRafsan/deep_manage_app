import '../User/UserModel.dart';

class ExpenseModel {
  final String id;
  final String name;
  final double amount;
  final String description;
  final String status;
  final String? categoryId;
  final String? categoryName;
  final String? paymentTypeId;
  final String? paymentTypeName;
  final String? warehouseId;
  final String? warehouseName;
  final String? outletId;
  final String? outletName;
  final UserModel? user;  // Keep this for the full user object
  final String? userId;   // Add this for the string ID if needed
  final bool deleted;
  final String? created_date;
  final String? created_time;
  final String? created_by_id;
  final String? updated_date;
  final String? updated_time;
  final String? updated_by_id;
  final String? deletedById;
  final String? deletedByName;
  final String? deletedDate;
  final String? deletedTime;

  ExpenseModel({
    required this.id,
    required this.name,
    required this.amount,
    required this.description,
    required this.status,
    this.categoryId,
    this.categoryName,
    this.paymentTypeId,
    this.paymentTypeName,
    this.warehouseId,
    this.warehouseName,
    this.outletId,
    this.outletName,
    this.user,
    this.userId,
    this.deleted = false,
    this.created_date,
    this.created_time,
    this.created_by_id,
    this.updated_date,
    this.updated_time,
    this.updated_by_id,
    this.deletedById,
    this.deletedByName,
    this.deletedDate,
    this.deletedTime,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
      description: json['description'] ?? '',
      status: json['status'] ?? 'PENDING',
      categoryId: json['category']?['id']?.toString(),
      categoryName: json['category']?['name'],
      paymentTypeId: json['paymentType']?.toString(),
      paymentTypeName: json['paymentTypeName'],
      warehouseId: json['warehouseId']?.toString(),
      warehouseName: json['warehouseName'],
      outletId: json['outletId']?.toString(),
      outletName: json['outletName'],
      user: json['userId'] != null && json['userId'] is Map
          ? UserModel.fromJson(json['userId'])
          : null,
      userId: json['userId'] is String ? json['userId'] : null,
      deleted: json['deleted'] ?? false,
      created_date: json['created_date'] ?? '',
      created_time: json['created_time'] ?? '',
      created_by_id: json['created_by_id'] ?? '',
      updated_date: json['updated_date'] ?? '',
      updated_time: json['updated_time'] ?? '',
      updated_by_id: json['updated_by_id'] ?? '',
      deletedById: json['deletedById'] ?? '',
      deletedByName: json['deletedByName'] ?? '',
      deletedDate: json['deletedDate'] ?? '',
      deletedTime: json['deletedTime'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'description': description,
      'status': status,
      'category_id': categoryId,
      'payment_type_id': paymentTypeId,
      'warehouse_id': warehouseId,
      'outlet_id': outletId,
      'user_id': user?.userId,
      'deleted': deleted,
      'created_date': created_date,
      'created_time': created_time,
      'created_by_id': created_by_id,
      'updated_date': updated_date,
      'updated_time': updated_time,
      'updated_by_id': updated_by_id,
      'deletedById': deletedById,
      'deletedByName': deletedByName,
      'deletedDate': deletedDate,
      'deletedTime': deletedTime,
    };
  }

  // Helper getter to get user name easily
  String get userName {
    if (user != null) {
      return '${user!.firstName} ${user!.lastName}'.trim();
    }
    return 'Unassigned';
  }
}