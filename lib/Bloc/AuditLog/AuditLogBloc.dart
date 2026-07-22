import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Repository/AuditLogRepository.dart';
import 'AuditLogEvent.dart';
import 'AuditLogState.dart';

class AuditLogBloc extends Bloc<AuditLogEvent, AuditLogState> {
  final AuditLogRepository auditLogRepository;

  String? _currentEntityType;
  String? _currentAction;
  String? _currentStartDate;
  String? _currentEndDate;

  AuditLogBloc({required this.auditLogRepository}) : super(AuditLogInitial()) {
    on<LoadAuditLogs>(_onLoadAuditLogs);
    on<LoadMoreAuditLogs>(_onLoadMoreAuditLogs);
  }

  Future<void> _onLoadAuditLogs(LoadAuditLogs event, Emitter<AuditLogState> emit) async {
    emit(AuditLogLoading());
    try {
      _currentEntityType = event.entityType;
      _currentAction = event.action;
      _currentStartDate = event.startDate;
      _currentEndDate = event.endDate;

      final response = await auditLogRepository.getAuditLogs(
        page: event.page,
        entityType: _currentEntityType,
        action: _currentAction,
        startDate: _currentStartDate,
        endDate: _currentEndDate,
      );
      
      emit(AuditLogLoaded(
        logs: response.content,
        currentPage: response.number,
        hasMore: !response.last,
      ));
    } catch (e) {
      emit(AuditLogError(message: e.toString()));
    }
  }

  Future<void> _onLoadMoreAuditLogs(LoadMoreAuditLogs event, Emitter<AuditLogState> emit) async {
    final currentState = state;
    if (currentState is AuditLogLoaded && currentState.hasMore) {
      try {
        final nextPage = currentState.currentPage + 1;
        final response = await auditLogRepository.getAuditLogs(
          page: nextPage,
          entityType: _currentEntityType,
          action: _currentAction,
          startDate: _currentStartDate,
          endDate: _currentEndDate,
        );
        
        emit(AuditLogLoaded(
          logs: [...currentState.logs, ...response.content],
          currentPage: response.number,
          hasMore: !response.last,
        ));
      } catch (e) {
        emit(AuditLogError(message: e.toString()));
      }
    }
  }
}
