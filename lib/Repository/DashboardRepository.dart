import 'package:deep_manage_app/Model/Dashboard/DashboardModel.dart';
import '../../ApiService/DashboardApi/DashboardApi.dart';

class DashboardRepository {
  final DashboardApi dashboardApi;

  DashboardRepository({required this.dashboardApi});

  Future<DashboardModel> getDashboardSummary() {
    return dashboardApi.getDashboardSummary();
  }
}
