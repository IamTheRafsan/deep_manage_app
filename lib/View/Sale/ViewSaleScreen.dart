import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import 'SaleDetailScreen.dart';

class ViewSaleScreen extends StatefulWidget {
  const ViewSaleScreen({super.key});

  @override
  State<ViewSaleScreen> createState() => _ViewSaleScreenState();
}

class _ViewSaleScreenState extends State<ViewSaleScreen> {
  bool _showDeleted = false;

  @override
  void initState() {
    super.initState();
    context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted));
    context.read<UserBloc>().add(LoadUser(),);
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: "Sales",
      body: BlocBuilder<SaleBloc, SaleState>(
        builder: (context, state) {
          if (state is SaleLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          } else if (state is SaleLoaded) {
            final sales = state.sales;

            if (sales.isEmpty) {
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
                          child: Text(
                            "Showing deleted sales",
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
                      context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted));
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: sales.length,
                      itemBuilder: (context, index) {
                        final sale = sales[index];

                        return ViewCard(
                          title: sale.reference,
                          subtitle:
                          "Sold By: ${sale.soldByName}\n"
                              "Total: \$${(sale.totalAmount ?? 0).toStringAsFixed(2)}",
                          icon: Icons.shopping_bag_outlined,
                          dateText: sale.saleDate ?? sale.createdDate ?? '',
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SaleDetailScreen(
                                  saleId: sale.id,
                                ),
                              ),
                            );
                            context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted));
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          } else if (state is SaleError) {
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
                  Text(
                    "Error Loading Sales",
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
                      context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted));
                    },
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          return const Center(
            child: Text("No sales available"),
          );
        },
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
              showDeleted ? "No Deleted Sales Found" : "No Sales Found",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              showDeleted
                  ? "There are no deleted sales to show"
                  : "Create your first sale to get started",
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