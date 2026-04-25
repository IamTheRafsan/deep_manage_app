import 'package:deep_manage_app/Model/Sale/SaleModel.dart';

abstract class SaleState {}

class SaleInitial extends SaleState {}

class SaleLoading extends SaleState {}

class SaleLoaded extends SaleState {
  final List<SaleModel> sales;
  SaleLoaded(this.sales);
}

class SaleLoadedSingle extends SaleState {
  final SaleModel sale;
  SaleLoadedSingle(this.sale);
}

class SaleCreated extends SaleState {}

class SaleDeleted extends SaleState {}

class SaleUpdated extends SaleState {}

class SaleRestored extends SaleState {}

class SaleError extends SaleState {
  final String message;
  SaleError(this.message);
}