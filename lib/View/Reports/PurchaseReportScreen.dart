import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportBloc.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportEvent.dart';
import 'package:deep_manage_app/Bloc/PurchaseReport/PurchaseReportState.dart';

import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseEvent.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseState.dart';

import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:deep_manage_app/Bloc/User/UserState.dart';

import 'package:deep_manage_app/Bloc/Product/ProductBloc.dart';
import 'package:deep_manage_app/Bloc/Product/ProductEvent.dart';
import 'package:deep_manage_app/Bloc/Product/ProductState.dart';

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
import 'package:deep_manage_app/Model/PurchaseReport/PurchaseReportModel.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../../Utility/DateRangePresets.dart';
import 'Widgets/ReportPeriodPresets.dart';

class PurchaseReport extends StatefulWidget {
  const PurchaseReport({super.key});

  @override
  State<PurchaseReport> createState() => _PurchaseReportState();
}

class _PurchaseReportState extends State<PurchaseReport> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  int? selectedWarehouseId;
  String? selectedSupplierId;
  String? selectedPurchasedById;
  int? selectedProductId;
  int? selectedPaymentTypeId;
  PresetType selectedPreset = PresetType.custom;

  bool _showAdvancedFilters = false;
  final Set<int> _expandedPurchaseIds = {};

  int get _activeFiltersCount {
    int count = 0;
    if (selectedWarehouseId != null) count++;
    if (selectedSupplierId != null) count++;
    if (selectedPurchasedById != null) count++;
    if (selectedProductId != null) count++;
    if (selectedPaymentTypeId != null) count++;
    return count;
  }

  @override
  void initState() {
    super.initState();

    context.read<PurchaseReportBloc>().add(LoadPurchaseReport());
    context.read<WarehouseBloc>().add(LoadWarehouse());
    context.read<UserBloc>().add(LoadUser());
    context.read<ProductBloc>().add(LoadProduct());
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
    context.read<PurchaseReportBloc>().add(
      LoadPurchaseReport(
        startDate: _textOrNull(startDateController),
        endDate: _textOrNull(endDateController),
        warehouseId: selectedWarehouseId,
        supplierId: selectedSupplierId,
        purchasedById: selectedPurchasedById,
        productId: selectedProductId,
        paymentTypeId: selectedPaymentTypeId,
      ),
    );
  }

  void _clearFilters() {
    startDateController.clear();
    endDateController.clear();

    setState(() {
      selectedWarehouseId = null;
      selectedSupplierId = null;
      selectedPurchasedById = null;
      selectedProductId = null;
      selectedPaymentTypeId = null;
      selectedPreset = PresetType.custom;
    });

    context.read<PurchaseReportBloc>().add(LoadPurchaseReport());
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
      title: l10n.purchaseReports,
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocBuilder<PurchaseReportBloc, PurchaseReportState>(
        builder: (context, state) {
          if (state is PurchaseReportLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is PurchaseReportError) {
            return Center(
              child: Text(state.message, style: AppText.BodyText()),
            );
          }

          if (state is PurchaseReportLoaded) {
            final report = state.report;
            final subtitleText = isBn
                ? "${report.totalPurchases}টি ক্রয় • ${report.totalReturns}টি ফেরত"
                : "${report.totalPurchases} purchases • ${report.totalReturns} returns";

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReportHeaderCard(
                    icon: Icons.inventory_2_outlined,
                    title: l10n.netPurchaseCost,
                    value: _money(report.netCost),
                    subtitle: subtitleText,
                  ),

                  const SizedBox(height: 20),

                  ReportSectionTitle(title: l10n.filterReports),
                  const SizedBox(height: 10),
                  _filterSection(l10n),

                  const SizedBox(height: 24),

                  ReportSectionTitle(title: l10n.purchaseSummary),
                  const SizedBox(height: 12),
                  _summaryCards(report, l10n, isBn),

                  const SizedBox(height: 24),

                  ReportSectionTitle(title: l10n.purchases),
                  const SizedBox(height: 12),

                  if (report.purchases.isEmpty)
                    InfoCard(
                      icon: Icons.inventory_2_outlined,
                      title: l10n.purchases,
                      value: l10n.noPurchasesFound,
                    )
                  else
                    Column(
                      children: report.purchases
                          .map((purchase) => _purchaseCard(purchase, l10n))
                          .toList(),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          }

          return Center(
            child: Text(
              l10n.noPurchaseReportAvailable,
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
            _warehouseDropdown(l10n),
            const SizedBox(height: 12),
            _supplierDropdown(l10n),
            const SizedBox(height: 12),
            _purchasedByDropdown(l10n),
            const SizedBox(height: 12),
            _productDropdown(l10n),
            const SizedBox(height: 12),
            _paymentTypeDropdown(l10n),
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

  Widget _supplierDropdown(AppLocalizations l10n) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedSupplierId,
            label: l10n.supplier,
            hintText: l10n.selectSupplier,
            items: state.users.map<DropdownMenuItem<String>>((supplier) {
              return DropdownMenuItem<String>(
                value: supplier.userId,
                child: Text("${supplier.firstName} ${supplier.lastName}"),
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

  Widget _purchasedByDropdown(AppLocalizations l10n) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const CustomCircularIndicator(size: 24);
        }

        if (state is UserLoaded) {
          return DropDownInputField<String>(
            value: selectedPurchasedById,
            label: l10n.purchasedBy,
            hintText: l10n.selectUser,
            items: state.users.map<DropdownMenuItem<String>>((user) {
              return DropdownMenuItem<String>(
                value: user.userId,
                child: Text("${user.firstName} ${user.lastName}"),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedPurchasedById = value;
              });
            },
          );
        }

        return DropDownInputField<String>(
          value: selectedPurchasedById,
          label: l10n.purchasedBy,
          hintText: l10n.noUserFound,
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
                value: int.parse(product.id),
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

  Widget _summaryCards(PurchaseReportModel report, AppLocalizations l10n, bool isBn) {
    return Column(
      children: [
        // 2x2 Metric Grid
        Row(
          children: [
            Expanded(
              child: _metricCard(
                icon: Icons.receipt_long_outlined,
                iconColor: const Color(0xFF2563EB),
                title: l10n.totalPurchases,
                value: isBn ? "${report.totalPurchases}টি" : report.totalPurchases.toString(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                icon: Icons.assignment_return_outlined,
                iconColor: const Color(0xFFF97316),
                title: l10n.totalReturns,
                value: isBn ? "${report.totalReturns}টি" : report.totalReturns.toString(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _metricCard(
                icon: Icons.attach_money_outlined,
                iconColor: const Color(0xFF0D9488),
                title: l10n.grossPurchaseCost,
                value: _money(report.grossCost),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _metricCard(
                icon: Icons.assignment_returned_outlined,
                iconColor: const Color(0xFFDC2626),
                title: l10n.purchaseReturns,
                value: _money(report.returnCost),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Net Quantity summary row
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
                  Icon(Icons.scale_outlined, size: 20, color: color.primaryColor),
                  const SizedBox(width: 8),
                  Text(
                    l10n.netQuantity,
                    style: AppText.BodyText().copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Text(
                "${report.netQuantity.toStringAsFixed(2)} ${l10n.units}",
                style: AppText.BodyText().copyWith(
                  fontWeight: FontWeight.bold,
                  color: color.primaryColor,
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

  Widget _purchaseCard(PurchaseReportPurchase purchase, AppLocalizations l10n) {
    final isExpanded = _expandedPurchaseIds.contains(purchase.id);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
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
          // Header: Reference / Title & Net Amount
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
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
                        purchase.reference ?? "${l10n.purchase} #${purchase.id}",
                        style: AppText.SubHeadingText().copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${l10n.supplier}: ${purchase.supplierName ?? '-'}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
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
                        _money(purchase.netCost),
                        style: AppText.SubHeadingText().copyWith(
                          fontWeight: FontWeight.bold,
                          color: color.primaryColor,
                        ),
                      ),
                    ),
                    Text(
                      l10n.netPurchaseCost,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, thickness: 0.6),

          // Metadata Chips / Details
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _infoChip(Icons.event_outlined, purchase.purchaseDate ?? '-'),
                _infoChip(Icons.warehouse_outlined, purchase.warehouseName ?? '-'),
                _infoChip(Icons.person_outline, purchase.purchasedByName ?? '-'),
                _infoChip(Icons.payment_outlined, purchase.paymentTypeName ?? '-'),
              ],
            ),
          ),

          // Breakdown metrics bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _columnMetric(
                    label: l10n.grossPurchaseCost,
                    value: _money(purchase.grossCost),
                  ),
                ),
                Container(width: 1, height: 24, color: Colors.grey.withValues(alpha: 0.2)),
                Expanded(
                  child: _columnMetric(
                    label: l10n.purchaseReturns,
                    value: _money(purchase.returnCost),
                    color: purchase.returnCost > 0 ? const Color(0xFFDC2626) : null,
                  ),
                ),
                Container(width: 1, height: 24, color: Colors.grey.withValues(alpha: 0.2)),
                Expanded(
                  child: _columnMetric(
                    label: l10n.netQuantity,
                    value: "${purchase.netQuantity.toStringAsFixed(1)} ${l10n.units}",
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Collapsible Items Section
          if (purchase.items.isNotEmpty) ...[
            InkWell(
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedPurchaseIds.remove(purchase.id);
                  } else {
                    _expandedPurchaseIds.add(purchase.id);
                  }
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isExpanded
                          ? l10n.hideItems
                          : "${l10n.viewItems} (${purchase.items.length})",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: color.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      size: 18,
                      color: color.primaryColor,
                    ),
                  ],
                ),
              ),
            ),

            if (isExpanded)
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 14, bottom: 12),
                child: Column(
                  children: purchase.items.map((item) {
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.cardBackgroundColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.productName ?? '-',
                                  style: AppText.BodyText().copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (item.productCode != null)
                                Text(
                                  "(${item.productCode})",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  "${l10n.quantity}: ${item.netQuantity} × ${_money(item.price)}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _money(item.netTotal),
                                style: AppText.BodyText().copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: color.primaryColor,
                                ),
                              ),
                            ],
                          ),
                          if (item.returnedQuantity > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              "${l10n.returned}: ${item.returnedQuantity} ${l10n.units} (${_money(item.returnTotal)})",
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFDC2626),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
          ] else ...[
            const SizedBox(height: 4),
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
