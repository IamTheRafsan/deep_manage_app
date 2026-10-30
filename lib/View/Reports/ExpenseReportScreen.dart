import 'package:deep_manage_app/l10n/app_localizations.dart';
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
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/ExpenseReport/ExpenseReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../../Utility/DateRangePresets.dart';
import 'Widgets/ReportPeriodPresets.dart';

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
  PresetType selectedPreset = PresetType.custom;

  bool _showAdvancedFilters = false;

  final List<String> _statusOptions = ['PAID', 'UNPAID', 'DUE'];

  int get _activeFiltersCount {
    int count = 0;
    if (selectedOutletId != null) count++;
    if (selectedWarehouseId != null) count++;
    if (selectedCategoryId != null) count++;
    if (selectedPaymentTypeId != null) count++;
    if (selectedStatus != null) count++;
    if (selectedUserId != null) count++;
    return count;
  }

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
          LoadExpenseReportByDate(startDate: startDate, endDate: endDate),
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
      selectedPreset = PresetType.custom;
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
    setState(() {
      selectedPreset = PresetType.custom;
    });
  }

  String _getStatusLabel(String status, AppLocalizations l10n) {
    switch (status) {
      case 'PAID':
        return l10n.statusPaid;
      case 'UNPAID':
        return l10n.statusUnpaid;
      case 'DUE':
        return l10n.statusDue;
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PAID':
        return const Color(0xFF16A34A);
      case 'UNPAID':
        return const Color(0xFFEA580C);
      case 'DUE':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    return GlobalScaffold(
      title: l10n.expenseReports,
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<ExpenseReportBloc, ExpenseReportState>(
        builder: (context, state) {
          if (state is ExpenseReportLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is ExpenseReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is ExpenseReportLoaded) {
            final report = state.report;
            final subtitleText = isBn
                ? "${report.totalExpenses}টি খরচ"
                : "${report.totalExpenses} expenses";

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReportHeaderCard(
                    icon: Icons.money_off_outlined,
                    title: l10n.totalExpenseAmount,
                    value: _money(report.totalAmount),
                    subtitle: subtitleText,
                  ),

                  const SizedBox(height: 20),

                  ReportSectionTitle(title: l10n.filterReports),
                  const SizedBox(height: 10),
                  _filterSection(l10n),

                  const SizedBox(height: 24),

                  ReportSectionTitle(title: l10n.expenseSummary),
                  const SizedBox(height: 12),
                  _summaryCards(report, l10n, isBn),

                  const SizedBox(height: 24),

                  ReportSectionTitle(title: l10n.expenses),
                  const SizedBox(height: 12),

                  if (report.expenses.isEmpty)
                    InfoCard(
                      icon: Icons.money_off_outlined,
                      title: l10n.expenses,
                      value: l10n.noExpensesFound,
                    )
                  else
                    Column(
                      children: report.expenses
                          .map((expense) => _expenseCard(expense, l10n))
                          .toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return Center(
            child: Text(
              l10n.noExpenseReportAvailable,
              style: AppText.BodyText(),
            ),
          );
        },
      ),
    );
  }

  Widget _filterSection(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportPeriodPresets(
            selectedPreset: selectedPreset,
            onPresetSelected: (preset, range) {
              setState(() {
                selectedPreset = preset;
              });
              if (range != null) {
                startDateController.text =
                    "${range.start.year.toString().padLeft(4, '0')}-${range.start.month.toString().padLeft(2, '0')}-${range.start.day.toString().padLeft(2, '0')}";
                endDateController.text =
                    "${range.end.year.toString().padLeft(4, '0')}-${range.end.month.toString().padLeft(2, '0')}-${range.end.day.toString().padLeft(2, '0')}";
                _loadReport();
              }
            },
          ),
          const SizedBox(height: 14),

          // Date inputs side-by-side
          Row(
            children: [
              Expanded(
                child: TextInputField(
                  controller: startDateController,
                  label: l10n.startDate,
                  hintText: l10n.yyyyMmDd,
                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                  onSuffixPressed: () => _pickDate(startDateController),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextInputField(
                  controller: endDateController,
                  label: l10n.endDate,
                  hintText: l10n.yyyyMmDd,
                  suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                  onSuffixPressed: () => _pickDate(endDateController),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Advanced filters collapsible toggle
          InkWell(
            onTap: () {
              setState(() {
                _showAdvancedFilters = !_showAdvancedFilters;
              });
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration: BoxDecoration(
                color: color.primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _showAdvancedFilters ? Icons.expand_less : Icons.tune,
                    size: 18,
                    color: color.primaryColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _showAdvancedFilters ? l10n.hideFilters : l10n.moreFilters,
                    style: AppText.BodyText().copyWith(
                      color: color.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (!_showAdvancedFilters && _activeFiltersCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$_activeFiltersCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (_showAdvancedFilters) ...[
            const SizedBox(height: 14),
            _outletDropdown(l10n),
            const SizedBox(height: 12),
            _warehouseDropdown(l10n),
            const SizedBox(height: 12),
            _categoryDropdown(l10n),
            const SizedBox(height: 12),
            _paymentTypeDropdown(l10n),
            const SizedBox(height: 12),
            _statusDropdown(l10n),
            const SizedBox(height: 12),
            _userDropdown(l10n),
          ],

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  text: l10n.clear,
                  icon: Icons.clear_outlined,
                  onPressed: _clearFilters,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  text: l10n.apply,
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

  Widget _outletDropdown(AppLocalizations l10n) {
    return BlocBuilder<OutletBloc, OutletState>(
      builder: (context, state) {
        if (state is OutletLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is OutletLoaded) {
          return DropDownInputField<int>(
            value: selectedOutletId,
            label: l10n.outlet,
            hintText: l10n.selectOutlet,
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
          label: l10n.outlet,
          hintText: l10n.noOutletFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _warehouseDropdown(AppLocalizations l10n) {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is WarehouseLoaded) {
          return DropDownInputField<int>(
            value: selectedWarehouseId,
            label: l10n.warehouse,
            hintText: l10n.selectWarehouse2,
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
          label: l10n.warehouse,
          hintText: l10n.noWarehouseFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _categoryDropdown(AppLocalizations l10n) {
    return BlocBuilder<ExpenseCategoryBloc, ExpenseCategoryState>(
      builder: (context, state) {
        if (state is ExpenseCategoryLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is ExpenseCategoryLoaded) {
          return DropDownInputField<int>(
            value: selectedCategoryId,
            label: l10n.category,
            hintText: l10n.selectCategory2,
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
          label: l10n.category,
          hintText: l10n.noCategoryFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _paymentTypeDropdown(AppLocalizations l10n) {
    return BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
      builder: (context, state) {
        if (state is PaymentTypeLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is PaymentTypeLoaded) {
          return DropDownInputField<int>(
            value: selectedPaymentTypeId,
            label: l10n.paymentType,
            hintText: l10n.selectPaymentType,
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
          label: l10n.paymentType,
          hintText: l10n.noPaymentTypeFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _statusDropdown(AppLocalizations l10n) {
    return DropDownInputField<String>(
      value: selectedStatus,
      label: l10n.status,
      hintText: l10n.selectStatus,
      items: _statusOptions.map<DropdownMenuItem<String>>((status) {
        return DropdownMenuItem<String>(
          value: status,
          child: Text(_getStatusLabel(status, l10n)),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedStatus = value;
        });
      },
    );
  }

  Widget _userDropdown(AppLocalizations l10n) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedUserId,
            label: l10n.assignedUser,
            hintText: l10n.selectUser,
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
          label: l10n.createdBy,
          hintText: l10n.noUserFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _summaryCards(ExpenseReportModel report, AppLocalizations l10n, bool isBn) {
    return Column(
      children: [
        // 2x2 Core Metric Grid
        Row(
          children: [
            Expanded(
              child: _metricCard(
                icon: Icons.receipt_long_outlined,
                iconColor: const Color(0xFF2563EB),
                title: l10n.totalExpenses,
                value: isBn ? "${report.totalExpenses}টি" : report.totalExpenses.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                icon: Icons.attach_money_outlined,
                iconColor: const Color(0xFF0D9488),
                title: l10n.totalAmount,
                value: _money(report.totalAmount),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                icon: Icons.arrow_upward_outlined,
                iconColor: const Color(0xFF9333EA),
                title: l10n.highestExpense,
                value: _money(report.highestExpense),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                icon: Icons.arrow_downward_outlined,
                iconColor: const Color(0xFF6366F1),
                title: l10n.lowestExpense,
                value: _money(report.lowestExpense),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Average Expense Highlight Bar
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color.cardBackgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.primaryColor.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.trending_up_outlined, size: 20, color: color.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    l10n.averageExpense,
                    style: AppText.BodyText().copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Text(
                _money(report.averageExpense),
                style: AppText.BodyText().copyWith(
                  fontWeight: FontWeight.bold,
                  color: color.primaryColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3-Column Status Breakdown Pill
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _columnMetric(
                  label: l10n.paidAmount,
                  value: _money(report.paidAmount),
                  color: const Color(0xFF16A34A),
                ),
              ),
              Container(width: 1, height: 26, color: Colors.grey.withValues(alpha: 0.2)),
              Expanded(
                child: _columnMetric(
                  label: l10n.unpaidAmount,
                  value: _money(report.unpaidAmount),
                  color: const Color(0xFFEA580C),
                ),
              ),
              Container(width: 1, height: 26, color: Colors.grey.withValues(alpha: 0.2)),
              Expanded(
                child: _columnMetric(
                  label: l10n.dueAmount,
                  value: _money(report.dueAmount),
                  color: const Color(0xFFDC2626),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _metricCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppText.SubHeadingText().copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _expenseCard(ExpenseReportItem item, AppLocalizations l10n) {
    final statusColor = _getStatusColor(item.status);
    final statusLabel = _getStatusLabel(item.status, l10n);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Name & Amount + Status badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.money_off_outlined, color: color.primaryColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: AppText.SubHeadingText().copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${l10n.category}: ${item.categoryName}",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _money(item.amount),
                      style: AppText.SubHeadingText().copyWith(
                        fontWeight: FontWeight.bold,
                        color: color.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Divider(height: 16, thickness: 0.6),

          // Metadata Chips Wrap (constrained and ellipsis-safe)
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _infoChip(Icons.event_outlined, item.createdDate),
              if (item.outletName != 'N/A')
                _infoChip(Icons.store_outlined, item.outletName),
              if (item.warehouseName != 'N/A')
                _infoChip(Icons.warehouse_outlined, item.warehouseName),
              if (item.paymentTypeName != 'N/A')
                _infoChip(Icons.payment_outlined, item.paymentTypeName),
              if (item.userName != 'Unassigned')
                _infoChip(Icons.person_outline, item.userName),
            ],
          ),

          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                item.description,
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _columnMetric({
    required String label,
    required String value,
    Color? color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
