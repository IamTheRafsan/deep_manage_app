import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Purchase/PurchaseBloc.dart';
import '../../Bloc/Purchase/PurchaseState.dart';
import '../../Bloc/Purchase/PurchaseEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'PurchaseDetailScreen.dart';

class ViewPurchaseScreen extends StatefulWidget {
  const ViewPurchaseScreen({super.key});

  @override
  State<ViewPurchaseScreen> createState() => _ViewPurchaseScreenState();
}

class _ViewPurchaseScreenState extends State<ViewPurchaseScreen> {
  bool _showDeleted = false;

  @override
  void initState() {
    super.initState();
    context.read<PurchaseBloc>().add(LoadPurchases(showDeleted: _showDeleted));
    context.read<UserBloc>().add(LoadUser(),);
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).purchases,
      body: BlocBuilder<PurchaseBloc, PurchaseState>(
        builder: (context, state) {
          if (state is PurchaseLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          } else if (state is PurchaseLoaded) {
            final purchases = state.purchases;

            if (purchases.isEmpty) {
              return _buildEmptyState(_showDeleted);
            }

            return Column(
              children: [
                if (_showDeleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.orange.shade50,
                    child: Row(
                      children: [
                        Icon(Icons.info, size: 16, color: Colors.orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(AppLocalizations.of(context).showingDeletedPurchases,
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
                      context.read<PurchaseBloc>().add(LoadPurchases(showDeleted: _showDeleted));
                    },
                    child: ResponsiveLayout.isMobile(context)
                        ? ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: purchases.length,
                            itemBuilder: (context, index) {
                              return _buildPurchaseCard(purchases[index]);
                            },
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(16),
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
          } else if (state is PurchaseError) {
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
                  Text(AppLocalizations.of(context).errorLoadingPurchases,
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
                      context.read<PurchaseBloc>().add(LoadPurchases(showDeleted: _showDeleted));
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noPurchasesAvailable),
          );
        },
      ),
    );
  }

  Widget _buildPurchaseCard(purchase) {
    return ViewCard(
      title: purchase.reference,
      subtitle: "Purchased By: ${purchase.purchasedByName}\n"
          "Total: \$${(purchase.totalAmount ?? 0).toStringAsFixed(2)}",
      icon: Icons.shopping_cart_outlined,
      dateText: purchase.purchaseDate ?? purchase.createdDate ?? '',
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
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
              showDeleted ? "No Deleted Purchases Found" : "No Purchases Found",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              showDeleted
                  ? "There are no deleted purchases to show"
                  : "Create your first purchase to get started",
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        )
    );
  }
}