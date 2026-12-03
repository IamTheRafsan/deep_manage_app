import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:async';
import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Purchase/PurchaseBloc.dart';
import '../../Bloc/Purchase/PurchaseState.dart';
import '../../Bloc/Purchase/PurchaseEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/Purchase/PurchaseModel.dart';
import 'PurchaseDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Purchase/AddPurchaseScreen.dart';

class ViewPurchaseScreen extends StatefulWidget {
  const ViewPurchaseScreen({super.key});

  @override
  State<ViewPurchaseScreen> createState() => _ViewPurchaseScreenState();
}

class _ViewPurchaseScreenState extends State<ViewPurchaseScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _searchPending = false;
  List<PurchaseModel> _cachedPurchases = [];
  bool _initialLoad = true;

  @override
  void initState() {
    super.initState();
    context.read<PurchaseBloc>().add(LoadPurchases(showDeleted: _showDeleted));
    context.read<UserBloc>().add(LoadUser());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() => _searchPending = true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      setState(() => _searchPending = false);
      context.read<PurchaseBloc>().add(
        LoadPurchases(
          showDeleted: _showDeleted,
          searchQuery: query.trim().isEmpty ? null : query.trim(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addPurchase,
        permission: 'CREATE_PURCHASE',
        screen: () => const AddPurchaseScreen(),
        onReturn: () => context.read<PurchaseBloc>().add(LoadPurchases(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).purchases,
      body: BlocConsumer<PurchaseBloc, PurchaseState>(
        listener: (context, state) {
          if (state is PurchaseLoaded) {
            setState(() {
              _cachedPurchases = state.purchases;
              _initialLoad = false;
            });
          }
          if (state is PurchaseError) {
            setState(() => _initialLoad = false);
          }
        },
        builder: (context, state) {
          if (state is PurchaseLoading && _initialLoad) {
            return const Center(child: CustomCircularIndicator());
          }

          final purchases = _cachedPurchases;
          final bool isRefreshing = state is PurchaseLoading;

          return Column(
            children: [
              _buildSearchBar(isRefreshing: isRefreshing || _searchPending),
              if (_showDeleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.orange.shade50,
                  child: Row(
                    children: [
                      Icon(Icons.info, size: 16, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).showingDeletedPurchases,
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
                child: purchases.isEmpty
                    ? (isRefreshing || _searchPending)
                        ? const Center(child: CustomCircularIndicator())
                        : _buildEmptyState(_showDeleted)
                    : RefreshIndicator(
                        onRefresh: () async {
                          context.read<PurchaseBloc>().add(
                            LoadPurchases(
                              showDeleted: _showDeleted,
                              searchQuery: _searchController.text.trim().isEmpty
                                  ? null
                                  : _searchController.text.trim(),
                            ),
                          );
                        },
                        child: ResponsiveLayout.isMobile(context)
                            ? ListView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                itemCount: purchases.length,
                                itemBuilder: (context, index) {
                                  return _buildPurchaseCard(purchases[index]);
                                },
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                  childAspectRatio: ResponsiveLayout.isDesktop(context) ? 3 : 2.5,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                                itemCount: purchases.length,
                                itemBuilder: (context, index) {
                                  return _buildPurchaseCard(purchases[index]);
                                },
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
          if (isRefreshing)
            const LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              color: color.primaryColor,
              minHeight: 2,
            )
          else
            const SizedBox(height: 2),
        ],
      ),
    );
  }

  Widget _buildPurchaseCard(PurchaseModel purchase) {
    return ViewCard(
      title: purchase.reference,
      subtitle: "${AppLocalizations.of(context).purchasedBy}: ${purchase.purchasedByName}\n"
          "${AppLocalizations.of(context).lblTotal}: ৳${(purchase.totalAmount ?? 0).toStringAsFixed(2)}",
      icon: Icons.shopping_cart_outlined,
      dateText: purchase.purchaseDate ?? purchase.createdDate ?? '',
      onTap: () async {
        await Navigator.push(
          context,
          AppPageRoute(
            builder: (_) => PurchaseDetailScreen(
              purchaseId: purchase.id,
            ),
          ),
        );
        context.read<PurchaseBloc>().add(LoadPurchases(showDeleted: _showDeleted));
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
              showDeleted ? Icons.delete_outline : Icons.shopping_cart_outlined,
              size: 64,
              color: showDeleted ? Colors.red : Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            showDeleted
                ? AppLocalizations.of(context).noDeletedPurchasesFound
                : AppLocalizations.of(context).noPurchasesFound,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            showDeleted
                ? AppLocalizations.of(context).noDeletedPurchasesToShow
                : AppLocalizations.of(context).createYourFirstPurchaseToGetStarted,
            style: TextStyle(
              color: color.textMuted,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}