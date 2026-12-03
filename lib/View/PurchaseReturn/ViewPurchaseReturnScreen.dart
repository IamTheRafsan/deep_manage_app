import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:async';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnBloc.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnEvent.dart';
import '../../Bloc/PurchaseReturn/PurchaseReturnState.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/PurchaseReturn/PurchaseReturnModel.dart';
import 'AddPurchaseReturnScreen.dart';
import 'PurchaseReturnDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class ViewPurchaseReturnScreen extends StatefulWidget {
  const ViewPurchaseReturnScreen({super.key});

  @override
  State<ViewPurchaseReturnScreen> createState() => _ViewPurchaseReturnScreenState();
}

class _ViewPurchaseReturnScreenState extends State<ViewPurchaseReturnScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _searchPending = false;
  List<PurchaseReturnModel> _cachedReturns = [];
  bool _initialLoad = true;

  @override
  void initState() {
    super.initState();
    context.read<PurchaseReturnBloc>().add(LoadPurchaseReturns());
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
      context.read<PurchaseReturnBloc>().add(
        LoadPurchaseReturns(
          searchQuery: query.trim().isEmpty ? null : query.trim(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addPurchaseReturn,
        permission: 'CREATE_PURCHASE',
        screen: () => const AddPurchaseReturnScreen(),
        onReturn: () => context.read<PurchaseReturnBloc>().add(LoadPurchaseReturns()),
      ),
      title: AppLocalizations.of(context).purchaseReturns,
      body: BlocConsumer<PurchaseReturnBloc, PurchaseReturnState>(
        listener: (context, state) {
          if (state is PurchaseReturnLoaded) {
            setState(() {
              _cachedReturns = state.purchaseReturns;
              _initialLoad = false;
            });
          }
          if (state is PurchaseReturnError) {
            setState(() => _initialLoad = false);
          }
        },
        builder: (context, state) {
          if (state is PurchaseReturnLoading && _initialLoad) {
            return const Center(child: CustomCircularIndicator());
          }

          final returns = _cachedReturns;
          final bool isRefreshing = state is PurchaseReturnLoading;

          return Column(
            children: [
              _buildSearchBar(isRefreshing: isRefreshing || _searchPending),
              Expanded(
                child: returns.isEmpty
                    ? (isRefreshing || _searchPending)
                        ? const Center(child: CustomCircularIndicator())
                        : _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () async {
                          context.read<PurchaseReturnBloc>().add(
                            LoadPurchaseReturns(
                              searchQuery: _searchController.text.trim().isEmpty
                                  ? null
                                  : _searchController.text.trim(),
                            ),
                          );
                        },
                        child: ResponsiveLayout.isMobile(context)
                            ? ListView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                itemCount: returns.length,
                                itemBuilder: (context, index) => _buildCard(returns[index]),
                              )
                            : GridView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                  childAspectRatio: 2.2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                                itemCount: returns.length,
                                itemBuilder: (context, index) => _buildCard(returns[index]),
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

  Widget _buildCard(PurchaseReturnModel model) {
    return ViewCard(
      title: model.reference ?? "Unknown",
      subtitle: "${AppLocalizations.of(context).amount}: ৳${model.totalReturnAmount?.toStringAsFixed(2) ?? '0.00'}\n${AppLocalizations.of(context).lblQty}: ${model.totalReturnQuantity?.toStringAsFixed(2) ?? '0'}",
      icon: Icons.assignment_return_outlined,
      dateText: model.returnDate ?? '',
      onTap: () async {
        await Navigator.push(
          context,
          AppPageRoute(
            builder: (_) => PurchaseReturnDetailScreen(id: model.id!),
          ),
        );
        if (mounted) {
          context.read<PurchaseReturnBloc>().add(LoadPurchaseReturns());
        }
      },
    );
  }

  Widget _buildEmptyState() {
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
            child: Icon(Icons.assignment_return_outlined, size: 64, color: Theme.of(context).primaryColor),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).noPurchaseReturns, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).purchaseReturnsWillAppearHere, style: TextStyle(color: color.textMuted, fontSize: 16)),
        ],
      ),
    );
  }
}
