// lib/Bloc/ExpenseReport/ExpenseReportBloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Repository/ExpenseReportRepository.dart';
import 'ExpenseReportEvent.dart';
import 'ExpenseReportState.dart';

class ExpenseReportBloc extends Bloc<ExpenseReportEvent, ExpenseReportState> {
  final ExpenseReportRepository expenseReportRepository;

  ExpenseReportBloc({required this.expenseReportRepository})
      : super(ExpenseReportInitial()) {
    on<LoadExpenseReport>(_loadAll);
    on<LoadExpenseReportByDate>(_loadByDate);
    on<LoadExpenseReportByOutlet>(_loadByOutlet);
    on<LoadExpenseReportByWarehouse>(_loadByWarehouse);
    on<LoadExpenseReportByCategory>(_loadByCategory);
    on<LoadExpenseReportByPaymentType>(_loadByPaymentType);
    on<LoadExpenseReportByStatus>(_loadByStatus);
    on<LoadExpenseReportByUser>(_loadByUser);
    on<LoadExpenseReportByDateAndOutlet>(_loadByDateAndOutlet);
    on<LoadExpenseReportByDateAndWarehouse>(_loadByDateAndWarehouse);
    on<LoadExpenseReportByDateAndCategory>(_loadByDateAndCategory);
    on<LoadExpenseReportByDateAndPaymentType>(_loadByDateAndPaymentType);
    on<LoadExpenseReportByDateAndStatus>(_loadByDateAndStatus);
    on<LoadExpenseReportByDateAndUser>(_loadByDateAndUser);
  }

  // Load all expenses
  Future<void> _loadAll(
      LoadExpenseReport event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReport();
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by date range
  Future<void> _loadByDate(
      LoadExpenseReportByDate event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByDate(
        startDate: event.startDate,
        endDate: event.endDate,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by outlet
  Future<void> _loadByOutlet(
      LoadExpenseReportByOutlet event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByOutlet(
        outletId: event.outletId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by warehouse
  Future<void> _loadByWarehouse(
      LoadExpenseReportByWarehouse event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByWarehouse(
        warehouseId: event.warehouseId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by category
  Future<void> _loadByCategory(
      LoadExpenseReportByCategory event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByCategory(
        categoryId: event.categoryId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by payment type
  Future<void> _loadByPaymentType(
      LoadExpenseReportByPaymentType event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByPaymentType(
        paymentTypeId: event.paymentTypeId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by status
  Future<void> _loadByStatus(
      LoadExpenseReportByStatus event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByStatus(
        status: event.status,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by user
  Future<void> _loadByUser(
      LoadExpenseReportByUser event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByUser(
        userId: event.userId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by date range and outlet
  Future<void> _loadByDateAndOutlet(
      LoadExpenseReportByDateAndOutlet event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByDateAndOutlet(
        startDate: event.startDate,
        endDate: event.endDate,
        outletId: event.outletId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by date range and warehouse
  Future<void> _loadByDateAndWarehouse(
      LoadExpenseReportByDateAndWarehouse event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByDateAndWarehouse(
        startDate: event.startDate,
        endDate: event.endDate,
        warehouseId: event.warehouseId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by date range and category
  Future<void> _loadByDateAndCategory(
      LoadExpenseReportByDateAndCategory event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByDateAndCategory(
        startDate: event.startDate,
        endDate: event.endDate,
        categoryId: event.categoryId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by date range and payment type
  Future<void> _loadByDateAndPaymentType(
      LoadExpenseReportByDateAndPaymentType event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByDateAndPaymentType(
        startDate: event.startDate,
        endDate: event.endDate,
        paymentTypeId: event.paymentTypeId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by date range and status
  Future<void> _loadByDateAndStatus(
      LoadExpenseReportByDateAndStatus event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByDateAndStatus(
        startDate: event.startDate,
        endDate: event.endDate,
        status: event.status,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }

  // Load by date range and user
  Future<void> _loadByDateAndUser(
      LoadExpenseReportByDateAndUser event,
      Emitter<ExpenseReportState> emit,
      ) async {
    emit(ExpenseReportLoading());
    try {
      final data = await expenseReportRepository.getReportByDateAndUser(
        startDate: event.startDate,
        endDate: event.endDate,
        userId: event.userId,
      );
      emit(ExpenseReportLoaded(data));
    } catch (e) {
      emit(ExpenseReportError("Failed to load expense report: ${e.toString()}"));
    }
  }
}