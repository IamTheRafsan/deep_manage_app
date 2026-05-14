import 'package:equatable/equatable.dart';

abstract class SaleReportEvent {}

class LoadSaleReport extends SaleReportEvent {
  final String? startDate;
  final String? endDate;
  final int? outletId;
  final String? customerId;
  final String? soldById;
  final int? productId;
  final int? paymentTypeId;

  LoadSaleReport({
    this.startDate,
    this.endDate,
    this.outletId,
    this.customerId,
    this.soldById,
    this.productId,
    this.paymentTypeId,
  });
}