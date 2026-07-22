import '../ApiService/AuditLogApi/AuditLogApi.dart';
import '../Model/AuditLog/AuditLogModel.dart';
import '../Model/PaginatedResponse.dart';

class AuditLogRepository {
  final AuditLogApi auditLogApi;

  AuditLogRepository({required this.auditLogApi});

  Future<PaginatedResponse<AuditLogModel>> getAuditLogs({
    int page = 0,
    int size = 20,
    String? entityType,
    String? action,
    String? startDate,
    String? endDate,
  }) async {
    final response = await auditLogApi.getAuditLogs(
      page: page,
      size: size,
      entityType: entityType,
      action: action,
      startDate: startDate,
      endDate: endDate,
    );
    return PaginatedResponse.fromJson(response, AuditLogModel.fromJson);
  }
}
