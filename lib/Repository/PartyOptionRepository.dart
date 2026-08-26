import 'package:deep_manage_app/ApiService/PartyOption/PartyOptionApi.dart';
import 'package:deep_manage_app/Model/PartyOption/PartyOptionModel.dart';

class PartyOptionRepository {
  final PartyOptionApi partyOptionApi;

  PartyOptionRepository({
    required this.partyOptionApi,
  });

  Future<List<PartyOption>> getCustomers() {
    return partyOptionApi.getCustomers();
  }

  Future<List<PartyOption>> getSuppliers() {
    return partyOptionApi.getSuppliers();
  }
}
