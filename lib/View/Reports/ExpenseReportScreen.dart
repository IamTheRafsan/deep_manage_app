import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportEvent.dart';
import 'package:deep_manage_app/Bloc/ExpenseReport/ExpenseReportState.dart';

import 'package:deep_manage_app/Bloc/ExpenseCategory/ExpenseCategoryBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseCategory/ExpenseCategoryEventBloc.dart';
import 'package:deep_manage_app/Bloc/ExpenseCategory/ExpenseCategoryStateBloc.dart';

import 'package:deep_manage_app/Bloc/Outlet/OutletBloc.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletEvent.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletState.dart';

import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseEvent.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseState.dart';

import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';

import 'package:deep_manage_app/Bloc/PaymentType/PaymentTypeBloc.dart';
import 'package:deep_manage_app/Bloc/PaymentType/PaymentTypeEvent.dart';
import 'package:deep_manage_app/Bloc/PaymentType/PaymentTypeState.dart';

import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/SecondaryButton.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/ExpenseReport/ExpenseReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';

class ExpenseReport extends StatefulWidget {
  const ExpenseReport({super.key});

  @override
  State<ExpenseReport> createState() => _ExpenseReportState();
}

class _ExpenseReportState extends State<ExpenseReport> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  // Filter values
  int? selectedOutletId;
  int? selectedWarehouseId;
  int? selectedCategoryId;
  int? selectedPaymentTypeId;
  String? selectedStatus;
  String? selectedUserId;

  final List<String> _statusOptions = ['PAID', 'UNPAID', 'DUE'];

  @override
  void initState() {
    super.initState();

    context.read<ExpenseReportBloc>().add(const LoadExpenseReport());

    context.read<OutletBloc>().add(LoadOutlet());
    context.read<WarehouseBloc>().add(LoadWarehouse());
    context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
    context.read<UserBloc>().add(LoadUser());
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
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

  String? _textOrNull(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  void _loadReport() {
    final startDate = _textOrNull(startDateController);
    final endDate = _textOrNull(endDateController);

    // If date range is selected, use date range events
    if (startDate != null && endDate != null) {
      if (selectedOutletId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByDateAndOutlet(
            startDate: startDate,
            endDate: endDate,
            outletId: selectedOutletId!,
          ),
        );
      } else if (selectedWarehouseId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByDateAndWarehouse(
            startDate: startDate,
            endDate: endDate,
            warehouseId: selectedWarehouseId!,
          ),
        );
      } else if (selectedCategoryId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByDateAndCategory(
            startDate: startDate,
            endDate: endDate,
            categoryId: selectedCategoryId!,
          ),
        );
      } else if (selectedPaymentTypeId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByDateAndPaymentType(
            startDate: startDate,
            endDate: endDate,
            paymentTypeId: selectedPaymentTypeId!,
          ),
        );
      } else if (selectedStatus != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByDateAndStatus(
            startDate: startDate,
            endDate: endDate,
            status: selectedStatus!,
          ),
        );
      } else if (selectedUserId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByDateAndUser(
            startDate: startDate,
            endDate: endDate,
            userId: selectedUserId!,
          ),
        );
      } else {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByDate(
            startDate: startDate,
            endDate: endDate,
          ),
        );
      }
    } else {
      // Single filter without date range
      if (selectedOutletId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByOutlet(outletId: selectedOutletId!),
        );
      } else if (selectedWarehouseId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByWarehouse(warehouseId: selectedWarehouseId!),
        );
      } else if (selectedCategoryId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByCategory(categoryId: selectedCategoryId!),
        );
      } else if (selectedPaymentTypeId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByPaymentType(paymentTypeId: selectedPaymentTypeId!),
        );
      } else if (selectedStatus != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByStatus(status: selectedStatus!),
        );
      } else if (selectedUserId != null) {
        context.read<ExpenseReportBloc>().add(
          LoadExpenseReportByUser(userId: selectedUserId!),
        );
      } else {
        context.read<ExpenseReportBloc>().add(const LoadExpenseReport());
      }
    }
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();

    setState(() {
      selectedOutletId = null;
      selectedWarehouseId = null;
      selectedCategoryId = null;
      selectedPaymentTypeId = null;
      selectedStatus = null;
      selectedUserId = null;
    });

    context.read<ExpenseReportBloc>().add(const LoadExpenseReport());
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
      title: "Expense Reports",
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<ExpenseReportBloc, ExpenseReportState>(
        builder: (context, state) {
          if (state is ExpenseReportLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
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
                  ReportHeaderCard(
                    icon: Icons.money_off_outlined,
                    title: "Total Expense Amount",
                    value: _money(report.totalAmount),
                    subtitle: "${report.totalExpenses} expenses",
                  ),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Filter Reports"),
                  const SizedBox(height: 12),
                  _filterCard(),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Expense Summary"),
                  const SizedBox(height: 16),
                  _summaryCards(report),

                  const SizedBox(height: 28),

                  const ReportSectionTitle(title: "Expenses"),
                  const SizedBox(height: 12),

                  if (report.expenses.isEmpty)
                    const InfoCard(
                      icon: Icons.money_off_outlined,
                      title: "Expenses",
                      value: "No expenses found",
                    )
                  else
                    Column(
                      children: report.expenses
                          .map((expense) => _expenseCard(expense))
                          .toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return Center(
            child: Text(
              "No expense report available",
              style: AppText.BodyText(),
            ),
          );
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
        border: Border.all(
          color: color.primaryColor.withOpacity(0.3),
        ),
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

          _categoryDropdown(),
          const SizedBox(height: 12),

          _paymentTypeDropdown(),
          const SizedBox(height: 12),

          _statusDropdown(),
          const SizedBox(height: 12),

          _userDropdown(),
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
            items: state.outlets.map<DropdownMenuItem<int>>((outlet) {
              return DropdownMenuItem<int>(
                value: int.parse(outlet.id.toString()),
                child: Text(outlet.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedOutletId = value;
              });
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
            items: state.warehouses.map<DropdownMenuItem<int>>((warehouse) {
              return DropdownMenuItem<int>(
                value: int.parse(warehouse.id),
                child: Text(warehouse.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedWarehouseId = value;
              });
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

  Widget _categoryDropdown() {
    return BlocBuilder<ExpenseCategoryBloc, ExpenseCategoryState>(
      builder: (context, state) {
        if (state is ExpenseCategoryLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is ExpenseCategoryLoaded) {
          return DropDownInputField<int>(
            value: selectedCategoryId,
            label: "Category",
            hintText: "Select category",
            items: state.expenseCategories.map<DropdownMenuItem<int>>((category) {
              return DropdownMenuItem<int>(
                value: int.parse(category.id),
                child: Text(category.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedCategoryId = value;
              });
            },
          );
        }

        return DropDownInputField<int>(
          value: selectedCategoryId,
          label: "Category",
          hintText: "No category found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _paymentTypeDropdown() {
    return BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
      builder: (context, state) {
        if (state is PaymentTypeLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is PaymentTypeLoaded) {
          return DropDownInputField<int>(
            value: selectedPaymentTypeId,
            label: "Payment Type",
            hintText: "Select payment type",
            items: state.paymentTypes.map<DropdownMenuItem<int>>((paymentType) {
              return DropdownMenuItem<int>(
                value: int.parse(paymentType.id),
                child: Text(paymentType.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedPaymentTypeId = value;
              });
            },
          );
        }

        return DropDownInputField<int>(
          value: selectedPaymentTypeId,
          label: "Payment Type",
          hintText: "No payment type found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _statusDropdown() {
    return DropDownInputField<String>(
      value: selectedStatus,
      label: "Status",
      hintText: "Select status",
      items: _statusOptions.map<DropdownMenuItem<String>>((status) {
        return DropdownMenuItem<String>(
          value: status,
          child: Text(status),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedStatus = value;
        });
      },
    );
  }

  Widget _userDropdown() {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedUserId,
            label: "Assigned User",
            hintText: "Select user",
            items: state.users.map<DropdownMenuItem<String>>((user) {
              return DropdownMenuItem<String>(
                value: user.userId,
                child: Text("${user.firstName} ${user.lastName}"),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedUserId = value;
              });
            },
          );
        }

        return DropDownInputField<String>(
          value: selectedUserId,
          label: "Created By",
          hintText: "No user found",
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _summaryCards(ExpenseReportModel report) {
    return Column(
      children: [
        // Basic stats
        InfoCard(
          icon: Icons.receipt_long_outlined,
          title: "Total Expenses",
          value: report.totalExpenses.toString(),
        ),
        const SizedBox(height: 12),

        InfoCard(
          icon: Icons.attach_money_outlined,
          title: "Total Amount",
          value: _money(report.totalAmount),
        ),
        const SizedBox(height: 12),

        // Statistical info
        InfoCard(
          icon: Icons.trending_up_outlined,
          title: "Average Expense",
          value: _money(report.averageExpense),
        ),
        const SizedBox(height: 12),

        InfoCard(
          icon: Icons.arrow_upward_outlined,
          title: "Highest Expense",
          value: _money(report.highestExpense),
        ),
        const SizedBox(height: 12),

        InfoCard(
          icon: Icons.arrow_downward_outlined,
          title: "Lowest Expense",
          value: _money(report.lowestExpense),
        ),
        const SizedBox(height: 12),

        // Status breakdown with colors
        InfoCard(
          icon: Icons.check_circle_outlined,
          title: "Paid Amount",
          value: _money(report.paidAmount),
        ),
        const SizedBox(height: 12),

        InfoCard(
          icon: Icons.pending_outlined,
          title: "Unpaid Amount",
          value: _money(report.unpaidAmount),
        ),
        const SizedBox(height: 12),

        InfoCard(
          icon: Icons.warning_amber_outlined,
          title: "Due Amount",
          value: _money(report.dueAmount),
        ),
      ],
    );
  }

  Widget _expenseCard(ExpenseReportItem item) {
    Color statusColor;
    switch (item.status) {
      case 'PAID':
        statusColor = Colors.green;
        break;
      case 'UNPAID':
        statusColor = Colors.orange;
        break;
      case 'DUE':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return ReportItemCard(
      icon: Icons.money_off_outlined,
      title: item.name,
      subtitle: "Category: ${item.categoryName}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.event_outlined,
          title: "Expense Date",
          value: item.createdDate,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.category_outlined,
          title: "Category",
          value: item.categoryName,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.payment_outlined,
          title: "Payment Type",
          value: item.paymentTypeName,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.info_outline,
          title: "Status",
          value: item.status,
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
          icon: Icons.person_outline,
          title: "Created By",
          value: item.userName,
        ),
        if (item.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          ReportDetailRow(
            icon: Icons.description_outlined,
            title: "Description",
            value: item.description,
          ),
        ],
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: "Amount",
          value: _money(item.amount),
        ),
      ],
    );
  }
}