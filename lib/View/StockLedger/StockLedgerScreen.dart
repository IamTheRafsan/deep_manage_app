// lib/View/StockLedger/StockLedgerScreen.dart
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletBloc.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletEvent.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletState.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseEvent.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseState.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/SecondaryButton.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockLedger/StockLedgerBloc.dart';
import '../../Bloc/StockLedger/StockLedgerEvent.dart';
import '../../Bloc/StockLedger/StockLedgerState.dart';
import '../../Model/StockLedger/StockLedgerModel.dart';
import '../../Utility/DateRangePresets.dart';
import '../Reports/Widgets/ReportPeriodPresets.dart';

class StockLedgerScreen extends StatefulWidget {
  const StockLedgerScreen({super.key});

  @override
  State<StockLedgerScreen> createState() => _StockLedgerScreenState();
}

class _StockLedgerScreenState extends State<StockLedgerScreen> {
  final TextEditingController _fromDateController = TextEditingController();
  final TextEditingController _toDateController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  PresetType selectedPreset = PresetType.thisMonth;
  int? selectedWarehouseId;
  int? selectedOutletId;

  int _currentPage = 0;
  final int _pageSize = 20;
  bool _showAdvancedFilters = false;
  bool _isTableView = false;

  @override
  void initState() {
    super.initState();
    _loadLedger();

    context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
  }

  @override
  void dispose() {
    _fromDateController.dispose();
    _toDateController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _loadLedger() {
    context.read<StockLedgerBloc>().add(
      LoadStockLedger(
        fromDate: _fromDateController.text.isNotEmpty
            ? _fromDateController.text
            : null,
        toDate:
            _toDateController.text.isNotEmpty ? _toDateController.text : null,
        warehouseId: selectedWarehouseId,
        outletId: selectedOutletId,
        sourceReference: _referenceController.text.isNotEmpty
            ? _referenceController.text
            : null,
        page: _currentPage,
        size: _pageSize,
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      _fromDateController.clear();
      _toDateController.clear();
      selectedPreset = PresetType.custom;
      selectedWarehouseId = null;
      selectedOutletId = null;
      _referenceController.clear();
      _currentPage = 0;
    });
    _loadLedger();
  }

  int get _activeSecondaryFiltersCount {
    int count = 0;
    if (selectedWarehouseId != null) count++;
    if (selectedOutletId != null) count++;
    if (_referenceController.text.isNotEmpty) count++;
    return count;
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        controller.text =
            "${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
        selectedPreset = PresetType.custom;
      });
      _currentPage = 0;
      _loadLedger();
    }
  }

  String _formatQty(double? value) {
    if (value == null) return "0.00";
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2);
  }

  Color _transactionColor(String? type) {
    if (type == null) return color.textMuted;
    final upper = type.toUpperCase();
    if (upper.contains("PURCHASE") ||
        upper.contains("IN") ||
        upper.contains("POSITIVE")) {
      return const Color(0xFF10B981);
    }
    if (upper.contains("SALE") ||
        upper.contains("OUT") ||
        upper.contains("NEGATIVE") ||
        upper.contains("WASTAGE")) {
      return const Color(0xFFEF4444);
    }
    if (upper.contains("RETURN")) {
      return const Color(0xFFF59E0B);
    }
    return const Color(0xFF2563EB);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    return GlobalScaffold(
      title: l10n.stockLedgerReport,
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocConsumer<StockLedgerBloc, StockLedgerState>(
        listener: (context, state) {
          if (state is StockLedgerError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final entries =
              state is StockLedgerLoaded ? state.ledgerEntries : <StockLedgerModel>[];
          final totalPages = state is StockLedgerLoaded ? state.totalPages : 1;
          final totalElements =
              state is StockLedgerLoaded ? state.totalElements : entries.length;

          final totalIn = entries.fold<double>(
              0.0, (sum, e) => sum + (e.quantityIn ?? 0.0));
          final totalOut = entries.fold<double>(
              0.0, (sum, e) => sum + (e.quantityOut ?? 0.0));
          final netMovement = totalIn - totalOut;

          final headerSubtitle = isBn
              ? "$totalElementsটি খতিয়ান এন্ট্রি"
              : "$totalElements ${l10n.items}";

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReportHeaderCard(
                  icon: Icons.menu_book_outlined,
                  title: l10n.stockLedgerReport,
                  value: headerSubtitle,
                  subtitle: l10n.stockLedger,
                ),

                const SizedBox(height: 20),

                ReportSectionTitle(title: l10n.filterReports),
                const SizedBox(height: 10),
                _buildFilterCard(l10n),

                if (state is StockLedgerLoading) ...[
                  const SizedBox(height: 40),
                  const Center(child: CustomCircularIndicator()),
                  const SizedBox(height: 40),
                ] else if (entries.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  ReportSectionTitle(title: l10n.summary),
                  const SizedBox(height: 12),

                  // 3-Card KPI Row
                  Row(
                    children: [
                      Expanded(
                        child: _kpiCard(
                          icon: Icons.arrow_downward_outlined,
                          iconColor: const Color(0xFF10B981),
                          title: l10n.totalIn,
                          value: _formatQty(totalIn),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _kpiCard(
                          icon: Icons.arrow_upward_outlined,
                          iconColor: const Color(0xFFEF4444),
                          title: l10n.totalOut,
                          value: _formatQty(totalOut),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _kpiCard(
                          icon: Icons.compare_arrows_outlined,
                          iconColor: netMovement >= 0
                              ? const Color(0xFF0D9488)
                              : const Color(0xFFEF4444),
                          title: l10n.netMovement,
                          value: _formatQty(netMovement),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Section Header with View Mode Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ReportSectionTitle(title: l10n.stockLedger),
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isTableView = !_isTableView;
                          });
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: color.primaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: color.primaryColor.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isTableView
                                    ? Icons.view_agenda_outlined
                                    : Icons.table_chart_outlined,
                                size: 15,
                                color: color.primaryColor,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _isTableView ? l10n.cardView : l10n.tableView,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: color.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_isTableView)
                    _buildTableView(entries, l10n)
                  else
                    Column(
                      children: entries
                          .map((e) => _buildEntryCard(e, l10n, isBn))
                          .toList(),
                    ),

                  if (totalPages > 1) ...[
                    const SizedBox(height: 16),
                    _buildPagination(totalPages, isBn),
                  ],
                ] else ...[
                  const SizedBox(height: 24),
                  InfoCard(
                    icon: Icons.info_outline,
                    title: l10n.stockLedger,
                    value: l10n.noStockLedgerEntriesFound,
                  ),
                ],

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 11, color: color.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: iconColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard(AppLocalizations l10n) {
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
          // Period Presets
          ReportPeriodPresets(
            selectedPreset: selectedPreset,
            onPresetSelected: (preset, range) {
              setState(() {
                selectedPreset = preset;
              });
              if (range != null) {
                _fromDateController.text =
                    "${range.start.year.toString().padLeft(4, '0')}-${range.start.month.toString().padLeft(2, '0')}-${range.start.day.toString().padLeft(2, '0')}";
                _toDateController.text =
                    "${range.end.year.toString().padLeft(4, '0')}-${range.end.month.toString().padLeft(2, '0')}-${range.end.day.toString().padLeft(2, '0')}";
                _currentPage = 0;
                _loadLedger();
              }
            },
          ),
          const SizedBox(height: 14),

          // Date inputs side-by-side
          Row(
            children: [
              Expanded(
                child: TextInputField(
                  controller: _fromDateController,
                  label: l10n.startDate,
                  hintText: l10n.yyyyMmDd,
                  suffixIcon:
                      const Icon(Icons.calendar_today_outlined, size: 18),
                  onSuffixPressed: () => _pickDate(_fromDateController),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextInputField(
                  controller: _toDateController,
                  label: l10n.endDate,
                  hintText: l10n.yyyyMmDd,
                  suffixIcon:
                      const Icon(Icons.calendar_today_outlined, size: 18),
                  onSuffixPressed: () => _pickDate(_toDateController),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Collapsible Advanced Filter Toggle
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
                  if (!_showAdvancedFilters &&
                      _activeSecondaryFiltersCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.primaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$_activeSecondaryFiltersCount',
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
            const SizedBox(height: 12),
            _buildWarehouseDropdown(l10n),
            const SizedBox(height: 12),
            _buildOutletDropdown(l10n),
            const SizedBox(height: 12),
            TextInputField(
              controller: _referenceController,
              label: l10n.reference,
              hintText: l10n.reference,
              prefixIcon: const Icon(Icons.tag_outlined, size: 18),
            ),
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
                  onPressed: () {
                    _currentPage = 0;
                    _loadLedger();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWarehouseDropdown(AppLocalizations l10n) {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is WarehouseLoaded) {
          return DropDownInputField<int>(
            value: selectedWarehouseId,
            label: l10n.warehouse,
            hintText: l10n.allWarehouses,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.allWarehouses),
              ),
              ...state.warehouses
                  .where((w) => !w.deleted)
                  .map(
                    (warehouse) => DropdownMenuItem<int>(
                      value: int.parse(warehouse.id),
                      child: Text(warehouse.name),
                    ),
                  ),
            ],
            onChanged: (value) {
              setState(() => selectedWarehouseId = value);
            },
          );
        }
        return DropDownInputField<int>(
          value: selectedWarehouseId,
          label: l10n.warehouse,
          hintText: l10n.noWarehousesFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _buildOutletDropdown(AppLocalizations l10n) {
    return BlocBuilder<OutletBloc, OutletState>(
      builder: (context, state) {
        if (state is OutletLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is OutletLoaded) {
          return DropDownInputField<int>(
            value: selectedOutletId,
            label: l10n.outlet,
            hintText: l10n.allOutlets,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.allOutlets),
              ),
              ...state.outlets
                  .where((o) => !o.deleted)
                  .map(
                    (outlet) => DropdownMenuItem<int>(
                      value: int.parse(outlet.id.toString()),
                      child: Text(outlet.name),
                    ),
                  ),
            ],
            onChanged: (value) {
              setState(() => selectedOutletId = value);
            },
          );
        }
        return DropDownInputField<int>(
          value: selectedOutletId,
          label: l10n.outlet,
          hintText: l10n.noOutletsFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _buildEntryCard(
    StockLedgerModel e,
    AppLocalizations l10n,
    bool isBn,
  ) {
    final typeColor = _transactionColor(e.transactionType);
    final locationName = e.warehouseName ?? e.outletName;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Transaction Type Badge & Date/Time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: typeColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    e.transactionType?.replaceAll('_', ' ') ?? '-',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: typeColor,
                    ),
                  ),
                ),
                Text(
                  "${e.transactionDate ?? ''}${e.transactionTime != null ? ' ${e.transactionTime}' : ''}",
                  style: const TextStyle(
                    fontSize: 11,
                    color: color.textMuted,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Product Name & Code
            Text(
              e.productName ?? '-',
              style: AppText.BodyText().copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (e.productCode != null && e.productCode!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                e.productCode!,
                style: const TextStyle(
                  fontSize: 11,
                  color: color.textMuted,
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Location & Reference Chips
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (locationName != null && locationName.isNotEmpty)
                  _infoChip(
                    Icons.store_outlined,
                    locationName,
                  ),
                if (e.reference != null && e.reference!.isNotEmpty)
                  _infoChip(
                    Icons.tag_outlined,
                    "#${e.reference}",
                  ),
                if (e.sourceReference != null && e.sourceReference!.isNotEmpty)
                  _infoChip(
                    Icons.link_outlined,
                    e.sourceReference!,
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Metrics Bar: Qty In, Qty Out, Balance
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  // Qty In
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.qtyIn,
                          style: const TextStyle(
                            fontSize: 10,
                            color: color.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            (e.quantityIn != null && e.quantityIn! > 0)
                                ? "+${_formatQty(e.quantityIn)}"
                                : _formatQty(e.quantityIn),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 26,
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
                  const SizedBox(width: 8),
                  // Qty Out
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.qtyOut,
                          style: const TextStyle(
                            fontSize: 10,
                            color: color.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            (e.quantityOut != null && e.quantityOut! > 0)
                                ? "-${_formatQty(e.quantityOut)}"
                                : _formatQty(e.quantityOut),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 26,
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
                  const SizedBox(width: 8),
                  // Balance
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.balance,
                          style: const TextStyle(
                            fontSize: 10,
                            color: color.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _formatQty(e.balanceAfter),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: color.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (e.reason != null && e.reason!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                e.reason!,
                style: const TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: color.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color.textMuted),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color.textDark,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableView(List<StockLedgerModel> entries, AppLocalizations l10n) {
    return Container(
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(
              color.primaryColor.withValues(alpha: 0.08),
            ),
            columns: [
              DataColumn(
                label: Text(
                  l10n.date,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.reference,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.type,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.product,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.location,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.qtyIn,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.qtyOut,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              DataColumn(
                label: Text(
                  l10n.balance,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
            rows: entries.map((e) {
              return DataRow(
                cells: [
                  DataCell(Text(e.transactionDate ?? '-')),
                  DataCell(Text(e.reference ?? '-')),
                  DataCell(
                    Text(
                      e.transactionType?.replaceAll('_', ' ') ?? '-',
                      style: TextStyle(
                        color: _transactionColor(e.transactionType),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(Text(e.productName ?? '-')),
                  DataCell(Text(e.warehouseName ?? e.outletName ?? '-')),
                  DataCell(
                    Text(
                      _formatQty(e.quantityIn),
                      style: const TextStyle(
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      _formatQty(e.quantityOut),
                      style: const TextStyle(
                        color: Color(0xFFEF4444),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  DataCell(
                    Text(
                      _formatQty(e.balanceAfter),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildPagination(int totalPages, bool isBn) {
    final pageText = isBn
        ? "পৃষ্ঠা ${_currentPage + 1} / $totalPages"
        : "Page ${_currentPage + 1} of $totalPages";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            color: color.primaryColor,
            onPressed: _currentPage > 0
                ? () {
                    setState(() => _currentPage--);
                    _loadLedger();
                  }
                : null,
          ),
          Text(
            pageText,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            color: color.primaryColor,
            onPressed: _currentPage < totalPages - 1
                ? () {
                    setState(() => _currentPage++);
                    _loadLedger();
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
