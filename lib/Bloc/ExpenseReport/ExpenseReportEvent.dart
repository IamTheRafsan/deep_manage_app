abstract class ExpenseReportEvent {}

class LoadExpenseReport extends ExpenseReportEvent {}

class LoadExpenseReportByDate extends ExpenseReportEvent {
  final String startDate;
  final String endDate;

  LoadExpenseReportByDate({required this.startDate, required this.endDate});
}

class LoadExpenseReportByOutlet extends ExpenseReportEvent {
  final int outletId;

  LoadExpenseReportByOutlet({required this.outletId});
}

class LoadExpenseReportByWarehouse extends ExpenseReportEvent {
  final int warehouseId;

  LoadExpenseReportByWarehouse({required this.warehouseId});
}

class LoadExpenseReportByCategory extends ExpenseReportEvent {
  final int categoryId;

  LoadExpenseReportByCategory({required this.categoryId});
}

class LoadExpenseReportByPaymentType extends ExpenseReportEvent {
  final int paymentTypeId;

  LoadExpenseReportByPaymentType({required this.paymentTypeId});
}

class LoadExpenseReportByStatus extends ExpenseReportEvent {
  final String status;

  LoadExpenseReportByStatus({required this.status});
}

class LoadExpenseReportByUser extends ExpenseReportEvent {
  final String userId;

  LoadExpenseReportByUser({required this.userId});
}

class LoadExpenseReportByDateAndOutlet extends ExpenseReportEvent {
  final String startDate;
  final String endDate;
  final int outletId;

  LoadExpenseReportByDateAndOutlet({
    required this.startDate,
    required this.endDate,
    required this.outletId,
  });
}

class LoadExpenseReportByDateAndWarehouse extends ExpenseReportEvent {
  final String startDate;
  final String endDate;
  final int warehouseId;

  LoadExpenseReportByDateAndWarehouse({
    required this.startDate,
    required this.endDate,
    required this.warehouseId,
  });
}

class LoadExpenseReportByDateAndCategory extends ExpenseReportEvent {
  final String startDate;
  final String endDate;
  final int categoryId;

  LoadExpenseReportByDateAndCategory({
    required this.startDate,
    required this.endDate,
    required this.categoryId,
  });
}

class LoadExpenseReportByDateAndPaymentType extends ExpenseReportEvent {
  final String startDate;
  final String endDate;
  final int paymentTypeId;

  LoadExpenseReportByDateAndPaymentType({
    required this.startDate,
    required this.endDate,
    required this.paymentTypeId,
  });
}

class LoadExpenseReportByDateAndStatus extends ExpenseReportEvent {
  final String startDate;
  final String endDate;
  final String status;

  LoadExpenseReportByDateAndStatus({
    required this.startDate,
    required this.endDate,
    required this.status,
  });
}

class LoadExpenseReportByDateAndUser extends ExpenseReportEvent {
  final String startDate;
  final String endDate;
  final String userId;

  LoadExpenseReportByDateAndUser({
    required this.startDate,
    required this.endDate,
    required this.userId,
  });
}
