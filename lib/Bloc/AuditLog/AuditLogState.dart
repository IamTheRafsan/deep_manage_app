import 'package:equatable/equatable.dart';
import '../../Model/AuditLog/AuditLogModel.dart';

abstract class AuditLogState extends Equatable {
  const AuditLogState();

  @override
  List<Object?> get props => [];
}

class AuditLogInitial extends AuditLogState {}

class AuditLogLoading extends AuditLogState {}

class AuditLogLoaded extends AuditLogState {
  final List<AuditLogModel> logs;
  final int currentPage;
  final bool hasMore;

  const AuditLogLoaded({
    required this.logs,
    required this.currentPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [logs, currentPage, hasMore];
}

class AuditLogError extends AuditLogState {
  final String message;

  const AuditLogError({required this.message});

  @override
  List<Object?> get props => [message];
}
