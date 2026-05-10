import 'package:deep_manage_app/ApiService/SaleReturnApi/SaleReturnApi.dart';
import 'package:deep_manage_app/Model/SaleReturn/SaleReturnModel.dart';

class SaleReturnRepository {
  final SaleReturnApi saleReturnApi;

  SaleReturnRepository({
    required this.saleReturnApi,
  });

  Future<SaleReturnModel> addSaleReturn(Map<String, dynamic> data) {
    return saleReturnApi.addSaleReturn(data);
  }

  Future<List<SaleReturnModel>> getSaleReturns() {
    return saleReturnApi.getSaleReturns();
  }

  Future<SaleReturnModel> getSaleReturnById(int id) {
    return saleReturnApi.getSaleReturnById(id);
  }

  Future<SaleReturnModel> updateSaleReturn(
      int id,
      Map<String, dynamic> data,
      ) {
    return saleReturnApi.updateSaleReturn(id, data);
  }

  Future<void> deleteSaleReturn(int id) {
    return saleReturnApi.deleteSaleReturn(id);
  }
}