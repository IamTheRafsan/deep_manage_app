import 'package:deep_manage_app/Model/TaxRate/TaxRateModel.dart';
import '../ApiService/TaxRateApi/TaxRateApi.dart';

class TaxRateRepository {
  final TaxRateApi taxRateApi;

  TaxRateRepository({required this.taxRateApi});

  Future<List<TaxRateModel>> getTaxRates() => taxRateApi.getTaxRates();

  Future<TaxRateModel> getTaxRateById(String id) => taxRateApi.getTaxRateById(id);

  Future<TaxRateModel> addTaxRate(Map<String, dynamic> data) =>
      taxRateApi.addTaxRate(data);

  Future<TaxRateModel> updateTaxRate(String id, Map<String, dynamic> data) =>
      taxRateApi.updateTaxRate(id, data);

  Future<void> deleteTaxRate(String id) => taxRateApi.deleteTaxRate(id);
}
