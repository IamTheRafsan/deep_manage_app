import 'package:deep_manage_app/Model/PartyOption/PartyOptionModel.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'PartyOptionApi.g.dart';

/// Populates the report party pickers. These two endpoints return only parties
/// that have actually transacted (distinct Sale.customer / Purchase.supplier),
/// so the dropdowns list real customers / suppliers instead of every user.
@RestApi()
abstract class PartyOptionApi {
  factory PartyOptionApi(Dio dio, {String baseUrl}) = _PartyOptionApi;

  @GET("/customer-report/customers")
  Future<List<PartyOption>> getCustomers();

  @GET("/supplier-report/suppliers")
  Future<List<PartyOption>> getSuppliers();
}
