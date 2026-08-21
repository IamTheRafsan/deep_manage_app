import 'package:deep_manage_app/Model/TaxRate/TaxRateModel.dart';

abstract class TaxRateState {}

class TaxRateInitial extends TaxRateState {}

class TaxRateLoading extends TaxRateState {}

class TaxRateLoaded extends TaxRateState {
  final List<TaxRateModel> taxRates;
  TaxRateLoaded(this.taxRates);
}

class TaxRateCreated extends TaxRateState {}

class TaxRateUpdated extends TaxRateState {}

class TaxRateDeleted extends TaxRateState {}

class TaxRateError extends TaxRateState {
  final String message;
  TaxRateError(this.message);
}
