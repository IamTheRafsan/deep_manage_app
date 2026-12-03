import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:async';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/Product/ProductModel.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'BulkProductUploadScreen.dart';
import 'ProductDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Product/AddProductScreen.dart';

class ViewProductScreen extends StatefulWidget {
  const ViewProductScreen({super.key});

  @override
  State<ViewProductScreen> createState() => _ViewProductScreenState();
}

class _ViewProductScreenState extends State<ViewProductScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  /// True only while the user is typing and waiting for the debounce to fire.
  /// Used to show a subtle search-in-progress indicator WITHOUT replacing the list.
  bool _searchPending = false;

  /// The last successfully loaded products — kept alive so the list never
  /// disappears while a new search is in flight.
  List<ProductModel> _cachedProducts = [];

  /// True only on the very first load (no cached data yet).
  bool _initialLoad = true;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  void _fetchProducts() {
    context.read<ProductBloc>().add(
      LoadProduct(
        showDeleted: _showDeleted,
        searchQuery: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Show the search-pending indicator immediately on keystroke
    setState(() => _searchPending = true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      setState(() => _searchPending = false);
      context.read<ProductBloc>().add(
        LoadProduct(
          showDeleted: _showDeleted,
          searchQuery: query.trim().isEmpty ? null : query.trim(),
        ),
      );
    });
  }

  void _toggleDeletedView() {
    // Clear search when toggling trash mode for clean UX
    _searchController.clear();
    _debounce?.cancel();
    setState(() {
      _showDeleted = !_showDeleted;
      _searchPending = false;
      _cachedProducts = [];
      _initialLoad = true;
    });
    context.read<ProductBloc>().add(LoadProduct(showDeleted: _showDeleted));
  }

  Future<void> _confirmRestore(BuildContext context, ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppLocalizations.of(context).restoreProduct),
        content: Text('${AppLocalizations.of(context).restore} "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).restore),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<ProductBloc>().add(RestoreProduct(product.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addProduct,
        permission: 'CREATE_PRODUCT',
        screen: () => const AddProductScreen(),
        onReturn: () => context.read<ProductBloc>().add(LoadProduct(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).products,
      actions: [
        IconButton(
          icon: const Icon(Icons.upload_file_rounded),
          tooltip: AppLocalizations.of(context).bulkUploadProducts,
          onPressed: () => Navigator.push(
            context,
            AppPageRoute(builder: (_) => const BulkProductUploadScreen()),
          ),
        ),
      ],
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductRestored) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).productRestoredSuccessfully);
            context.read<ProductBloc>().add(LoadProduct(showDeleted: _showDeleted));
          }
          if (state is ProductLoaded) {
            // Cache the loaded products so the list never disappears during search
            setState(() {
              _cachedProducts = state.products;
              _initialLoad = false;
            });
          }
          if (state is ProductError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _initialLoad = false);
          }
        },
        builder: (context, state) {
          // Only show full-screen loader on first load when there's nothing to show
          if (state is ProductLoading && _initialLoad) {
            return const Center(child: CustomCircularIndicator());
          }

          // Error state with no cached data
          if (state is ProductError && _cachedProducts.isEmpty) {
            return _buildErrorState(state.message);
          }

          // Use cached products to always keep the list visible
          final products = _cachedProducts;
          final bool isRefreshing = state is ProductLoading;

          return Column(
            children: [
              _buildSearchBar(isRefreshing: isRefreshing || _searchPending),
              if (_showDeleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.orange.shade50,
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.orange.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).showingDeletedProducts,
                          style: TextStyle(
                            color: Colors.orange.shade800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: products.isEmpty
                    ? (isRefreshing || _searchPending)
                        // Searching — show subtle shimmer/loading instead of empty state
                        ? _buildSearchingPlaceholder()
                        : _buildEmptyState(_showDeleted)
                    : RefreshIndicator(
                        onRefresh: () async {
                          context.read<ProductBloc>().add(
                            LoadProduct(
                              showDeleted: _showDeleted,
                              searchQuery: _searchController.text.trim().isEmpty
                                  ? null
                                  : _searchController.text.trim(),
                            ),
                          );
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  key: ValueKey(products.length),
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: products.length,
                                  itemBuilder: (context, index) =>
                                      _buildProductCard(products[index]),
                                )
                              : GridView.builder(
                                  key: ValueKey(products.length),
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: ResponsiveLayout.isDesktop(context) ? 3 : 2.5,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                                  itemCount: products.length,
                                  itemBuilder: (context, index) =>
                                      _buildProductCard(products[index]),
                                ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar({required bool isRefreshing}) {
    return Container(
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        border: Border(bottom: BorderSide(color: color.borderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).searchByNameOrCode,
                hintStyle: TextStyle(color: color.textSecondaryColor, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: color.primaryColor),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: color.textSecondaryColor),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: color.backgroundColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color.primaryColor, width: 1.5),
                ),
              ),
            ),
          ),
          // Thin linear indicator — shows only while debounce is pending or API is loading
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: isRefreshing ? 3 : 0,
            child: isRefreshing
                ? LinearProgressIndicator(
                    backgroundColor: color.borderColor,
                    valueColor: AlwaysStoppedAnimation<Color>(color.primaryColor),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  /// Shown when a search is in progress but there are no cached results yet
  Widget _buildSearchingPlaceholder() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 40),
          CustomCircularIndicator(),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).searchingProducts,
            style: AppTextStyles.body.copyWith(color: color.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(ProductModel product) {
    if (_showDeleted) {
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shopping_bag_outlined, color: Colors.red.shade400),
          ),
          title: Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${AppLocalizations.of(context).lblCode}: ${product.code} | ${AppLocalizations.of(context).price}: ${product.price}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color.textMuted, fontSize: 12),
          ),
          trailing: TextButton.icon(
            icon: const Icon(Icons.restore, size: 18),
            label: Text(AppLocalizations.of(context).restore),
            style: TextButton.styleFrom(foregroundColor: Colors.green.shade700),
            onPressed: () => _confirmRestore(context, product),
          ),
        ),
      );
    }

    return ViewCard(
      title: product.name,
      subtitle: "${AppLocalizations.of(context).lblCode}: ${product.code}\n${AppLocalizations.of(context).price}: ৳${product.price} | ${AppLocalizations.of(context).lblStock}: ${product.stock}",
      icon: Icons.shopping_bag_rounded,
      dateText: "${AppLocalizations.of(context).lblCreated}: ${product.created_date}",
      onTap: () {
        Navigator.push(
          context,
          AppPageRoute(
            builder: (_) => ProductDetailScreen(productId: product.id),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).errorLoadingProducts,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: color.textMuted),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<ProductBloc>().add(LoadProduct(showDeleted: _showDeleted));
            },
            child: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool showDeleted) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              showDeleted ? Icons.delete_outline : Icons.shopping_bag_outlined,
              size: 64,
              color: showDeleted ? Colors.red : Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            showDeleted
                ? (_searchController.text.isNotEmpty
                    ? AppLocalizations.of(context).noDeletedProductsMatchSearch
                    : AppLocalizations.of(context).noDeletedProductsFound)
                : (_searchController.text.isNotEmpty
                    ? AppLocalizations.of(context).noProductsMatchSearch
                    : AppLocalizations.of(context).noProductsFound),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            showDeleted
                ? AppLocalizations.of(context).noDeletedProductsToShow
                : (_searchController.text.isNotEmpty
                    ? AppLocalizations.of(context).tryDifferentSearchTerm
                    : AppLocalizations.of(context).createYourFirstProductToGetStarted),
            style: TextStyle(color: color.textMuted, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          if (_searchController.text.isNotEmpty) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
              },
              icon: const Icon(Icons.clear),
              label: Text(AppLocalizations.of(context).clearSearch),
            ),
          ]
        ],
      ),
    );
  }
}
