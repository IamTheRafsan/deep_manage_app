import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../Model/PurchaseReturn/PurchaseReturnModel.dart';

part 'PurchaseReturnApi.g.dart';

@RestApi()
abstract class PurchaseReturnApi {
  factory PurchaseReturnApi(Dio dio, {String baseUrl}) = _PurchaseReturnApi;

  @POST('/purchase-return/add')
  Future<PurchaseReturnModel> addPurchaseReturn(@Body() Map<String, dynamic> data);

  @GET('/purchase-return/view')
  Future<List<PurchaseReturnModel>> getPurchaseReturns();

  @GET('/purchase-return/view/{id}')
  Future<PurchaseReturnModel> getPurchaseReturnById(@Path('id') int id);

  @PUT('/purchase-return/update/{id}')
  Future<PurchaseReturnModel> updatePurchaseReturn(@Path('id') int id, @Body() Map<String, dynamic> data);

  @DELETE('/purchase-return/delete/{id}')
  Future<void> deletePurchaseReturn(@Path('id') int id);
}
