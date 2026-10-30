import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/ProfitLossReport/ProfitLossReportBloc.dart';
import 'package:deep_manage_app/Bloc/ProfitLossReport/ProfitLossReportEvent.dart';
import 'package:deep_manage_app/Bloc/ProfitLossReport/ProfitLossReportState.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletBloc.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletEvent.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletState.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseEvent.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseState.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/SecondaryButton.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Model/ProfitLossReport/ProfitLossReportModel.dart';
import '../../../Utility/DateRangePresets.dart';
import 'Widgets/ReportPeriodPresets.dart';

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
  PresetType selectedPreset = PresetType.custom;

  bool _showAdvancedFilters = false;

  int get _activeFiltersCount {
    int count = 0;
    if (selectedOutletId != null) count++;
    if (selectedWarehouseId != null) count++;
    return count;
  }

  @override
  void initState() {
    super.initState();
    context.read<ProfitLossReportBloc>().add(const LoadProfitLossReport());
    context.read<OutletBloc>().add(LoadOutlet());
    context.read<WarehouseBloc>().add(LoadWarehouse());
  }

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  String _money(double value) => "৳ ${value.toStringAsFixed(2)}";
  String _percentage(double value) => "${value.toStringAsFixed(2)}%";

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
      ),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();
    setState(() {
      selectedOutletId = null;
      selectedWarehouseId = null;
      selectedPreset = PresetType.custom;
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
    setState(() {
      selectedPreset = PresetType.custom;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    return GlobalScaffold(
      title: l10n.profitLossReport,
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<ProfitLossReportBloc, ProfitLossReportState>(
        builder: (context, state) {
          if (state is ProfitLossReportLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is ProfitLossReportError) {
            return Center(child: Text(state.message, style: AppText.BodyText()));
          }

          if (state is ProfitLossReportLoaded) {
            final report = state.report;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header – Net Profit highlight
                  ReportHeaderCard(
                    icon: Icons.show_chart_outlined,
                    title: l10n.netProfit2,
                    value: _money(report.netProfit),
                    subtitle: "${_percentage(report.netProfitMargin)} ${l10n.margin}",
                  ),
                  const SizedBox(height: 20),

                  // Filters
                  ReportSectionTitle(title: l10n.filterReports),
                  const SizedBox(height: 10),
                  _filterSection(l10n),
                  const SizedBox(height: 24),

                  // P&L Statement
                  ReportSectionTitle(title: l10n.financialSummary),
                  const SizedBox(height: 12),
                  _plStatement(report, l10n, isBn),
                  const SizedBox(height: 24),

                  // Other Income (Deposits – informational)
                  if (report.totalDeposits > 0) ...[
                    ReportSectionTitle(title: l10n.otherIncome),
                    const SizedBox(height: 12),
                    _otherIncomeCard(report, l10n),
                    const SizedBox(height: 24),
                  ],

                  // Expense Breakdown
                  if (report.expenseBreakdown.isNotEmpty) ...[
                    ReportSectionTitle(title: l10n.expenseBreakdown),
                    const SizedBox(height: 12),
                    _breakdownCard(report.expenseBreakdown, isExpense: true, l10n: l10n, isBn: isBn),
                    const SizedBox(height: 24),
                  ],

                  // Deposit Breakdown
                  if (report.depositBreakdown.isNotEmpty) ...[
                    ReportSectionTitle(title: l10n.depositBreakdown),
                    const SizedBox(height: 12),
                    _breakdownCard(report.depositBreakdown, isExpense: false, l10n: l10n, isBn: isBn),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            );
          }

          return Center(child: Text(l10n.noProfitLossReportAvailable, style: AppText.BodyText()));
        },
      ),
    );
  }

  // ── P&L Statement ─────────────────────────────────────────────────────────
  Widget _plStatement(ProfitLossReportModel report, AppLocalizations l10n, bool isBn) {
    return _statementCard(
      children: [
        // Revenue
        _sectionHeader(l10n.revenue, Icons.attach_money_outlined, Colors.green.shade700),
        _statRow(
          l10n.grossRevenue,
          _money(report.grossRevenue),
          sub: isBn ? "${report.totalSalesCount}টি বিক্রয়" : "${report.totalSalesCount} sales",
        ),
        if (report.totalSaleReturns > 0)
          _statRow(
            l10n.lessSaleReturns,
            "- ${_money(report.totalSaleReturns)}",
            sub: isBn ? "${report.totalSaleReturnsCount}টি ফেরত" : "${report.totalSaleReturnsCount} returns",
            valueColor: Colors.red,
          ),
        _statRow(
          l10n.netRevenue,
          _money(report.totalRevenue),
          bold: true,
          topBorder: true,
        ),
        const SizedBox(height: 16),

        // COGS (cost of goods actually sold)
        _sectionHeader(l10n.costOfGoodsSold, Icons.shopping_cart_outlined, Colors.orange.shade700),
        _statRow(l10n.costOfGoodsSold, _money(report.totalCogs), bold: true),
        const SizedBox(height: 16),

        // Gross Profit
        _profitRow(
          label: l10n.grossProfit,
          value: _money(report.grossProfit),
          margin: "${_percentage(report.grossProfitMargin)} ${l10n.margin}",
          isPositive: report.grossProfit >= 0,
        ),
        const SizedBox(height: 16),

        // Operating Expenses
        _sectionHeader(l10n.operatingExpenses, Icons.money_off_outlined, Colors.red.shade700),
        _statRow(
          l10n.totalExpenses,
          _money(report.totalExpenses),
          sub: isBn ? "${report.totalExpensesCount}টি লেনদেন" : "${report.totalExpensesCount} transactions",
          valueColor: Colors.red,
        ),
        const SizedBox(height: 16),

        // Operating Profit
        _profitRow(
          label: l10n.operatingProfit,
          value: _money(report.operatingProfit),
          margin: "${_percentage(report.operatingProfitMargin)} ${l10n.margin}",
          isPositive: report.operatingProfit >= 0,
        ),
        const SizedBox(height: 16),

        // Net Profit (highlighted)
        _profitRow(
          label: l10n.netProfit2,
          value: _money(report.netProfit),
          margin: "${_percentage(report.netProfitMargin)} ${l10n.margin}",
          isPositive: report.netProfit >= 0,
          isHighlighted: true,
        ),
      ],
    );
  }

  // ── Other Income card (Deposits) ───────────────────────────────────────────
  Widget _otherIncomeCard(ProfitLossReportModel report, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.account_balance_wallet_outlined, color: Colors.blue.shade700, size: 18),
            const SizedBox(width: 8),
            Text(l10n.depositsOtherIncome,
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blue.shade700, fontSize: 13)),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(_money(report.totalDeposits),
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade700, fontSize: 14)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(
            l10n.depositsNote,
            style: TextStyle(fontSize: 11, color: Colors.blue.shade600, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────────────────────

  Widget _statementCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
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
        children: children,
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon, Color iconColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Text(title,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
            color: iconColor, letterSpacing: 0.5)),
      ]),
    );
  }

  Widget _statRow(String label, String value, {
    String? sub, bool bold = false, bool topBorder = false,
    Color? valueColor,
  }) {
    final textMain = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black87;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: topBorder
          ? BoxDecoration(border: Border(top: BorderSide(color: color.primaryColor.withValues(alpha: 0.15))))
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(
                  fontSize: 13,
                  fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
                  color: textMain,
                )),
                if (sub != null)
                  Text(sub, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: TextStyle(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              color: valueColor ?? textMain,
            )),
          ),
        ],
      ),
    );
  }

  Widget _profitRow({
    required String label,
    required String value,
    required String margin,
    required bool isPositive,
    bool isHighlighted = false,
  }) {
    final profitColor = isPositive ? Colors.green.shade700 : Colors.red.shade700;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHighlighted
            ? (isPositive ? Colors.green.shade50 : Colors.red.shade50)
            : color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHighlighted
              ? (isPositive ? Colors.green.shade300 : Colors.red.shade300)
              : color.primaryColor.withValues(alpha: 0.15),
          width: isHighlighted ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            color: profitColor, size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isHighlighted ? 14 : 13,
              color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black87,
            )),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isHighlighted ? 15 : 13,
                  color: profitColor,
                )),
              ),
              Text(margin, style: TextStyle(fontSize: 11, color: profitColor)),
            ],
          ),
        ],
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
              setState(() { selectedPreset = preset; });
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
        if (state is OutletLoading) return const CustomCircularIndicator(size: 24);
        if (state is OutletLoaded) {
          return DropDownInputField<int>(
            value: selectedOutletId,
            label: l10n.outlet,
            hintText: l10n.selectOutlet,
            items: state.outlets.map((o) => DropdownMenuItem<int>(
              value: int.parse(o.id.toString()), child: Text(o.name))).toList(),
            onChanged: (v) => setState(() => selectedOutletId = v),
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
        if (state is WarehouseLoading) return const CustomCircularIndicator(size: 24);
        if (state is WarehouseLoaded) {
          return DropDownInputField<int>(
            value: selectedWarehouseId,
            label: l10n.warehouse,
            hintText: l10n.selectWarehouse2,
            items: state.warehouses.map((w) => DropdownMenuItem<int>(
              value: int.parse(w.id), child: Text(w.name))).toList(),
            onChanged: (v) => setState(() => selectedWarehouseId = v),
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

  Widget _breakdownCard(dynamic breakdown, {required bool isExpense, required AppLocalizations l10n, required bool isBn}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < breakdown.length; i++) ...[
            _breakdownRow(breakdown[i], isExpense: isExpense, l10n: l10n, isBn: isBn),
            if (i < breakdown.length - 1) const Divider(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _breakdownRow(dynamic item, {required bool isExpense, required AppLocalizations l10n, required bool isBn}) {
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
                style: AppText.BodyText().copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                isBn ? "${item.count}টি লেনদেন" : "${item.count} transaction${item.count != 1 ? 's' : ''}",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _money(item.totalAmount.toDouble()),
            style: AppText.BodyText().copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
