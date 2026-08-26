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
    return GlobalScaffold(
      title: AppLocalizations.of(context).profitLossReport,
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
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header – Net Profit highlight
                  ReportHeaderCard(
                    icon: Icons.show_chart_outlined,
                    title: AppLocalizations.of(context).netProfit2,
                    value: _money(report.netProfit),
                    subtitle: "${_percentage(report.netProfitMargin)} margin",
                  ),
                  const SizedBox(height: 28),

                  // Filters
                  ReportSectionTitle(title: AppLocalizations.of(context).filterReports),
                  const SizedBox(height: 12),
                  _filterCard(),
                  const SizedBox(height: 28),

                  // P&L Statement
                  ReportSectionTitle(title: AppLocalizations.of(context).financialSummary),
                  const SizedBox(height: 16),
                  _plStatement(report),
                  const SizedBox(height: 28),

                  // Other Income (Deposits – informational)
                  if (report.totalDeposits > 0) ...[
                    ReportSectionTitle(title: AppLocalizations.of(context).otherIncome),
                    const SizedBox(height: 12),
                    _otherIncomeCard(report),
                    const SizedBox(height: 28),
                  ],

                  // Expense Breakdown
                  if (report.expenseBreakdown.isNotEmpty) ...[
                    ReportSectionTitle(title: AppLocalizations.of(context).expenseBreakdown),
                    const SizedBox(height: 12),
                    _breakdownCard(report.expenseBreakdown, isExpense: true),
                    const SizedBox(height: 28),
                  ],

                  // Deposit Breakdown
                  if (report.depositBreakdown.isNotEmpty) ...[
                    ReportSectionTitle(title: AppLocalizations.of(context).depositBreakdown),
                    const SizedBox(height: 12),
                    _breakdownCard(report.depositBreakdown, isExpense: false),
                    const SizedBox(height: 28),
                  ],
                ],
              ),
            );
          }

          return Center(child: Text(AppLocalizations.of(context).noProfitLossReportAvailable));
        },
      ),
    );
  }

  // ── P&L Statement ─────────────────────────────────────────────────────────
  Widget _plStatement(ProfitLossReportModel report) {
    return _statementCard(
      children: [
        // Revenue
        _sectionHeader('Revenue', Icons.attach_money_outlined, Colors.green.shade700),
        _statRow('Gross Revenue', _money(report.grossRevenue),
            sub: '${report.totalSalesCount} sales'),
        if (report.totalSaleReturns > 0)
          _statRow('Less: Sale Returns', '- ${_money(report.totalSaleReturns)}',
              sub: '${report.totalSaleReturnsCount} returns', valueColor: Colors.red),
        _statRow('Net Revenue', _money(report.totalRevenue),
            bold: true, topBorder: true),
        const SizedBox(height: 16),

        // COGS
        _sectionHeader('Cost of Goods Sold', Icons.shopping_cart_outlined, Colors.orange.shade700),
        _statRow('Gross COGS', _money(report.totalCogs + report.totalPurchaseReturns)),
        if (report.totalPurchaseReturns > 0)
          _statRow('Less: Purchase Returns', '- ${_money(report.totalPurchaseReturns)}',
              valueColor: Colors.green),
        _statRow('Net COGS', _money(report.totalCogs),
            bold: true, topBorder: true),
        const SizedBox(height: 16),

        // Gross Profit
        _profitRow(
          label: 'Gross Profit',
          value: _money(report.grossProfit),
          margin: _percentage(report.grossProfitMargin),
          isPositive: report.grossProfit >= 0,
        ),
        const SizedBox(height: 16),

        // Operating Expenses
        _sectionHeader('Operating Expenses', Icons.money_off_outlined, Colors.red.shade700),
        _statRow('Total Expenses', _money(report.totalExpenses),
            sub: '${report.totalExpensesCount} transactions', valueColor: Colors.red),
        const SizedBox(height: 16),

        // Operating Profit
        _profitRow(
          label: 'Operating Profit',
          value: _money(report.operatingProfit),
          margin: _percentage(report.operatingProfitMargin),
          isPositive: report.operatingProfit >= 0,
        ),
        const SizedBox(height: 16),

        // Net Profit (highlighted)
        _profitRow(
          label: 'Net Profit',
          value: _money(report.netProfit),
          margin: _percentage(report.netProfitMargin),
          isPositive: report.netProfit >= 0,
          isHighlighted: true,
        ),
      ],
    );
  }

  // ── Other Income card (Deposits) ───────────────────────────────────────────
  Widget _otherIncomeCard(ProfitLossReportModel report) {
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
            Text('Deposits (Other Income)',
              style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blue.shade700, fontSize: 13)),
            const Spacer(),
            Text(_money(report.totalDeposits),
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade700, fontSize: 14)),
          ]),
          const SizedBox(height: 4),
          Text(
            'Note: Deposits (capital injections, loans) are shown separately. '
            'They are financing items and are NOT included in Net Profit.',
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
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.borderColor),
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
          ? BoxDecoration(border: Border(top: BorderSide(color: color.borderColor)))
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
                  Text(sub, style: TextStyle(fontSize: 11, color: color.textSecondaryColor)),
              ],
            ),
          ),
          Text(value, style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
            color: valueColor ?? textMain,
          )),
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
            : color.backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHighlighted
              ? (isPositive ? Colors.green.shade300 : Colors.red.shade300)
              : color.borderColor,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isHighlighted ? 15 : 13,
                color: profitColor,
              )),
              Text(margin, style: TextStyle(fontSize: 11, color: profitColor)),
            ],
          ),
        ],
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
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.3)),
      ),
      child: Column(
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
          const SizedBox(height: 16),
          TextInputField(
            controller: startDateController,
            label: AppLocalizations.of(context).startDate,
            hintText: AppLocalizations.of(context).yyyyMmDd,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(startDateController),
          ),
          const SizedBox(height: 12),
          TextInputField(
            controller: endDateController,
            label: AppLocalizations.of(context).endDate,
            hintText: AppLocalizations.of(context).yyyyMmDd,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
            onSuffixPressed: () => _pickDate(endDateController),
          ),
          const SizedBox(height: 12),
          _outletDropdown(),
          const SizedBox(height: 12),
          _warehouseDropdown(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: SecondaryButton(text: "Clear", icon: Icons.clear_outlined, onPressed: _clearFilters)),
              const SizedBox(width: 12),
              Expanded(child: PrimaryButton(text: "Apply", icon: Icons.filter_alt_outlined, onPressed: _loadReport)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _outletDropdown() {
    return BlocBuilder<OutletBloc, OutletState>(
      builder: (context, state) {
        if (state is OutletLoading) return const CustomCircularIndicator(size: 24);
        if (state is OutletLoaded) {
          return DropDownInputField<int>(
            value: selectedOutletId,
            label: AppLocalizations.of(context).outlet,
            hintText: AppLocalizations.of(context).selectOutlet,
            items: state.outlets.map((o) => DropdownMenuItem<int>(
              value: int.parse(o.id.toString()), child: Text(o.name))).toList(),
            onChanged: (v) => setState(() => selectedOutletId = v),
          );
        }
        return DropDownInputField<int>(value: selectedOutletId,
          label: AppLocalizations.of(context).outlet,
          hintText: AppLocalizations.of(context).noOutletFound,
          items: const [], onChanged: (_) {}, enabled: false);
      },
    );
  }

  Widget _warehouseDropdown() {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) return const CustomCircularIndicator(size: 24);
        if (state is WarehouseLoaded) {
          return DropDownInputField<int>(
            value: selectedWarehouseId,
            label: AppLocalizations.of(context).warehouse,
            hintText: AppLocalizations.of(context).selectWarehouse2,
            items: state.warehouses.map((w) => DropdownMenuItem<int>(
              value: int.parse(w.id), child: Text(w.name))).toList(),
            onChanged: (v) => setState(() => selectedWarehouseId = v),
          );
        }
        return DropDownInputField<int>(value: selectedWarehouseId,
          label: AppLocalizations.of(context).warehouse,
          hintText: AppLocalizations.of(context).noWarehouseFound,
          items: const [], onChanged: (_) {}, enabled: false);
      },
    );
  }


  Widget _breakdownCard(dynamic breakdown, {required bool isExpense}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.2)),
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
              Text(item.categoryName, style: AppText.BodyText()),
              Text("${item.count} transaction${item.count != 1 ? 's' : ''}",
                style: AppText.BodyText()),
            ],
          ),
        ),
        Text(_money(item.totalAmount.toDouble()), style: AppText.BodyText()),
      ],
    );
  }
}
