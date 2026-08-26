// lib/screens/stock_report/stock_report_screen.dart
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
import 'package:deep_manage_app/Component/Report/ReportDetailRow.dart';
import 'package:deep_manage_app/Component/Report/ReportHeaderCard.dart';
import 'package:deep_manage_app/Component/Report/ReportItemCard.dart';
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

class StockReportScreen extends StatefulWidget {
  const StockReportScreen({super.key});

  @override
  State<StockReportScreen> createState() => _StockReportScreenState();
}

class _StockReportScreenState extends State<StockReportScreen> {
  int? selectedWarehouseId;
  int? selectedOutletId;
  int? selectedCategoryId;
  String? selectedStatus;

  int _currentPage = 0;
  final int _pageSize = 20;
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  List<ProductStockModel> _allProducts = [];
  bool _hasMore = true;

  final List<String> _statusOptions = ['IN_STOCK', 'LOW_STOCK', 'OUT_OF_STOCK'];

  @override
  void initState() {
    super.initState();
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

    context.read<StockReportBloc>().add(
      LoadStockReport(
        warehouseId: selectedWarehouseId,
        outletId: selectedOutletId,
        categoryId: selectedCategoryId,
        status: selectedStatus,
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
      LoadStockReport(
        warehouseId: selectedWarehouseId,
        outletId: selectedOutletId,
        categoryId: selectedCategoryId,
        status: selectedStatus,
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
      _allProducts = [];
      _currentPage = 0;
      _hasMore = true;
    });
    _loadReport();
  }

  String _money(double value) {
    return "৳ ${value.toStringAsFixed(2)}";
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
    return GlobalScaffold(
      title: AppLocalizations.of(context).stockReport,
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

          return SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReportHeaderCard(
                  icon: Icons.inventory_2_outlined,
                  title: AppLocalizations.of(context).stockReport,
                  value: "${_allProducts.length} ${AppLocalizations.of(context).items}",
                  subtitle: AppLocalizations.of(context).stockOverview,
                ),

                const SizedBox(height: 28),

                ReportSectionTitle(title: AppLocalizations.of(context).filterReports),
                const SizedBox(height: 12),
                _buildFilterCard(),

                const SizedBox(height: 28),

                ReportSectionTitle(title: AppLocalizations.of(context).products),
                const SizedBox(height: 12),

                if (_allProducts.isEmpty && state is! StockReportLoading)
                  InfoCard(
                    icon: Icons.info_outline,
                    title: AppLocalizations.of(context).products,
                    value: AppLocalizations.of(context).noStockDataAvailable,
                  )
                else
                  Column(
                    children: [
                      ..._allProducts.map((p) => _buildProductCard(p)).toList(),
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

  Widget _buildFilterCard() {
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
          _buildWarehouseDropdown(),
          const SizedBox(height: 12),
          _buildOutletDropdown(),
          const SizedBox(height: 12),
          _buildCategoryDropdown(),
          const SizedBox(height: 12),
          _buildStatusDropdown(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  text: AppLocalizations.of(context).clear,
                  icon: Icons.clear_outlined,
                  onPressed: _clearFilters,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  text: AppLocalizations.of(context).apply,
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

  Widget _buildWarehouseDropdown() {
    return BlocBuilder<WarehouseBloc, WarehouseState>(
      builder: (context, state) {
        if (state is WarehouseLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is WarehouseLoaded) {
          return DropDownInputField<int>(
            value: selectedWarehouseId,
            label: AppLocalizations.of(context).warehouse,
            hintText: AppLocalizations.of(context).allWarehouses,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppLocalizations.of(context).allWarehouses),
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
          label: AppLocalizations.of(context).warehouse,
          hintText: AppLocalizations.of(context).noWarehousesFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _buildOutletDropdown() {
    return BlocBuilder<OutletBloc, OutletState>(
      builder: (context, state) {
        if (state is OutletLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is OutletLoaded) {
          return DropDownInputField<int>(
            value: selectedOutletId,
            label: AppLocalizations.of(context).outlet,
            hintText: AppLocalizations.of(context).allOutlets,
            items: [
              DropdownMenuItem(value: null, child: Text(AppLocalizations.of(context).allOutlets)),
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
          label: AppLocalizations.of(context).outlet,
          hintText: AppLocalizations.of(context).noOutletsFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return BlocBuilder<ProductCategoryBloc, ProductCategoryState>(
      builder: (context, state) {
        if (state is ProductCategoryLoading) {
          return const CustomCircularIndicator(size: 24);
        }
        if (state is ProductCategoryLoaded) {
          return DropDownInputField<int>(
            value: selectedCategoryId,
            label: AppLocalizations.of(context).category,
            hintText: AppLocalizations.of(context).allCategories,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppLocalizations.of(context).allCategories),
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
          label: AppLocalizations.of(context).category,
          hintText: AppLocalizations.of(context).noCategoriesFound,
          items: const [],
          onChanged: (_) {},
          enabled: false,
        );
      },
    );
  }

  Widget _buildStatusDropdown() {
    return DropDownInputField<String>(
      value: selectedStatus,
      label: AppLocalizations.of(context).stockStatus,
      hintText: AppLocalizations.of(context).allStatus,
      items: [
        DropdownMenuItem(value: null, child: Text(AppLocalizations.of(context).allStatus)),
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

  Widget _buildProductCard(ProductStockModel product) {
    final l = AppLocalizations.of(context);
    return ReportItemCard(
      icon: Icons.inventory_2_outlined,
      iconBackgroundColor: product.stockStatus.color,
      title: product.productName,
      subtitle:
          "${product.productCode} • ${product.categoryName ?? l.noCategory}",
      detailRows: [
        ReportDetailRow(
          icon: Icons.category_outlined,
          title: l.category,
          value: product.categoryName ?? l.noCategory,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.branding_watermark_outlined,
          title: l.brand,
          value: product.brandName ?? '-',
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: product.stockStatus.icon,
          title: l.stockStatus,
          value: _statusLabel(context, product.stockStatus),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.attach_money_outlined,
          title: l.unitPrice,
          value: _money(product.price),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.shopping_bag_outlined,
          title: l.costPrice,
          value: _money(product.costPrice),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.inventory_2_outlined,
          title: l.currentStock,
          value: product.formattedCurrentStock,
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.sell_outlined,
          title: l.retailValue,
          value: _money(product.stockValue),
        ),
        const SizedBox(height: 8),
        ReportDetailRow(
          icon: Icons.account_balance_wallet_outlined,
          title: l.costValue,
          value: _money(product.stockCostValue),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.stockMovementSummary, style: AppText.BodyText()),
              const SizedBox(height: 8),
              _buildMovementRow(
                Icons.shopping_cart_outlined,
                l.purchased,
                product.totalPurchased,
              ),
              _buildMovementRow(Icons.sell_outlined, l.sold, product.totalSold),
              _buildMovementRow(
                Icons.assignment_return_outlined,
                l.returned,
                product.totalReturned,
              ),
              _buildMovementRow(
                Icons.swap_horiz_outlined,
                l.transferredIn,
                product.stockTransferredIn,
              ),
              _buildMovementRow(
                Icons.swap_horiz_outlined,
                l.transferredOut,
                product.stockTransferredOut,
              ),
              _buildMovementRow(
                Icons.fitness_center_outlined,
                l.weightLess,
                product.totalWeightLess,
              ),
              _buildMovementRow(
                Icons.delete_outline,
                l.weightWastage,
                product.totalWeightWastage,
              ),
              _buildMovementRow(
                Icons.add_circle_outline,
                l.positiveAdjustment,
                product.positiveAdjustment,
                Colors.green,
              ),
              _buildMovementRow(
                Icons.remove_circle_outline,
                l.negativeAdjustment,
                product.negativeAdjustment,
                Colors.red,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMovementRow(
    IconData icon,
    String title,
    double value, [
    Color? color,
  ]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
              Text(title, style: AppText.BodyText()),
            ],
          ),
          Text(value.toStringAsFixed(3), style: AppText.BodyText()),
        ],
      ),
    );
  }
}
