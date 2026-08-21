class CouponModel {
  final String id;
  final String code;
  final String discountType; // PERCENTAGE or FIXED
  final double discountValue;
  final String status;
  final String? expiryDate;
  final int? maxUses;
  final int currentUses;
  final bool deleted;
  final String? created_date;
  final String? created_time;

  CouponModel({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.status = 'ACTIVE',
    this.expiryDate,
    this.maxUses,
    this.currentUses = 0,
    this.deleted = false,
    this.created_date,
    this.created_time,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: json['id'].toString(),
      code: json['code'] ?? '',
      discountType: json['discountType'] ?? 'PERCENTAGE',
      discountValue: double.tryParse((json['discountValue'] ?? json['discountPercentage'] ?? 0).toString()) ?? 0.0,
      status: json['status']?.toString() ?? 'ACTIVE',
      expiryDate: json['expiryDate']?.toString(),
      maxUses: json['maxUses'] != null ? int.tryParse(json['maxUses'].toString()) : null,
      currentUses: int.tryParse((json['currentUses'] ?? 0).toString()) ?? 0,
      deleted: json['deleted'] ?? false,
      created_date: json['created_date'] ?? '',
      created_time: json['created_time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'discountType': discountType,
      'discountValue': discountValue,
      'status': status,
      if (expiryDate != null) 'expiryDate': expiryDate,
      if (maxUses != null) 'maxUses': maxUses,
      'currentUses': currentUses,
      'deleted': deleted,
    };
  }
}
