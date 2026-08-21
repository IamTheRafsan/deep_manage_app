abstract class TaxRateEvent {}

class LoadTaxRates extends TaxRateEvent {}

class CreateTaxRate extends TaxRateEvent {
  final Map<String, dynamic> data;
  CreateTaxRate(this.data);
}

class UpdateTaxRate extends TaxRateEvent {
  final String id;
  final Map<String, dynamic> data;
  UpdateTaxRate({required this.id, required this.data});
}

class DeleteTaxRate extends TaxRateEvent {
  final String id;
  DeleteTaxRate(this.id);
}
