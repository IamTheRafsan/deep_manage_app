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

class ProductOverviewScreen extends StatefulWidget {
  const ProductOverviewScreen({super.key});

  @override
  State<ProductOverviewScreen> createState() =>
      _ProductOverviewScreenState();
}

class _ProductOverviewScreenState
    extends State<ProductOverviewScreen> {
  final ScrollController _scrollController = ScrollController();

  List<ProductStockModel> _products = [];

  int _currentPage = 0;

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
    _scrollController.dispose();
    super.dispose();
  }

  // =========================
  // PAGINATION
  // =========================

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final threshold =
        _scrollController.position.maxScrollExtent - 200;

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
      const LoadOverviewProducts(
        page: 0,
        size: 50,
      ),
    );
  }

  void _loadMore() {
    if (_isLoadingMore || !_hasMore) return;

    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });

    context.read<ProductOverviewBloc>().add(
      LoadOverviewProducts(
        page: _currentPage,
        size: 50,
      ),
    );
  }

  // =========================
  // HELPERS
  // =========================

  String _getStockStatusText(
      double stock,
      double minLevel,
      ) {
    if (stock <= 0) return 'Out of Stock';

    if (stock < minLevel) return 'Low Stock';

    return 'In Stock';
  }

  Color _getStockStatusColor(
      double stock,
      double minLevel,
      ) {
    if (stock <= 0) {
      return Colors.red.shade400;
    }

    if (stock < minLevel) {
      return Colors.orange.shade400;
    }

    return Colors.green.shade400;
  }

  String _formatNumber(double value) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }

    return value.toStringAsFixed(2);
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).productOverview,
      showBackButton: false,
      body: BlocConsumer<
          ProductOverviewBloc,
          ProductOverviewState>(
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
          if (state is OverviewLoading &&
              _products.isEmpty) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          }

          if (_products.isEmpty &&
              state is! OverviewLoading) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            color: color.primaryColor,
            onRefresh: () async {
              _loadProducts();
            },
            child: CustomScrollView(
              controller: _scrollController,
              physics:
              const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _buildSummaryHeader(),
                ),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        if (index == _products.length) {
                          return const Padding(
                            padding:
                            EdgeInsets.symmetric(
                              vertical: 24,
                            ),
                            child: Center(
                              child:
                              CustomCircularIndicator(),
                            ),
                          );
                        }

                        return _buildProductCard(
                          _products[index],
                        );
                      },
                      childCount: _products.length +
                          (_hasMore ? 1 : 0),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // =========================
  // EMPTY STATE
  // =========================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey.shade300,
            ),

            const SizedBox(height: 16),

            Text(AppLocalizations.of(context).noProductsFound,
              textAlign: TextAlign.center,
              style: AppText.HeadingText().copyWith(
                color: Colors.grey.shade600,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 6),

            Text(AppLocalizations.of(context).productsWillAppearHereOnceAdded,
              textAlign: TextAlign.center,
              style: AppText.BodyText().copyWith(
                color: Colors.grey.shade400,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // SUMMARY HEADER
  // =========================

  Widget _buildSummaryHeader() {
    final int totalProducts = _products.length;

    final int lowStockCount = _products
        .where(
          (p) =>
      p.currentStock > 0 &&
          p.currentStock <
              p.minimumStockLevel,
    )
        .length;

    final int outOfStockCount = _products
        .where((p) => p.currentStock <= 0)
        .length;

    final double totalStockValue = _products.fold(0.0, (sum, p) => sum + (p.stockValue),);


    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        12,
        16,
        4,
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _buildHeaderChip(
            "Products",
            totalProducts.toString(),
            Colors.blue.shade600,
          ),

          _buildHeaderChip(
            "Low Stock",
            lowStockCount.toString(),
            Colors.orange.shade600,
          ),

          _buildHeaderChip(
            "Out of Stock",
            outOfStockCount.toString(),
            Colors.red.shade600,
          ),

          _buildHeaderChip(
            "Value",
            "৳${_formatNumber(totalStockValue)}",
            Colors.green.shade600,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderChip(
      String label,
      String value,
      Color statusColor,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.withOpacity(0.15),
        ),
      ),
      child: IntrinsicWidth(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 8),

            Flexible(
              child: RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "$label: ",
                      style: AppText.BodyText().copyWith(
                        color: Colors.grey.shade500,
                        fontSize: 12,
                      ),
                    ),
                    TextSpan(
                      text: value,
                      style: AppText.BodyText().copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================
  // PRODUCT CARD
  // =========================

  Widget _buildProductCard(
      ProductStockModel product,
      ) {
    final statusColor = _getStockStatusColor(
      product.currentStock,
      product.minimumStockLevel,
    );

    final statusText = _getStockStatusText(
      product.currentStock,
      product.minimumStockLevel,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.withOpacity(0.10),
        ),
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
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          // ===================
          // HEADER
          // ===================

          Row(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  product.productName ??
                      "Unknown Product",
                  maxLines: 2,
                  overflow:
                  TextOverflow.ellipsis,
                  style: AppText.BodyText()
                      .copyWith(
                    fontWeight:
                    FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 4),

              Text(
                "Code: ${product.productCode}",
                style: AppText.BodyText()
              ),

              const SizedBox(width: 10),

              Flexible(
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor
                        .withOpacity(0.10),
                    borderRadius:
                    BorderRadius.circular(
                      8,
                    ),
                  ),
                  child: Text(
                    statusText,
                    overflow:
                    TextOverflow.ellipsis,
                    maxLines: 1,
                    style: AppText.BodyText()
                        .copyWith(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight:
                      FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Divider(
            height: 1,
            color:
            Colors.grey.withOpacity(0.10),
          ),

          const SizedBox(height: 14),

          // ===================
          // METRICS
          // ===================

          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 360) {
                return Column(
                  children: [
                    _buildMetricTile(
                      title: AppLocalizations.of(context).currentStock,
                      value: _formatNumber(
                        product.currentStock,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildMetricTile(
                      title: AppLocalizations.of(context).minimumLevel,
                      value: _formatNumber(
                        product.minimumStockLevel,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _buildMetricTile(
                      title: AppLocalizations.of(context).stockValue,
                      value:
                      "৳${_formatNumber(product.stockValue)}",
                      isPrimary: true,
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    child: _buildMetricTile(
                      title: AppLocalizations.of(context).currentStock,
                      value: _formatNumber(
                        product.currentStock,
                      ),
                    ),
                  ),

                  Expanded(
                    child: _buildMetricTile(
                      title: AppLocalizations.of(context).minimumLevel,
                      value: _formatNumber(
                        product.minimumStockLevel,
                      ),
                    ),
                  ),

                  Expanded(
                    child: _buildMetricTile(
                      title: AppLocalizations.of(context).stockValue,
                      value:
                      "৳${_formatNumber(product.stockValue)}",
                      isPrimary: true,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // =========================
  // METRIC TILE
  // =========================

  Widget _buildMetricTile({
    required String title,
    required String value,
    bool isPrimary = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.BodyText().copyWith(
            color: Colors.grey.shade500,
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.BodyText().copyWith(
            fontWeight: isPrimary
                ? FontWeight.w700
                : FontWeight.w600,
            fontSize: 13,
            color: isPrimary
                ? color.primaryColor
                : Colors.black87,
          ),
        ),
      ],
    );
  }
}