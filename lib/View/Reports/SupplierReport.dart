import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportBloc.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportEvent.dart';
import 'package:deep_manage_app/Bloc/SupplierReport/SupplierReportState.dart';

import 'package:deep_manage_app/Bloc/Product/ProductBloc.dart';
import 'package:deep_manage_app/Bloc/Product/ProductEvent.dart';
import 'package:deep_manage_app/Bloc/Product/ProductState.dart';
import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionBloc.dart';
import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionEvent.dart';
import 'package:deep_manage_app/Bloc/PartyOption/PartyOptionState.dart';
import 'package:deep_manage_app/Repository/PartyOptionRepository.dart';

import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/Buttons/SecondaryButton.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/DropDownInputField.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Model/SupplierReport/SupplierReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../../Utility/DateRangePresets.dart';
import 'Widgets/ReportPeriodPresets.dart';

class SupplierReportScreen extends StatefulWidget {
  const SupplierReportScreen({super.key});

  @override
  State<SupplierReportScreen> createState() => _SupplierReportScreenState();
}

class _SupplierReportScreenState extends State<SupplierReportScreen> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  String selectedReportType = "Summary";
  String? selectedSupplierId;
  int? selectedProductId;
  PresetType selectedPreset = PresetType.custom;

  bool _showAdvancedFilters = false;

  final List<String> reportTypes = const ["Summary", "Details"];

  int get _activeFiltersCount {
    int count = 0;
    if (selectedSupplierId != null) count++;
    if (selectedProductId != null) count++;
    return count;
  }

  @override
  void initState() {
    super.initState();

    context.read<SupplierReportBloc>().add(
      LoadSupplierReport(reportType: selectedReportType),
    );

    context.read<ProductBloc>().add(LoadProduct());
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
    context.read<SupplierReportBloc>().add(
      LoadSupplierReport(
        reportType: selectedReportType,
        supplierId: selectedSupplierId,
        productId: selectedProductId,
        startDate: _textOrNull(startDateController),
        endDate: _textOrNull(endDateController),
      ),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();

    setState(() {
      selectedReportType = "Summary";
      selectedSupplierId = null;
      selectedProductId = null;
      selectedPreset = PresetType.custom;
    });

    context.read<SupplierReportBloc>().add(
      LoadSupplierReport(reportType: selectedReportType),
    );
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

  double _detailsTotalAmount(List<SupplierReportDetailsModel> details) {
    double total = 0.0;
    for (final item in details) {
      total += item.subTotal;
    }
    return total;
  }

  double _detailsTotalQuantity(List<SupplierReportDetailsModel> details) {
    double total = 0.0;
    for (final item in details) {
      total += item.quantity;
    }
    return total;
  }

  double _summaryTotalAmount(List<SupplierReportSummaryModel> summary) {
    double total = 0.0;
    for (final item in summary) {
      total += item.totalAmount;
    }
    return total;
  }

  double _summaryTotalQuantity(List<SupplierReportSummaryModel> summary) {
    double total = 0.0;
    for (final item in summary) {
      total += item.totalQuantity;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    return BlocProvider<PartyOptionBloc>(
      create: (context) => PartyOptionBloc(
        partyOptionRepository: context.read<PartyOptionRepository>(),
      )..add(LoadSupplierParties()),
      child: GlobalScaffold(
        title: l10n.supplierReports,
        onBackPressed: () => Navigator.of(context).pop(),
        body: BlocBuilder<SupplierReportBloc, SupplierReportState>(
          builder: (context, state) {
            if (state is SupplierReportLoading) {
              return const Center(child: CustomCircularIndicator());
            }

            if (state is SupplierReportError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    state.message,
                    style: AppText.BodyText(),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            if (state is SupplierReportSummaryLoaded) {
              return _summaryBody(state.summary, l10n, isBn);
            }

            if (state is SupplierReportDetailsLoaded) {
              return _detailsBody(state.details, l10n, isBn);
            }

            return Center(
              child: Text(
                l10n.noSupplierReportAvailable,
                style: AppText.BodyText(),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _summaryBody(
    List<SupplierReportSummaryModel> summary,
    AppLocalizations l10n,
    bool isBn,
  ) {
    final totalAmount = _summaryTotalAmount(summary);
    final totalQuantity = _summaryTotalQuantity(summary);
    final subtitleText = isBn ? "${summary.length}টি সারি" : "${summary.length} rows";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportHeaderCard(
            icon: Icons.groups_outlined,
            title: l10n.supplierSummary,
            value: _money(totalAmount),
            subtitle: subtitleText,
          ),

          const SizedBox(height: 20),

          ReportSectionTitle(title: l10n.filterReports),
          const SizedBox(height: 10),
          _filterSection(l10n),

          const SizedBox(height: 24),

          ReportSectionTitle(title: l10n.summary),
          const SizedBox(height: 12),

          // 2-card KPI Grid
          Row(
            children: [
              Expanded(
                child: _metricCard(
                  icon: Icons.receipt_long_outlined,
                  iconColor: const Color(0xFF2563EB),
                  title: l10n.totalRows,
                  value: isBn ? "${summary.length}টি" : summary.length.toString(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _metricCard(
                  icon: Icons.attach_money_outlined,
                  iconColor: const Color(0xFF0D9488),
                  title: l10n.totalAmount,
                  value: _money(totalAmount),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Quantity pill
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
                    Icon(Icons.shopping_cart_outlined, size: 20, color: color.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      l10n.totalQuantity,
                      style: AppText.BodyText().copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Text(
                  "${totalQuantity.toStringAsFixed(2)} ${l10n.units}",
                  style: AppText.BodyText().copyWith(
                    fontWeight: FontWeight.bold,
                    color: color.primaryColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          ReportSectionTitle(title: l10n.supplierProductSummary),
          const SizedBox(height: 12),

          if (summary.isEmpty)
            InfoCard(
              icon: Icons.inventory_2_outlined,
              title: l10n.supplierSummary,
              value: l10n.noItemsFound,
            )
          else
            Column(
              children: summary.map((item) => _summaryCard(item, l10n)).toList(),
            ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _detailsBody(
    List<SupplierReportDetailsModel> details,
    AppLocalizations l10n,
    bool isBn,
  ) {
    final totalAmount = _detailsTotalAmount(details);
    final totalQuantity = _detailsTotalQuantity(details);
    final subtitleText = isBn ? "${details.length}টি আইটেম" : "${details.length} items";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReportHeaderCard(
            icon: Icons.receipt_long_outlined,
            title: l10n.supplierDetails,
            value: _money(totalAmount),
            subtitle: subtitleText,
          ),

          const SizedBox(height: 20),

          ReportSectionTitle(title: l10n.filterReports),
          const SizedBox(height: 10),
          _filterSection(l10n),

          const SizedBox(height: 24),

          ReportSectionTitle(title: l10n.detailsSummary),
          const SizedBox(height: 12),

          // 2-card KPI Grid
          Row(
            children: [
              Expanded(
                child: _metricCard(
                  icon: Icons.list_alt_outlined,
                  iconColor: const Color(0xFF2563EB),
                  title: l10n.totalItems,
                  value: isBn ? "${details.length}টি" : details.length.toString(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _metricCard(
                  icon: Icons.attach_money_outlined,
                  iconColor: const Color(0xFF0D9488),
                  title: l10n.totalAmount,
                  value: _money(totalAmount),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Quantity pill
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
                    Icon(Icons.shopping_cart_outlined, size: 20, color: color.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      l10n.totalQuantity,
                      style: AppText.BodyText().copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Text(
                  "${totalQuantity.toStringAsFixed(2)} ${l10n.units}",
                  style: AppText.BodyText().copyWith(
                    fontWeight: FontWeight.bold,
                    color: color.primaryColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          ReportSectionTitle(title: l10n.purchaseDetails),
          const SizedBox(height: 12),

          if (details.isEmpty)
            InfoCard(
              icon: Icons.receipt_long_outlined,
              title: l10n.purchaseDetails,
              value: l10n.noItemsFound,
            )
          else
            Column(
              children: details.map((item) => _detailsCard(item, l10n)).toList(),
            ),

          const SizedBox(height: 20),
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
          // Period Presets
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

          // Report Type Selector
          DropDownInputField<String>(
            value: selectedReportType,
            label: l10n.reportType,
            hintText: l10n.selectReportType,
            items: reportTypes.map((type) {
              final label = type == "Summary" ? l10n.summary : l10n.details;
              return DropdownMenuItem<String>(value: type, child: Text(label));
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedReportType = value;
              });

              _loadReport();
            },
          ),
          const SizedBox(height: 12),

          // Collapsible advanced filters toggle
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
            _supplierDropdown(l10n),
            const SizedBox(height: 12),
            _productDropdown(l10n),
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

  Widget _supplierDropdown(AppLocalizations l10n) {
    return BlocBuilder<PartyOptionBloc, PartyOptionState>(
      builder: (context, state) {
        if (state is PartyOptionLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is PartyOptionLoaded) {
          return DropDownInputField<String>(
            value: selectedSupplierId,
            label: l10n.supplier,
            hintText: l10n.selectSupplier,
            items: state.parties.map<DropdownMenuItem<String>>((supplier) {
              return DropdownMenuItem<String>(
                value: supplier.id,
                child: Text(supplier.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedSupplierId = value;
              });
            },
          );
        }

        return DropDownInputField<String>(
          value: selectedSupplierId,
          label: l10n.supplier,
          hintText: l10n.noSupplierFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _productDropdown(AppLocalizations l10n) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is ProductLoaded) {
          return DropDownInputField<int>(
            value: selectedProductId,
            label: l10n.product,
            hintText: l10n.selectProduct2,
            items: state.products.map<DropdownMenuItem<int>>((product) {
              return DropdownMenuItem<int>(
                value: int.parse(product.id.toString()),
                child: Text(product.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedProductId = value;
              });
            },
          );
        }

        return DropDownInputField<int>(
          value: selectedProductId,
          label: l10n.product,
          hintText: l10n.noProductFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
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

  Widget _summaryCard(SupplierReportSummaryModel item, AppLocalizations l10n) {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.inventory_2_outlined, color: color.primaryColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName ?? "-",
                      style: AppText.SubHeadingText().copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${l10n.supplier}: ${item.supplierName ?? '-'}",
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
                      _money(item.totalAmount),
                      style: AppText.SubHeadingText().copyWith(
                        fontWeight: FontWeight.bold,
                        color: color.primaryColor,
                      ),
                    ),
                  ),
                  Text(
                    l10n.totalAmount,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ],
          ),

          const Divider(height: 16, thickness: 0.6),

          // Metadata Chips wrap freely as direct child of column
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              if (item.supplierId != null)
                _infoChip(Icons.person_outline, "${l10n.supplierId}: ${item.supplierId}"),
              if (item.productId != null)
                _infoChip(Icons.tag, "${l10n.productId}: ${item.productId}"),
            ],
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.totalQuantity,
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
                Text(
                  "${item.totalQuantity.toStringAsFixed(2)} ${l10n.units}",
                  style: AppText.BodyText().copyWith(
                    fontWeight: FontWeight.bold,
                    color: color.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailsCard(SupplierReportDetailsModel item, AppLocalizations l10n) {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.receipt_long_outlined, color: color.primaryColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.reference ?? "${l10n.purchase} #${item.purchaseId}",
                      style: AppText.SubHeadingText().copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "${l10n.supplier}: ${item.supplierName ?? '-'}",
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
                      _money(item.subTotal),
                      style: AppText.SubHeadingText().copyWith(
                        fontWeight: FontWeight.bold,
                        color: color.primaryColor,
                      ),
                    ),
                  ),
                  Text(
                    l10n.subtotal,
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ],
          ),

          const Divider(height: 16, thickness: 0.6),

          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _infoChip(Icons.event_outlined, item.purchaseDate ?? '-'),
              _infoChip(Icons.inventory_2_outlined, item.productName ?? '-'),
            ],
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "${l10n.quantity}: ${item.quantity.toStringAsFixed(2)} ${l10n.units} × ${_money(item.price)}",
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _money(item.subTotal),
                  style: AppText.BodyText().copyWith(
                    fontWeight: FontWeight.bold,
                    color: color.primaryColor,
                  ),
                ),
              ],
            ),
          ),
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
}
