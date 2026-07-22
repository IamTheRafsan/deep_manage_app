import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:async';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Model/Product/ProductModel.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'ProductDetailScreen.dart';

class ViewProductScreen extends StatefulWidget {
  const ViewProductScreen({super.key});

  @override
  State<ViewProductScreen> createState() => _ViewProductScreenState();
}

class _ViewProductScreenState extends State<ViewProductScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(LoadProduct(showDeleted: _showDeleted));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<ProductBloc>().add(
        LoadProduct(
          showDeleted: _showDeleted,
          searchQuery: query.trim().isEmpty ? null : query.trim(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).products,
      actions: [
        IconButton(
          icon: Icon(_showDeleted ? Icons.restore_from_trash : Icons.delete_outline),
          tooltip: _showDeleted ? 'Show Active Products' : 'Show Deleted Products',
          onPressed: () {
            setState(() {
              _showDeleted = !_showDeleted;
            });
            context.read<ProductBloc>().add(
              LoadProduct(
                showDeleted: _showDeleted,
                searchQuery: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
              ),
            );
          },
        )
      ],
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state is ProductLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is ProductLoaded) {
            final List<ProductModel> products = state.products;

            if (products.isEmpty) {
              return _buildEmptyState(_showDeleted);
            }

            return Column(
              children: [
                _buildSearchBar(),
                if (_showDeleted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    color: Colors.orange.shade50,
                    child: Row(
                      children: [
                        Icon(Icons.info, size: 16, color: Colors.orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(AppLocalizations.of(context).showingDeletedProducts,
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
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<ProductBloc>().add(
                        LoadProduct(showDeleted: _showDeleted),
                      );
                    },
                    child: ResponsiveLayout.isMobile(context)
                        ? ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              return _buildProductCard(products[index]);
                            },
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      ResponsiveLayout.isDesktop(context)
                                      ? 3
                                      : 2,
                                  childAspectRatio:
                                      ResponsiveLayout.isDesktop(context)
                                      ? 3
                                      : 2.5,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              return _buildProductCard(products[index]);
                            },
                          ),
                  ),
                ),
              ],
            );
          } else if (state is ProductError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade300,
                  ),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).errorLoadingProducts,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProductBloc>().add(
                        LoadProduct(showDeleted: _showDeleted),
                      );
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(child: Text(AppLocalizations.of(context).noProductsAvailable));
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        border: Border(bottom: BorderSide(color: color.borderColor)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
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
    );
  }

  Widget _buildProductCard(ProductModel product) {
    // Determine status color
    Color statusColor;
    switch (product.status) {
      case 'ACTIVE':
        statusColor = Colors.green;
        break;
      case 'INACTIVE':
        statusColor = Colors.orange;
        break;
      case 'DISCONTINUED':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return ViewCard(
      title: product.name,
      subtitle: "Code: ${product.code} | Price: ${product.price}",
      icon: Icons.shopping_bag_rounded,
      dateText: "Created: ${product.created_date}",
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: product.id),
          ),
        );
      },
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
              color: Theme.of(context).primaryColor.withOpacity(0.1),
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
            showDeleted ? "No Deleted Products Found" : "No Products Found",
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            showDeleted
                ? "There are no deleted products to show"
                : "Create your first product to get started",
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
