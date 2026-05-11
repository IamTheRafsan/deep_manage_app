import 'package:equatable/equatable.dart';

abstract class SaleReportEvent extends Equatable {
  const SaleReportEvent();

  @override
  List<Object?> get props => [];
}

class LoadAllSaleReports extends SaleReportEvent {
  const LoadAllSaleReports();
}

class LoadSaleReportsByDate extends SaleReportEvent {
  final String startDate;
  final String endDate;

  const LoadSaleReportsByDate({
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object?> get props => [startDate, endDate];
}

class LoadSaleReportsByOutlet extends SaleReportEvent {
  final int outletId;

  const LoadSaleReportsByOutlet(this.outletId);

  @override
  List<Object?> get props => [outletId];
}

class LoadSaleReportsByCustomer extends SaleReportEvent {
  final String customerId;

  const LoadSaleReportsByCustomer(this.customerId);

  @override
  List<Object?> get props => [customerId];
}

class LoadSaleReportsBySoldBy extends SaleReportEvent {
  final String soldById;

  const LoadSaleReportsBySoldBy(this.soldById);

  @override
  List<Object?> get props => [soldById];
}

class LoadSaleReportsByProduct extends SaleReportEvent {
  final int productId;

  const LoadSaleReportsByProduct(this.productId);

  @override
  List<Object?> get props => [productId];
}

class LoadSaleReportsByPaymentType extends SaleReportEvent {
  final int paymentTypeId;

  const LoadSaleReportsByPaymentType(this.paymentTypeId);

  @override
  List<Object?> get props => [paymentTypeId];
}