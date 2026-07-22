import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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

class ViewPurchaseReturnScreen extends StatefulWidget {
  const ViewPurchaseReturnScreen({super.key});

  @override
  State<ViewPurchaseReturnScreen> createState() => _ViewPurchaseReturnScreenState();
}

class _ViewPurchaseReturnScreenState extends State<ViewPurchaseReturnScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PurchaseReturnBloc>().add(LoadPurchaseReturns());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).purchaseReturns,
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddPurchaseReturnScreen()),
            );
            if (mounted) {
              context.read<PurchaseReturnBloc>().add(LoadPurchaseReturns());
            }
          },
        ),
      ],
      body: BlocBuilder<PurchaseReturnBloc, PurchaseReturnState>(
        builder: (context, state) {
          if (state is PurchaseReturnLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is PurchaseReturnLoaded) {
            final returns = state.purchaseReturns;
            if (returns.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<PurchaseReturnBloc>().add(LoadPurchaseReturns());
              },
              child: ResponsiveLayout.isMobile(context)
                  ? ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: returns.length,
                      itemBuilder: (context, index) => _buildCard(returns[index]),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: returns.length,
                      itemBuilder: (context, index) => _buildCard(returns[index]),
                    ),
            );
          } else if (state is PurchaseReturnError) {
            return Center(child: Text(state.message, style: const TextStyle(color: Colors.red)));
          }
          return Center(child: Text(AppLocalizations.of(context).noPurchaseReturnsAvailable));
        },
      ),
    );
  }

  Widget _buildCard(PurchaseReturnModel model) {
    return ViewCard(
      title: model.reference ?? "Unknown",
      subtitle: "Amount: ৳${model.totalReturnAmount?.toStringAsFixed(2) ?? '0.00'}\nQty: ${model.totalReturnQuantity?.toStringAsFixed(2) ?? '0'}",
      icon: Icons.assignment_return_outlined,
      dateText: model.returnDate ?? '',
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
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
          Text(AppLocalizations.of(context).purchaseReturnsWillAppearHere, style: TextStyle(color: Colors.grey[600], fontSize: 16)),
        ],
      ),
    );
  }
}
