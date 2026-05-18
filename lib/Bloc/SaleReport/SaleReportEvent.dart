import 'package:equatable/equatable.dart';

abstract class SaleReportEvent extends Equatable {
  const SaleReportEvent();

  @override
  List<Object?> get props => [];
}

class LoadSaleReport extends SaleReportEvent {
  final String? startDate;
  final String? endDate;
  final int? outletId;
  final String? customerId;
  final String? soldById;
  final int? productId;
  final int? paymentTypeId;

  const LoadSaleReport({
    this.startDate,
    this.endDate,
    this.outletId,
    this.customerId,
    this.soldById,
    this.productId,
    this.paymentTypeId,
  });

  @override
  List<Object?> get props => [
    startDate,
    endDate,
    outletId,
    customerId,
    soldById,
    productId,
    paymentTypeId,
  ];
}