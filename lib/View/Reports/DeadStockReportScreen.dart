// lib/View/Reports/DeadStockReportScreen.dart
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/ProductCategory/ProductCategoryBloc.dart';
import 'package:deep_manage_app/Bloc/ProductCategory/ProductCategoryEvent.dart';
import 'package:deep_manage_app/Bloc/ProductCategory/ProductCategoryState.dart';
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
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportSectionTitle.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockReport/StockReportBloc.dart';
import '../../Bloc/StockReport/StockReportEvent.dart';
import '../../Bloc/StockReport/StockReportState.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Model/StockReport/ProductStockModel.dart';
import '../../Model/StockReport/StockStatus.dart';

class DeadStockReportScreen extends StatefulWidget {
  const DeadStockReportScreen({super.key});

  @override
  State<DeadStockReportScreen> createState() => _DeadStockReportScreenState();
}

class _DeadStockReportScreenState extends State<DeadStockReportScreen> {
  int? selectedWarehouseId;
  int? selectedOutletId;
  int? selectedCategoryId;
  String? selectedStatus;
  int? selectedDaysThreshold = 90;
  late final TextEditingController _daysController;

  int _currentPage = 0;
  final int _pageSize = 20;
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  List<ProductStockModel> _allProducts = [];
  bool _hasMore = true;
  int _totalElements = 0;

  bool _showAdvancedFilters = false;
  final Set<int> _expandedMovementProductIds = {};

  final List<String> _statusOptions = ['IN_STOCK', 'LOW_STOCK', 'OUT_OF_STOCK'];

  @override
  void initState() {
    super.initState();
    _daysController = TextEditingController(text: selectedDaysThreshold?.toString() ?? "90");
    _loadReport();
    _scrollController.addListener(_onScroll);

    context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
    context.read<ProductCategoryBloc>().add(
      LoadProductCategory(showDeleted: false),
    );
  }

  @override
  void dispose() {
    _daysController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore) {
        _loadMore();
      }
    }
  }

  void _loadReport() {
    _currentPage = 0;
    _allProducts = [];
    _hasMore = true;
    _isLoadingMore = false;
    _expandedMovementProductIds.clear();

    context.read<StockReportBloc>().add(
      LoadDeadStockReport(
        warehouseId: selectedWarehouseId,
        outletId: selectedOutletId,
        categoryId: selectedCategoryId,
        status: selectedStatus,
        daysThreshold: selectedDaysThreshold,
        page: 0,
        size: _pageSize,
      ),
    );
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore) return;

    _isLoadingMore = true;
    _currentPage++;

    context.read<StockReportBloc>().add(
      LoadDeadStockReport(
        warehouseId: selectedWarehouseId,
        outletId: selectedOutletId,
        categoryId: selectedCategoryId,
        status: selectedStatus,
        daysThreshold: selectedDaysThreshold,
        page: _currentPage,
        size: _pageSize,
        isLoadingMore: true,
      ),
    );
  }

  void _clearFilters() {
    setState(() {
      selectedWarehouseId = null;
      selectedOutletId = null;
      selectedCategoryId = null;
      selectedStatus = null;
      selectedDaysThreshold = 90;
      _daysController.text = "90";
      _allProducts = [];
      _currentPage = 0;
      _hasMore = true;
      _totalElements = 0;
      _expandedMovementProductIds.clear();
    });
    _loadReport();
  }

  int get _activeSecondaryFiltersCount {
    int count = 0;
    if (selectedCategoryId != null) count++;
    if (selectedStatus != null) count++;
    return count;
  }

  double get _totalRetailValue =>
      _allProducts.fold(0.0, (sum, p) => sum + p.stockValue);
  double get _totalCostValue =>
      _allProducts.fold(0.0, (sum, p) => sum + p.stockCostValue);
  double get _totalStockUnits =>
      _allProducts.fold(0.0, (sum, p) => sum + p.currentStock);
  int get _inStockCount =>
      _allProducts.where((p) => p.stockStatus == StockStatus.inStock).length;
  int get _lowStockCount =>
      _allProducts.where((p) => p.stockStatus == StockStatus.lowStock).length;
  int get _outOfStockCount =>
      _allProducts.where((p) => p.stockStatus == StockStatus.outOfStock).length;

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
  }

  String _formatStockUnits(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(3);
  }

  String _statusLabel(BuildContext context, StockStatus status) {
    final l = AppLocalizations.of(context);
    switch (status) {
      case StockStatus.inStock:
        return l.inStock;
      case StockStatus.lowStock:
        return l.lowStock;
      case StockStatus.outOfStock:
        return l.outOfStock;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    return GlobalScaffold(
      title: l10n.deadStockReport,
      onBackPressed: () => Navigator.of(context).pop(),
      body: BlocConsumer<StockReportBloc, StockReportState>(
        listener: (context, state) {
          if (state is StockReportLoaded) {
            setState(() {
              if (state.isLoadingMore) {
                _allProducts.addAll(state.report.products);
              } else {
                _allProducts = state.report.products;
              }
              _totalElements = state.report.totalElements;
              _hasMore = state.hasMore;
              _isLoadingMore = false;
            });
          }
          if (state is StockReportError) {
            setState(() {
              _isLoadingMore = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is StockReportLoading &&
              !state.isLoadingMore &&
              _allProducts.isEmpty) {
            return const Center(child: CustomCircularIndicator());
          }

          final itemsCount =
              _totalElements > 0 ? _totalElements : _allProducts.length;
          final headerSubtitle =
              isBn ? "$itemsCountটি পণ্য" : "$itemsCount ${l10n.items}";

          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReportHeaderCard(
                  icon: Icons.inventory_2_outlined,
                  title: l10n.deadStockReport,
                  value: _allProducts.isNotEmpty
                      ? _money(_totalRetailValue)
                      : headerSubtitle,
                  subtitle: _allProducts.isNotEmpty
                      ? "$headerSubtitle • ${l10n.unsoldStock}"
                      : l10n.unsoldStock,
                ),

                const SizedBox(height: 20),

                ReportSectionTitle(title: l10n.filterReports),
                const SizedBox(height: 10),
                _buildFilterCard(l10n, isBn),

                if (_allProducts.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  ReportSectionTitle(title: l10n.summary),
                  const SizedBox(height: 12),

                  // 2-card KPI Grid
                  Row(
                    children: [
                      Expanded(
                        child: _metricCard(
                          icon: Icons.inventory_2_outlined,
                          iconColor: const Color(0xFF0D9488),
                          title: l10n.totalStockUnits,
                          value: _formatStockUnits(_totalStockUnits),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _metricCard(
                          icon: Icons.category_outlined,
                          iconColor: const Color(0xFF2563EB),
                          title: l10n.products,
                          value: isBn ? "$itemsCountটি" : itemsCount.toString(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Valuation Highlight Bar
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: color.cardBackgroundColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: color.primaryColor.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.retailValue,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _money(_totalRetailValue),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: color.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: Colors.grey.withValues(alpha: 0.2),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.costValue,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _money(_totalCostValue),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Status Breakdown Pills
                  _statusBreakdownBar(l10n),
                ],

                const SizedBox(height: 24),

                ReportSectionTitle(title: l10n.products),
                const SizedBox(height: 12),

                if (_allProducts.isEmpty && state is! StockReportLoading)
                  InfoCard(
                    icon: Icons.info_outline,
                    title: l10n.products,
                    value: l10n.noStockDataAvailable,
                  )
                else
                  Column(
                    children: [
                      ..._allProducts
                          .map((p) => _buildProductCard(p, l10n, isBn)),
                      if (_hasMore)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CustomCircularIndicator()),
                        ),
                    ],
                  ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBreakdownBar(AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.primaryColor.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          _statusPill(
            label: l10n.inStock,
            count: _inStockCount,
            pillColor: const Color(0xFF10B981),
          ),
          const SizedBox(width: 8),
          _statusPill(
            label: l10n.lowStock,
            count: _lowStockCount,
            pillColor: const Color(0xFFF59E0B),
          ),
          const SizedBox(width: 8),
          _statusPill(
            label: l10n.outOfStock,
            count: _outOfStockCount,
            pillColor: const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _statusPill({
    required String label,
    required int count,
    required Color pillColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: pillColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: pillColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: pillColor,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: pillColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterCard(AppLocalizations l10n, bool isBn) {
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
          _buildWarehouseDropdown(l10n),
          const SizedBox(height: 12),
          _buildOutletDropdown(l10n),
          const SizedBox(height: 12),

          // Days Threshold Field + Preset Chips
          _buildDaysThresholdField(l10n, isBn),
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
            _buildCategoryDropdown(l10n),
            const SizedBox(height: 12),
            _buildStatusDropdown(l10n),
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

  Widget _buildDaysThresholdField(AppLocalizations l10n, bool isBn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextInputField(
          controller: _daysController,
          label: l10n.daysThresholdNoSales,
          hintText: l10n.eG90,
          keyboardType: TextInputType.number,
          suffixIcon: const Icon(Icons.timer_outlined, size: 20),
          onChanged: (value) {
            setState(() {
              selectedDaysThreshold = int.tryParse(value);
            });
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [30, 60, 90, 180].map((days) {
            final isSelected = selectedDaysThreshold == days;
            return InkWell(
              onTap: () {
                setState(() {
                  selectedDaysThreshold = days;
                  _daysController.text = days.toString();
                });
              },
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.primaryColor
                      : Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isBn ? "$days দিন" : "$days d",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.grey.shade800,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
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

  Widget _buildCategoryDropdown(AppLocalizations l10n) {
    return BlocBuilder<ProductCategoryBloc, ProductCategoryState>(
      builder: (context, state) {
        if (state is ProductCategoryLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is ProductCategoryLoaded) {
          return DropDownInputField<int>(
            value: selectedCategoryId,
            label: l10n.category,
            hintText: l10n.allCategories,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.allCategories),
              ),
              ...state.productCategories
                  .where((c) => !c.deleted)
                  .map(
                    (category) => DropdownMenuItem<int>(
                      value: int.parse(category.id),
                      child: Text(category.name),
                    ),
                  ),
            ],
            onChanged: (value) {
              setState(() => selectedCategoryId = value);
            },
          );
        }
        return DropDownInputField<int>(
          value: selectedCategoryId,
          label: l10n.category,
          hintText: l10n.noCategoriesFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _buildStatusDropdown(AppLocalizations l10n) {
    return DropDownInputField<String>(
      value: selectedStatus,
      label: l10n.stockStatus,
      hintText: l10n.allStatus,
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.allStatus)),
        ..._statusOptions.map(
          (status) => DropdownMenuItem<String>(
            value: status,
            child: Text(_statusLabel(context, StockStatus.fromString(status))),
          ),
        ),
      ],
      onChanged: (value) {
        setState(() => selectedStatus = value);
      },
    );
  }

  Widget _buildProductCard(
    ProductStockModel product,
    AppLocalizations l10n,
    bool isBn,
  ) {
    final isMovementExpanded =
        _expandedMovementProductIds.contains(product.productId);
    final statusColor = product.stockStatus.color;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
            // Header: Icon, Name + Code, Status Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    product.stockStatus.icon,
                    size: 20,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.productName,
                        style: AppText.BodyText().copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.productCode,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Status Pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    _statusLabel(context, product.stockStatus),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Metrics Bar: Current Stock, Retail Value, Cost Value
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  // Current Stock
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.currentStock,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            product.formattedCurrentStock,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
                  const SizedBox(width: 10),
                  // Retail Value
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.retailValue,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _money(product.stockValue),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: color.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 30,
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
                  const SizedBox(width: 10),
                  // Cost Value
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.costValue,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _money(product.stockCostValue),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Metadata Chips
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _infoChip(
                  Icons.category_outlined,
                  product.categoryName ?? l10n.noCategory,
                ),
                if (product.brandName != null && product.brandName!.isNotEmpty)
                  _infoChip(
                    Icons.branding_watermark_outlined,
                    product.brandName!,
                  ),
                _infoChip(
                  Icons.sell_outlined,
                  "${l10n.unitPrice}: ${_money(product.price)}",
                ),
                _infoChip(
                  Icons.shopping_bag_outlined,
                  "${l10n.costPrice}: ${_money(product.costPrice)}",
                ),
                if (product.minimumStockLevel > 0)
                  _infoChip(
                    Icons.warning_amber_outlined,
                    "${l10n.minStockLevel}: ${product.minimumStockLevel.toInt() == product.minimumStockLevel ? product.minimumStockLevel.toInt() : product.minimumStockLevel.toStringAsFixed(2)}",
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // Stock Movement Accordion Toggle
            InkWell(
              onTap: () {
                setState(() {
                  if (isMovementExpanded) {
                    _expandedMovementProductIds.remove(product.productId);
                  } else {
                    _expandedMovementProductIds.add(product.productId);
                  }
                });
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
                decoration: BoxDecoration(
                  color: color.primaryColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isMovementExpanded
                          ? Icons.expand_less
                          : Icons.expand_more,
                      size: 18,
                      color: color.primaryColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isMovementExpanded
                          ? l10n.hideMovements
                          : l10n.viewMovements,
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

            // Expanded Stock Movements
            if (isMovementExpanded) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.stockMovementSummary,
                      style: AppText.BodyText().copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildMovementRow(
                      Icons.shopping_cart_outlined,
                      l10n.purchased,
                      product.totalPurchased,
                    ),
                    _buildMovementRow(
                      Icons.sell_outlined,
                      l10n.sold,
                      product.totalSold,
                    ),
                    _buildMovementRow(
                      Icons.assignment_return_outlined,
                      l10n.returned,
                      product.totalReturned,
                    ),
                    _buildMovementRow(
                      Icons.input_outlined,
                      l10n.transferredIn,
                      product.stockTransferredIn,
                    ),
                    _buildMovementRow(
                      Icons.output_outlined,
                      l10n.transferredOut,
                      product.stockTransferredOut,
                    ),
                    _buildMovementRow(
                      Icons.fitness_center_outlined,
                      l10n.weightLess,
                      product.totalWeightLess,
                    ),
                    _buildMovementRow(
                      Icons.delete_outline,
                      l10n.weightWastage,
                      product.totalWeightWastage,
                    ),
                    _buildMovementRow(
                      Icons.add_circle_outline,
                      l10n.positiveAdjustment,
                      product.positiveAdjustment,
                      Colors.green,
                    ),
                    _buildMovementRow(
                      Icons.remove_circle_outline,
                      l10n.negativeAdjustment,
                      product.negativeAdjustment,
                      Colors.red,
                    ),
                  ],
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.grey.shade700),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade800,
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

  Widget _buildMovementRow(
    IconData icon,
    String title,
    double value, [
    Color? valueColor,
  ]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(icon, size: 15, color: Colors.grey.shade600),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade800,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value.toStringAsFixed(3),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: valueColor ?? Colors.grey.shade900,
            ),
          ),
        ],
      ),
    );
  }
}
