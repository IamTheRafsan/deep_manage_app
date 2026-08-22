import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/ProductOverview/ProductOverviewBloc.dart';
import '../../Bloc/ProductOverview/ProductOverviewEvent.dart';
import '../../Bloc/ProductOverview/ProductOverviewState.dart';

import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';

import '../../Model/StockReport/ProductStockModel.dart';

import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';
import '../../Utility/NumberFormatter.dart';

/// Matches HomeScreen so the two tabs read as one app.
const Color _kPageBackground = Color(0xFFF4F6F8);
const Color _kCardBorder = Color(0x14000000);

const double _kMaxTextScale = 1.3;

/// Below this the metric row can't hold three columns legibly and stacks.
const double _kMetricStackBreakpoint = 300;

class ProductOverviewScreen extends StatefulWidget {
  const ProductOverviewScreen({super.key});

  @override
  State<ProductOverviewScreen> createState() => _ProductOverviewScreenState();
}

class _ProductOverviewScreenState extends State<ProductOverviewScreen> {
  final ScrollController _scrollController = ScrollController();

  List<ProductStockModel> _products = [];

  int _currentPage = 0;
  String? _selectedStatus; // null (All), 'IN_STOCK', 'LOW_STOCK', 'OUT_OF_STOCK'

  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  // ===========================================================================
  // PAGINATION
  // ===========================================================================

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final threshold = _scrollController.position.maxScrollExtent - 200;

    if (_scrollController.position.pixels >= threshold) {
      if (!_isLoadingMore && _hasMore) {
        _loadMore();
      }
    }
  }

  void _loadProducts() {
    _currentPage = 0;
    _products = [];
    _hasMore = true;

    context.read<ProductOverviewBloc>().add(
          LoadOverviewProducts(page: 0, size: 50, status: _selectedStatus),
        );
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });

    context.read<ProductOverviewBloc>().add(
          LoadOverviewProducts(page: _currentPage, size: 50, status: _selectedStatus),
        );
  }

  void _onFilterStatus(String? status) {
    if (_selectedStatus == status) return;
    setState(() {
      _selectedStatus = status;
    });
    _loadProducts();
  }

  // ===========================================================================
  // HELPERS
  // ===========================================================================

  String _getStockStatusText(double stock, double minLevel) {
    if (stock <= 0) return 'Out of Stock';
    if (stock < minLevel) return 'Low Stock';
    return 'In Stock';
  }

  Color _getStockStatusColor(double stock, double minLevel) {
    if (stock <= 0) return Colors.red.shade400;
    if (stock < minLevel) return Colors.orange.shade600;
    return Colors.green.shade600;
  }

  double get _horizontalPadding =>
      MediaQuery.of(context).size.width < 650 ? 16 : 24;

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).productOverview,
      showBackButton: false,
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: _kMaxTextScale),
        ),
        child: SizedBox.expand(
          child: ColoredBox(
            color: _kPageBackground,
            child: BlocConsumer<ProductOverviewBloc, ProductOverviewState>(
            listener: (context, state) {
              if (state is OverviewLoaded) {
                setState(() {
                  if (_isLoadingMore) {
                    _products.addAll(state.products);
                  } else {
                    _products = state.products;
                  }
                  _hasMore = state.hasMore;
                  _isLoadingMore = false;
                });
              }

              if (state is OverviewError) {
                setState(() => _isLoadingMore = false);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: color.warningColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is OverviewLoading && _products.isEmpty) {
                return const Center(child: CustomCircularIndicator());
              }

              if (state is OverviewError && _products.isEmpty) {
                return _buildPermissionDeniedState(state.message);
              }

              if (_products.isEmpty && state is! OverviewLoading) {
                return _buildEmptyState();
              }

              return _buildProductList();
            },
          ),
        ),
      ),
    ),
  );
}

  Widget _buildProductList() {
    return RefreshIndicator(
      color: color.primaryColor,
      onRefresh: () async => _loadProducts(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildSummaryHeader()),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  _horizontalPadding,
                  8,
                  _horizontalPadding,
                  16 + MediaQuery.of(context).padding.bottom,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == _products.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: CustomCircularIndicator()),
                        );
                      }
                      return _buildProductCard(_products[index]);
                    },
                    childCount: _products.length + (_hasMore ? 1 : 0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // PERMISSION DENIED & EMPTY STATE
  // ===========================================================================

  Widget _buildPermissionDeniedState(String message) {
    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        color: color.primaryColor,
        onRefresh: () async => _loadProducts(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: double.infinity,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Permission Required',
                    style: AppText.SubHeadingText().copyWith(
                      color: color.textPrimaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message.contains('403') || message.contains('permission')
                        ? 'You do not have permission to view product stock reports. Please contact your administrator.'
                        : message,
                    textAlign: TextAlign.center,
                    style: AppText.BodyText().copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        color: color.primaryColor,
        onRefresh: () async => _loadProducts(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: double.infinity,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildSummaryHeader(),
                  const SizedBox(height: 24),
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 60,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context).noProductsFound,
                    textAlign: TextAlign.center,
                    style: AppText.HeadingText().copyWith(
                      color: Colors.grey.shade600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _selectedStatus != null
                        ? 'No products match the selected status filter.'
                        : AppLocalizations.of(context).productsWillAppearHereOnceAdded,
                    textAlign: TextAlign.center,
                    style: AppText.BodyText().copyWith(
                      color: Colors.grey.shade500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // SUMMARY HEADER & FILTER CHIPS
  // ===========================================================================

  Widget _buildSummaryHeader() {
    final int totalProducts = _products.length;

    final int lowStockCount = _products
        .where((p) => p.currentStock > 0 && p.currentStock < p.minimumStockLevel)
        .length;

    final int outOfStockCount =
        _products.where((p) => p.currentStock <= 0).length;

    final int inStockCount = _products
        .where((p) => p.currentStock >= p.minimumStockLevel)
        .length;

    final double totalStockValue =
        _products.fold(0.0, (sum, p) => sum + p.stockValue);

    return Padding(
      padding: EdgeInsets.fromLTRB(_horizontalPadding, 12, _horizontalPadding, 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double spacing = 8;
          final int columns = constraints.maxWidth >= 650 ? 5 : (constraints.maxWidth >= 450 ? 3 : 2);
          final double chipWidth =
              (constraints.maxWidth - spacing * (columns - 1)) / columns;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  SizedBox(
                    width: chipWidth,
                    child: _buildHeaderChip(
                      AppLocalizations.of(context).products,
                      NumberFormatter.quantity(totalProducts),
                      Colors.blue.shade600,
                      isSelected: _selectedStatus == null,
                      onTap: () => _onFilterStatus(null),
                    ),
                  ),
                  SizedBox(
                    width: chipWidth,
                    child: _buildHeaderChip(
                      "In Stock",
                      NumberFormatter.quantity(inStockCount),
                      Colors.green.shade600,
                      isSelected: _selectedStatus == 'IN_STOCK',
                      onTap: () => _onFilterStatus('IN_STOCK'),
                    ),
                  ),
                  SizedBox(
                    width: chipWidth,
                    child: _buildHeaderChip(
                      "Low Stock",
                      NumberFormatter.quantity(lowStockCount),
                      Colors.orange.shade600,
                      isSelected: _selectedStatus == 'LOW_STOCK',
                      onTap: () => _onFilterStatus('LOW_STOCK'),
                    ),
                  ),
                  SizedBox(
                    width: chipWidth,
                    child: _buildHeaderChip(
                      "Out of Stock",
                      NumberFormatter.quantity(outOfStockCount),
                      Colors.red.shade600,
                      isSelected: _selectedStatus == 'OUT_OF_STOCK',
                      onTap: () => _onFilterStatus('OUT_OF_STOCK'),
                    ),
                  ),
                  SizedBox(
                    width: chipWidth,
                    child: _buildHeaderChip(
                      "Value",
                      NumberFormatter.compactMoney(totalStockValue),
                      Colors.teal.shade600,
                      exactValue: NumberFormatter.money(totalStockValue),
                      isSelected: false,
                      onTap: null,
                    ),
                  ),
                ],
              ),
              if (_selectedStatus != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Filtered by: ',
                      style: AppText.BodyText().copyWith(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    Chip(
                      label: Text(
                        _selectedStatus!.replaceAll('_', ' '),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      backgroundColor: color.primaryColor,
                      deleteIcon: const Icon(Icons.close, size: 14, color: Colors.white),
                      onDeleted: () => _onFilterStatus(null),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderChip(
    String label,
    String value,
    Color statusColor, {
    String? exactValue,
    bool isSelected = false,
    VoidCallback? onTap,
  }) {
    final chip = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? statusColor.withOpacity(0.12) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? statusColor : _kCardBorder,
              width: isSelected ? 1.8 : 1.0,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: statusColor.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(color: statusColor, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.BodyText().copyWith(
                        color: isSelected ? statusColor : Colors.grey.shade600,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: AppText.BodyText().copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: isSelected ? statusColor : color.textPrimaryColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (exactValue == null) return chip;
    return Tooltip(message: exactValue, child: chip);
  }

  // ===========================================================================
  // PRODUCT CARD
  // ===========================================================================

  Widget _buildProductCard(ProductStockModel product) {
    final statusColor =
        _getStockStatusColor(product.currentStock, product.minimumStockLevel);
    final statusText =
        _getStockStatusText(product.currentStock, product.minimumStockLevel);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kCardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The old header put the name (Expanded), the product code (an
          // unconstrained Text) and the status pill in a single Row, so a long
          // name plus a long code overflowed — and a stray `SizedBox(height: 4)`
          // sat in that Row as horizontal space, which it silently ignored.
          // Name and code now own a column; only the pill sits beside them.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      product.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.BodyText().copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: color.textPrimaryColor,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Code: ${product.productCode}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.BodyText().copyWith(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Never shrinks below its text, never grows past a third of the
              // card: the status is short and fixed, the name is what varies.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppText.BodyText().copyWith(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.grey.withOpacity(0.12)),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final tiles = <Widget>[
                _buildMetricTile(
                  title: AppLocalizations.of(context).currentStock,
                  value: NumberFormatter.quantity(product.currentStock),
                ),
                _buildMetricTile(
                  title: AppLocalizations.of(context).minimumLevel,
                  value: NumberFormatter.quantity(product.minimumStockLevel),
                ),
                _buildMetricTile(
                  title: AppLocalizations.of(context).stockValue,
                  value: NumberFormatter.compactMoney(product.stockValue),
                  exactValue: NumberFormatter.money(product.stockValue),
                  isPrimary: true,
                ),
              ];

              // The old breakpoint was 360, measured against the card's inner
              // width — on a 360dp phone that inner width is ~296, so this
              // branch fired on every mid-size phone and stacked the metrics
              // into a tall column unnecessarily.
              if (constraints.maxWidth < _kMetricStackBreakpoint) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < tiles.length; i++) ...[
                      if (i > 0) const SizedBox(height: 10),
                      tiles[i],
                    ],
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < tiles.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: tiles[i]),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // METRIC TILE
  // ===========================================================================

  Widget _buildMetricTile({
    required String title,
    required String value,
    String? exactValue,
    bool isPrimary = false,
  }) {
    final tile = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.BodyText().copyWith(
            color: Colors.grey.shade600,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 3),
        // In the three-column row each tile gets roughly a third of the card;
        // scaleDown handles the values that still don't fit at that width.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: AppText.BodyText().copyWith(
              fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w600,
              fontSize: 13.5,
              color: isPrimary ? color.primaryColor : color.textPrimaryColor,
            ),
          ),
        ),
      ],
    );

    if (exactValue == null) return tile;
    return Tooltip(message: exactValue, child: tile);
  }
}
