import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:retrofit/error_logger.dart';

import '../../Model/SaleReturn/SaleReturnModel.dart';

part 'SaleReturnApi.g.dart';

@RestApi()
abstract class SaleReturnApi {
  factory SaleReturnApi(
      Dio dio, {
        String baseUrl,
        ParseErrorLogger? errorLogger,
      }) = _SaleReturnApi;

  @POST('/sale-return/add')
  Future<SaleReturnModel> addSaleReturn(
      @Body() Map<String, dynamic> data,
      );

  @GET('/sale-return/view')
  Future<List<SaleReturnModel>> getSaleReturns();

  @GET('/sale-return/view/{id}')
  Future<SaleReturnModel> getSaleReturnById(
      @Path('id') int id,
      );

  @PUT('/sale-return/update/{id}')
  Future<SaleReturnModel> updateSaleReturn(
      @Path('id') int id,
      @Body() Map<String, dynamic> data,
      );

  @DELETE('/sale-return/delete/{id}')
  Future<void> deleteSaleReturn(
      @Path('id') int id,
      );
}