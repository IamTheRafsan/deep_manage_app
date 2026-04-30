class CustomerReportModel {
  final int saleId;
  final String reference;
  final String saleDate;
  final String customerId;
  final String customerName;
  final int outletId;
  final String outletName;
  final int paymentTypeId;
  final String paymentTypeName;
  final double totalAmount;

  CustomerReportModel({
    required this.saleId,
    required this.reference,
    required this.saleDate,
    required this.customerId,
    required this.customerName,
    required this.outletId,
    required this.outletName,
    required this.paymentTypeId,
    required this.paymentTypeName,
    required this.totalAmount,
  });

  factory CustomerReportModel.fromJson(Map<String, dynamic> json) {
    return CustomerReportModel(
      saleId: json['saleId'] ?? 0,
      reference: json['reference'] ?? '',
      saleDate: json['saleDate'] ?? '',
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? 'Unknown',
      outletId: json['outletId'] ?? 0,
      outletName: json['outletName'] ?? 'Unknown',
      paymentTypeId: json['paymentTypeId'] ?? 0,
      paymentTypeName: json['paymentTypeName'] ?? 'Unknown',
      totalAmount: double.tryParse((json['totalAmount'] ?? 0).toString()) ?? 0.0,
    );
  }
}
