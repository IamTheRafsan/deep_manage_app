class PaymentCollectionModel {
  final String id;
  final String reference;
  final String? collectionDate;
  final double amount;
  final String? paymentTypeId;
  final String? paymentTypeName;
  final String? userId;
  final String? userName;
  final String? saleId;
  final String? saleReference;
  final double? saleTotalAmount;
  final double? salePaidAmount;
  final double? saleDueAmount;
  final bool deleted;
  final String? created_date;
  final String? created_time;

  PaymentCollectionModel({
    required this.id,
    required this.reference,
    this.collectionDate,
    required this.amount,
    this.paymentTypeId,
    this.paymentTypeName,
    this.userId,
    this.userName,
    this.saleId,
    this.saleReference,
    this.saleTotalAmount,
    this.salePaidAmount,
    this.saleDueAmount,
    this.deleted = false,
    this.created_date,
    this.created_time,
  });

  factory PaymentCollectionModel.fromJson(Map<String, dynamic> json) {
    return PaymentCollectionModel(
      id: json['id'].toString(),
      reference: json['reference'] ?? '',
      collectionDate: json['collectionDate']?.toString(),
      amount: double.tryParse((json['amount'] ?? 0).toString()) ?? 0.0,
      paymentTypeId: (json['paymentTypeId'] ?? json['paymentType']?['id'])?.toString(),
      paymentTypeName: json['paymentTypeName'] ?? json['paymentType']?['name']?.toString(),
      userId: (json['userId'] ?? json['user']?['user_id'])?.toString(),
      userName: json['userName'] ?? (json['user']?['firstName'] != null ? "${json['user']['firstName']} ${json['user']['lastName'] ?? ''}".trim() : null),
      saleId: (json['saleId'] ?? json['sale']?['id'])?.toString(),
      saleReference: json['saleReference'] ?? json['sale']?['reference']?.toString(),
      saleTotalAmount: double.tryParse((json['saleTotalAmount'] ?? 0).toString()),
      salePaidAmount: double.tryParse((json['salePaidAmount'] ?? 0).toString()),
      saleDueAmount: double.tryParse((json['saleDueAmount'] ?? 0).toString()),
      deleted: json['deleted'] ?? false,
      created_date: json['created_date'] ?? '',
      created_time: json['created_time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reference': reference,
      if (collectionDate != null) 'collectionDate': collectionDate,
      'amount': amount,
      if (paymentTypeId != null) 'paymentTypeId': int.tryParse(paymentTypeId!),
      if (saleId != null) 'saleId': int.tryParse(saleId!),
      'deleted': deleted,
    };
  }
}
