import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportEvent.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportState.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportFilterCard.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/ExpenseReport/ExpenseReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
// import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExpenseReport extends StatefulWidget {
  const ExpenseReport({super.key});

  @override
  State<ExpenseReport> createState() => _ExpenseReportState();
}

class _ExpenseReportState extends State<ExpenseReport> {
  String selectedFilter = "ALL";

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();
  final TextEditingController outletIdController = TextEditingController();
  final TextEditingController warehouseIdController = TextEditingController();
  final TextEditingController categoryIdController = TextEditingController();
  final TextEditingController paymentTypeIdController = TextEditingController();
  final TextEditingController statusController = TextEditingController();
  final TextEditingController userIdController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<ExpenseReportBloc>().add(LoadExpenseReport());
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    outletIdController.dispose();
    warehouseIdController.dispose();
    categoryIdController.dispose();
    paymentTypeIdController.dispose();
    statusController.dispose();
    userIdController.dispose();
    super.dispose();
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  int? _parseInt(TextEditingController controller) {
    final value = int.tryParse(controller.text.trim());
    return value;
  }

  void _loadReport() {
    if (selectedFilter == "ALL") {
      context.read<ExpenseReportBloc>().add(LoadExpenseReport());
      return;
    }

    if (selectedFilter == "BY_DATE") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      if (startDate.isEmpty || endDate.isEmpty) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByDate(startDate: startDate, endDate: endDate),
      );
      return;
    }

    if (selectedFilter == "BY_OUTLET") {
      final outletId = _parseInt(outletIdController);
      if (outletId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByOutlet(outletId: outletId),
      );
      return;
    }

    if (selectedFilter == "BY_WAREHOUSE") {
      final warehouseId = _parseInt(warehouseIdController);
      if (warehouseId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByWarehouse(warehouseId: warehouseId),
      );
      return;
    }

    if (selectedFilter == "BY_CATEGORY") {
      final categoryId = _parseInt(categoryIdController);
      if (categoryId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByCategory(categoryId: categoryId),
      );
      return;
    }

    if (selectedFilter == "BY_PAYMENT_TYPE") {
      final paymentTypeId = _parseInt(paymentTypeIdController);
      if (paymentTypeId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByPaymentType(paymentTypeId: paymentTypeId),
      );
      return;
    }

    if (selectedFilter == "BY_STATUS") {
      final status = statusController.text.trim();
      if (status.isEmpty) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByStatus(status: status),
      );
      return;
    }

    if (selectedFilter == "BY_USER") {
      final userId = userIdController.text.trim();
      if (userId.isEmpty) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByUser(userId: userId),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_OUTLET") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final outletId = _parseInt(outletIdController);
      if (startDate.isEmpty || endDate.isEmpty || outletId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByDateAndOutlet(
          startDate: startDate,
          endDate: endDate,
          outletId: outletId,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_WAREHOUSE") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final warehouseId = _parseInt(warehouseIdController);
      if (startDate.isEmpty || endDate.isEmpty || warehouseId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByDateAndWarehouse(
          startDate: startDate,
          endDate: endDate,
          warehouseId: warehouseId,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_CATEGORY") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final categoryId = _parseInt(categoryIdController);
      if (startDate.isEmpty || endDate.isEmpty || categoryId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByDateAndCategory(
          startDate: startDate,
          endDate: endDate,
          categoryId: categoryId,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_PAYMENT_TYPE") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final paymentTypeId = _parseInt(paymentTypeIdController);
      if (startDate.isEmpty || endDate.isEmpty || paymentTypeId == null) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByDateAndPaymentType(
          startDate: startDate,
          endDate: endDate,
          paymentTypeId: paymentTypeId,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_STATUS") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final status = statusController.text.trim();
      if (startDate.isEmpty || endDate.isEmpty || status.isEmpty) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByDateAndStatus(
          startDate: startDate,
          endDate: endDate,
          status: status,
        ),
      );
      return;
    }

    if (selectedFilter == "BY_DATE_USER") {
      final startDate = startDateController.text.trim();
      final endDate = endDateController.text.trim();
      final userId = userIdController.text.trim();
      if (startDate.isEmpty || endDate.isEmpty || userId.isEmpty) return;

      context.read<ExpenseReportBloc>().add(
        LoadExpenseReportByDateAndUser(
          startDate: startDate,
          endDate: endDate,
          userId: userId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Expense Reports",
      onBackPressed: () {
        Navigator.of(context).pop();
      },
      body: BlocBuilder<ExpenseReportBloc, ExpenseReportState>(
        builder: (context, state) {
          if (state is ExpenseReportLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ExpenseReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is ExpenseReportLoaded) {
            final report = state.report;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headerCard(report),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Filter Reports"),
                  const SizedBox(height: 12),

                  _filterCard(),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Expense Summary"),
                  const SizedBox(height: 16),

                  InfoCard(
                    icon: Icons.receipt_long_outlined,
                    title: "Total Expenses",
                    value: report.totalExpenses.toString(),
                  ),
                  const SizedBox(height: 12),

                  InfoCard(
                    icon: Icons.account_balance_wallet_outlined,
                    title: "Total Amount",
                    value: _money(report.totalAmount),
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Expenses"),
                  const SizedBox(height: 12),

                  if (report.expenses.isEmpty)
                    InfoCard(
                      icon: Icons.money_off_outlined,
                      title: "Expenses",
                      value: "No expense found",
                    )
                  else
                    Column(
                      children: report.expenses.map((item) {
                        return _expenseCard(item);
                      }).toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return const Center(child: Text("No expense report available"));
        },
      ),
    );
  }

  Widget _filterCard() {
    return ReportFilterCard(
      selectedValue: selectedFilter,
      items: const [
        DropdownMenuItem(value: "ALL", child: Text("All Expenses")),
        DropdownMenuItem(value: "BY_DATE", child: Text("By Date Range")),
        DropdownMenuItem(value: "BY_OUTLET", child: Text("By Outlet")),
        DropdownMenuItem(value: "BY_WAREHOUSE", child: Text("By Warehouse")),
        DropdownMenuItem(value: "BY_CATEGORY", child: Text("By Category")),
        DropdownMenuItem(
          value: "BY_PAYMENT_TYPE",
          child: Text("By Payment Type"),
        ),
        DropdownMenuItem(value: "BY_STATUS", child: Text("By Status")),
        DropdownMenuItem(value: "BY_USER", child: Text("By User")),
        DropdownMenuItem(
          value: "BY_DATE_OUTLET",
          child: Text("By Date + Outlet"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_WAREHOUSE",
          child: Text("By Date + Warehouse"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_CATEGORY",
          child: Text("By Date + Category"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_PAYMENT_TYPE",
          child: Text("By Date + Payment Type"),
        ),
        DropdownMenuItem(
          value: "BY_DATE_STATUS",
          child: Text("By Date + Status"),
        ),
        DropdownMenuItem(value: "BY_DATE_USER", child: Text("By Date + User")),
      ],
      onChanged: (value) {
        if (value == null) return;

        setState(() {
          selectedFilter = value;
        });
      },
      fields: [
        if (_needsDateRange()) ...[
          TextFormField(
            controller: startDateController,
            decoration: const InputDecoration(
              labelText: "Start Date",
              hintText: "YYYY-MM-DD",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: endDateController,
            decoration: const InputDecoration(
              labelText: "End Date",
              hintText: "YYYY-MM-DD",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsOutletId()) ...[
          if (_needsDateRange()) const SizedBox(height: 12),
          TextFormField(
            controller: outletIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Outlet ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsWarehouseId()) ...[
          if (_needsDateRange() || _needsOutletId()) const SizedBox(height: 12),
          TextFormField(
            controller: warehouseIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Warehouse ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsCategoryId()) ...[
          if (_needsDateRange() || _needsOutletId() || _needsWarehouseId())
            const SizedBox(height: 12),
          TextFormField(
            controller: categoryIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Category ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsPaymentTypeId()) ...[
          if (_needsDateRange() ||
              _needsOutletId() ||
              _needsWarehouseId() ||
              _needsCategoryId())
            const SizedBox(height: 12),
          TextFormField(
            controller: paymentTypeIdController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Payment Type ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsStatus()) ...[
          if (_needsDateRange() ||
              _needsOutletId() ||
              _needsWarehouseId() ||
              _needsCategoryId() ||
              _needsPaymentTypeId())
            const SizedBox(height: 12),
          TextFormField(
            controller: statusController,
            decoration: const InputDecoration(
              labelText: "Status",
              hintText: "PAID / UNPAID / DUE",
              border: OutlineInputBorder(),
            ),
          ),
        ],
        if (_needsUserId()) ...[
          if (_needsDateRange() ||
              _needsOutletId() ||
              _needsWarehouseId() ||
              _needsCategoryId() ||
              _needsPaymentTypeId() ||
              _needsStatus())
            const SizedBox(height: 12),
          TextFormField(
            controller: userIdController,
            decoration: const InputDecoration(
              labelText: "User ID",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ],
      onApply: _loadReport,
    );
  }

  bool _needsDateRange() {
    return selectedFilter == "BY_DATE" ||
        selectedFilter == "BY_DATE_OUTLET" ||
        selectedFilter == "BY_DATE_WAREHOUSE" ||
        selectedFilter == "BY_DATE_CATEGORY" ||
        selectedFilter == "BY_DATE_PAYMENT_TYPE" ||
        selectedFilter == "BY_DATE_STATUS" ||
        selectedFilter == "BY_DATE_USER";
  }

  bool _needsOutletId() {
    return selectedFilter == "BY_OUTLET" || selectedFilter == "BY_DATE_OUTLET";
  }

  bool _needsWarehouseId() {
    return selectedFilter == "BY_WAREHOUSE" ||
        selectedFilter == "BY_DATE_WAREHOUSE";
  }

  bool _needsCategoryId() {
    return selectedFilter == "BY_CATEGORY" ||
        selectedFilter == "BY_DATE_CATEGORY";
  }

  bool _needsPaymentTypeId() {
    return selectedFilter == "BY_PAYMENT_TYPE" ||
        selectedFilter == "BY_DATE_PAYMENT_TYPE";
  }

  bool _needsStatus() {
    return selectedFilter == "BY_STATUS" || selectedFilter == "BY_DATE_STATUS";
  }

  bool _needsUserId() {
    return selectedFilter == "BY_USER" || selectedFilter == "BY_DATE_USER";
  }

  Widget _headerCard(ExpenseReportModel report) {
    return ReportHeaderCard(
      icon: Icons.money_off_outlined,
      title: "Total Expense Amount",
      value: _money(report.totalAmount),
      subtitle: "${report.totalExpenses} expenses",
    );
  }

  Widget _expenseCard(ExpenseReportItem item) {
    final List<Widget> detailRows = [
      ReportDetailRow(
        icon: Icons.category_outlined,
        title: "Category",
        value: item.categoryName,
      ),
      const SizedBox(height: 8),
      ReportDetailRow(
        icon: Icons.info_outline,
        title: "Status",
        value: item.status,
      ),
      const SizedBox(height: 8),
      ReportDetailRow(
        icon: Icons.credit_card_outlined,
        title: "Payment Type",
        value: item.paymentTypeName,
      ),
      const SizedBox(height: 8),
      ReportDetailRow(
        icon: Icons.warehouse_outlined,
        title: "Warehouse",
        value: item.warehouseName,
      ),
      const SizedBox(height: 8),
      ReportDetailRow(
        icon: Icons.store_outlined,
        title: "Outlet",
        value: item.outletName,
      ),
      const SizedBox(height: 8),
      ReportDetailRow(
        icon: Icons.account_balance_wallet_outlined,
        title: "Amount",
        value: _money(item.amount),
      ),
    ];

    if (item.description.isNotEmpty) {
      detailRows.add(const SizedBox(height: 8));
      detailRows.add(
        ReportDetailRow(
          icon: Icons.description_outlined,
          title: "Description",
          value: item.description,
        ),
      );
    }

    return ReportItemCard(
      icon: Icons.receipt_long_outlined,
      title: item.name,
      subtitle: "Date: ${item.createdDate}",
      detailRows: detailRows,
    );
  }
}
