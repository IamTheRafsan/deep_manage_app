import 'package:deep_manage_app/ApiService/PurchaseReport/PurchaseReportApi.dart';
import 'package:deep_manage_app/Model/Report/PurchaseReportModel.dart';

class PurchaseReportRepository {
  final PurchaseReportApi purchaseReportApi;

  PurchaseReportRepository({required this.purchaseReportApi});

  Future<PurchaseReportModel> getReport() {
    return purchaseReportApi.getPurchaseReport();
  }
}