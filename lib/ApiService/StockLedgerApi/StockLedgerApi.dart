import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../Model/StockLedger/StockLedgerModel.dart';

part 'StockLedgerApi.g.dart';

@RestApi()
abstract class StockLedgerApi {
  factory StockLedgerApi(Dio dio, {String baseUrl}) = _StockLedgerApi;

  @GET("/stock-ledger/view")
  Future<dynamic> getLedger(
    @Query("productId") int? productId,
    @Query("warehouseId") int? warehouseId,
    @Query("outletId") int? outletId,
    @Query("transactionType") String? transactionType,
    @Query("fromDate") String? fromDate,
    @Query("toDate") String? toDate,
    @Query("sourceReference") String? sourceReference,
    @Query("page") int page,
    @Query("size") int size,
  );

  @GET("/stock-ledger/view/{id}")
  Future<StockLedgerModel> getLedgerById(@Path("id") int id);
}
