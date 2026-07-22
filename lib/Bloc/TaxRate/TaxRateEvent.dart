abstract class TaxRateEvent {}

class LoadTaxRates extends TaxRateEvent {}

class CreateTaxRate extends TaxRateEvent {
  final Map<String, dynamic> data;
  CreateTaxRate(this.data);
}
