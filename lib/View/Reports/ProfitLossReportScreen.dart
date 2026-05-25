import 'package:deep_manage_app/Bloc/ProfitLossReport/ProfitLossReportBloc.dart';
import 'package:deep_manage_app/Bloc/ProfitLossReport/ProfitLossReportEvent.dart';
import 'package:deep_manage_app/Bloc/ProfitLossReport/ProfitLossReportState.dart';
import 'package:deep_manage_app/Bloc/ExpenseCategory/ExpenseCategoryBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseCategory/ExpenseCategoryEventBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseCategory/ExpenseCategoryStateBloc.dart';
import 'package:deep_manage_app/Bloc/DepositCategory/DepositCategoryBloc.dart';
import 'package:deep_manage_app/Bloc/DepositCategory/DepositCategoryEvent.dart';
import 'package:deep_manage_app/Bloc/DepositCategory/DepositCategoryState.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletBloc.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletEvent.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletState.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseEvent.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseState.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/SecondaryButton.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';

class ProfitLossReportScreen extends StatefulWidget {
  const ProfitLossReportScreen({super.key});

  @override
  State<ProfitLossReportScreen> createState() => _ProfitLossReportScreenState();
}

class _ProfitLossReportScreenState extends State<ProfitLossReportScreen> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  int? selectedOutletId;
  int? selectedWarehouseId;
  int? selectedExpenseCategoryId;
  int? selectedDepositCategoryId;

  @override
  void initState() {
    super.initState();
    context.read<ProfitLossReportBloc>().add(const LoadProfitLossReport());
    context.read<OutletBloc>().add(LoadOutlet());
    context.read<WarehouseBloc>().add(LoadWarehouse());
    context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
    context.read<DepositCategoryBloc>().add(LoadDepositCategory());
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  String _percentage(double value) {
    return "${value.toStringAsFixed(2)}%";
  }

  String? _textOrNull(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  void _loadReport() {
    context.read<ProfitLossReportBloc>().add(
      LoadProfitLossReport(
        startDate: _textOrNull(startDateController),
        endDate: _textOrNull(endDateController),
        outletId: selectedOutletId,
        warehouseId: selectedWarehouseId,
        expenseCategoryId: selectedExpenseCategoryId,
        depositCategoryId: selectedDepositCategoryId,
      ),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();
    setState(() {
      selectedOutletId = null;
      selectedWarehouseId = null;
      selectedExpenseCategoryId = null;
      selectedDepositCategoryId = null;
    });
    context.read<ProfitLossReportBloc>().add(const LoadProfitLossReport());
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null) return;
    controller.text =
    "${pickedDate.year.toString().padLeft(4, '0')}-"
        "${pickedDate.month.toString().padLeft(2, '0')}-"
        "${pickedDate.day.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Profit & Loss Report",
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<ProfitLossReportBloc, ProfitLossReportState>(
        builder: (context, state) {
          if (state is ProfitLossReportLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is ProfitLossReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is ProfitLossReportLoaded) {
            final report = state.report;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card - Net Profit
                  ReportHeaderCard(
                    icon: Icons.show_chart_outlined,
                    title: "Net Profit",
                    value: _money(report.netProfit),
                    subtitle: "${_percentage(report.netProfitMargin)} margin",
                  ),
                  const SizedBox(height: 28),

                  // Filter Section
                  const ReportSectionTitle(title: "Filter Reports"),
                  const SizedBox(height: 12),
                  _filterCard(),
                  const SizedBox(height: 28),

                  // Summary Section
                  const ReportSectionTitle(title: "Financial Summary"),
                  const SizedBox(height: 16),
                  _summaryCards(report),
                  const SizedBox(height: 28),

                  // Breakdown Sections
                  if (report.expenseBreakdown.isNotEmpty) ...[
                    const ReportSectionTitle(title: "Expense Breakdown"),
                    const SizedBox(height: 12),
                    _breakdownCard(report.expenseBreakdown, isExpense: true),
                    const SizedBox(height: 28),
                  ],

                  if (report.depositBreakdown.isNotEmpty) ...[
                    const ReportSectionTitle(title: "Deposit Breakdown"),
                    const SizedBox(height: 12),
                    _breakdownCard(report.depositBreakdown, isExpense: false),
                    const SizedBox(height: 28),
                  ],
                ],
              ),
            );
          }

          return const Center(child: Text("No profit & loss report available"));
        },
      ),
    );
  }

  Widget _filterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          TextInputField(
            controller: startDateController,
            label: "Start Date",
            hintText: "YYYY-MM-DD",
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(startDateController),
          ),
          const SizedBox(height: 12),
          TextInputField(
            controller: endDateController,
            label: "End Date",
            hintText: "YYYY-MM-DD",
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(endDateController),
          ),
          const SizedBox(height: 12),
          _outletDropdown(),
          const SizedBox(height: 12),
          _warehouseDropdown(),
          const SizedBox(height: 12),
          _expenseCategoryDropdown(),
          const SizedBox(height: 12),
          _depositCategoryDropdown(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  text: "Clear",
                  icon: Icons.clear_outlined,
                  onPressed: _clearFilters,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  text: "Apply",
                  icon: Icons.filter_alt_outlined,
                  onPressed: _loadReport,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _outletDropdown() {
    return BlocBuilder<OutletBloc, OutletState>(
      builder: (context, state) {
        if (state is OutletLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is OutletLoaded) {
          return DropDownInputField<int>(
            value: selectedOutletId,
            label: "Outlet",
            hintText: "Select outlet",
            items: state.outlets.map((outlet) {
              return DropdownMenuItem<int>(
                value: int.parse(outlet.id.toString()),
                child: Text(outlet.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => selectedOutletId = value);
            },
          );
        }
        return DropDownInputField<int>(
          value: selectedOutletId,
          label: "Outlet",
          hintText: "No outlet found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _warehouseDropdown() {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is WarehouseLoaded) {
          return DropDownInputField<int>(
            value: selectedWarehouseId,
            label: "Warehouse",
            hintText: "Select warehouse",
            items: state.warehouses.map((warehouse) {
              return DropdownMenuItem<int>(
                value: int.parse(warehouse.id),
                child: Text(warehouse.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => selectedWarehouseId = value);
            },
          );
        }
        return DropDownInputField<int>(
          value: selectedWarehouseId,
          label: "Warehouse",
          hintText: "No warehouse found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _expenseCategoryDropdown() {
    return BlocBuilder<ExpenseCategoryBloc, ExpenseCategoryState>(
      builder: (context, state) {
        if (state is ExpenseCategoryLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is ExpenseCategoryLoaded) {
          return DropDownInputField<int>(
            value: selectedExpenseCategoryId,
            label: "Expense Category",
            hintText: "Select expense category",
            items: state.expenseCategories.map((category) {
              return DropdownMenuItem<int>(
                value: int.parse(category.id),
                child: Text(category.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => selectedExpenseCategoryId = value);
            },
          );
        }
        return DropDownInputField<int>(
          value: selectedExpenseCategoryId,
          label: "Expense Category",
          hintText: "No expense categories found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _depositCategoryDropdown() {
    return BlocBuilder<DepositCategoryBloc, DepositCategoryState>(
      builder: (context, state) {
        if (state is DepositCategoryLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is DepositCategoryLoaded) {
          return DropDownInputField<int>(
            value: selectedDepositCategoryId,
            label: "Deposit Category",
            hintText: "Select deposit category",
            items: state.depositCategories.map((category) {
              return DropdownMenuItem<int>(
                value: int.parse(category.id),
                child: Text(category.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => selectedDepositCategoryId = value);
            },
          );
        }
        return DropDownInputField<int>(
          value: selectedDepositCategoryId,
          label: "Deposit Category",
          hintText: "No deposit categories found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _summaryCards(ProfitLossReportModel report) {
    return Column(
      children: [
        // Revenue & COGS
        Row(
          children: [
            Expanded(
              child: InfoCard(
                icon: Icons.attach_money_outlined,
                title: "Revenue",
                value: _money(report.totalRevenue),
                subTitle: "${report.totalSalesCount} sales",
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InfoCard(
                icon: Icons.shopping_cart_outlined,
                title: "COGS",
                value: _money(report.totalCogs),
                subTitle: "${report.totalPurchasesCount} purchases",
                valueColor: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Gross Profit
        InfoCard(
          icon: Icons.trending_up_outlined,
          title: "Gross Profit",
          value: _money(report.grossProfit),
          subTitle: "${_percentage(report.grossProfitMargin)} margin",
          valueColor: report.grossProfit >= 0 ? Colors.green : Colors.red,
        ),
        const SizedBox(height: 12),

        // Expenses
        Row(
          children: [
            Expanded(
              child: InfoCard(
                icon: Icons.money_off_outlined,
                title: "Expenses",
                value: _money(report.totalExpenses),
                subTitle: "${report.totalExpensesCount} transactions",
                valueColor: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InfoCard(
                icon: Icons.account_balance_wallet_outlined,
                title: "Other Income",
                value: _money(report.totalDeposits),
                subTitle: "${report.totalDepositsCount} deposits",
                valueColor: Colors.blue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Operating Profit
        InfoCard(
          icon: Icons.business_center_outlined,
          title: "Operating Profit",
          value: _money(report.operatingProfit),
          subTitle: "${_percentage(report.operatingProfitMargin)} margin",
          valueColor: report.operatingProfit >= 0 ? Colors.green : Colors.red,
        ),
        const SizedBox(height: 12),

        // Net Profit (Highlighted)
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.primaryColor.withOpacity(0.1),
                color.primaryColor.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.primaryColor),
          ),
          child: InfoCard(
            icon: Icons.emoji_events_outlined,
            title: "NET PROFIT",
            value: _money(report.netProfit),
            subTitle: "${_percentage(report.netProfitMargin)} margin",
            valueColor: report.netProfit >= 0 ? Colors.green : Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _breakdownCard(dynamic breakdown, {required bool isExpense}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.primaryColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          for (int i = 0; i < breakdown.length; i++) ...[
            _breakdownRow(breakdown[i], isExpense: isExpense),
            if (i < breakdown.length - 1) const Divider(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _breakdownRow(dynamic item, {required bool isExpense}) {
    return Row(
      children: [
        Icon(
          isExpense ? Icons.category_outlined : Icons.attach_money_outlined,
          size: 20,
          color: isExpense ? Colors.orange : Colors.blue,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.categoryName,
                style: AppText.BodyText(),
              ),
              Text(
                "${item.count} transaction${item.count != 1 ? 's' : ''}",
                style: AppText.BodyText(),
              ),
            ],
          ),
        ),
        Text(
          _money(item.totalAmount),
          style: AppText.BodyText(
          ),
        ),
      ],
    );
  }
}