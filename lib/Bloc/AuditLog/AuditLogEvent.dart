import 'package:equatable/equatable.dart';

abstract class AuditLogEvent extends Equatable {
  const AuditLogEvent();

  @override
  List<Object?> get props => [];
}

class LoadAuditLogs extends AuditLogEvent {
  final int page;
  final String? entityType;
  final String? action;
  final String? startDate;
  final String? endDate;

  const LoadAuditLogs({
    this.page = 0,
    this.entityType,
    this.action,
    this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [page, entityType, action, startDate, endDate];
}

class LoadMoreAuditLogs extends AuditLogEvent {
  const LoadMoreAuditLogs();
}
