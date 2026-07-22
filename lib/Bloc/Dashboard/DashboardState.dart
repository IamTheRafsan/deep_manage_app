import 'package:deep_manage_app/Model/Dashboard/DashboardModel.dart';

abstract class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final DashboardModel summary;
  DashboardLoaded(this.summary);
}

class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}
