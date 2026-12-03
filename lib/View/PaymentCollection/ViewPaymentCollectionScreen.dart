import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionBloc.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionState.dart';
import '../../Bloc/PaymentCollection/PaymentCollectionEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/PaymentCollection/PaymentCollectionModel.dart';
import 'AddPaymentCollectionScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewPaymentCollectionScreen extends StatefulWidget {
  const ViewPaymentCollectionScreen({super.key});

  @override
  State<ViewPaymentCollectionScreen> createState() =>
      _ViewPaymentCollectionScreenState();
}

class _ViewPaymentCollectionScreenState
    extends State<ViewPaymentCollectionScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PaymentCollectionBloc>().add(LoadPaymentCollections());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addCollection,
        screen: () => const AddPaymentCollectionScreen(),
        onReturn: () => context.read<PaymentCollectionBloc>().add(LoadPaymentCollections()),
      ),
      title: AppLocalizations.of(context).paymentCollections,
      body: BlocBuilder<PaymentCollectionBloc, PaymentCollectionState>(
        builder: (context, state) {
          if (state is PaymentCollectionLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is PaymentCollectionLoaded) {
            final List<PaymentCollectionModel> collections =
                state.paymentCollections;

            if (collections.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context
                    .read<PaymentCollectionBloc>()
                    .add(LoadPaymentCollections());
              },
              child: ResponsiveLayout.isMobile(context)
                  ? ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                      itemCount: collections.length,
                      itemBuilder: (context, index) =>
                          _buildCard(collections[index]),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            ResponsiveLayout.isDesktop(context) ? 3 : 2,
                        childAspectRatio: 2.4,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: collections.length,
                      itemBuilder: (context, index) =>
                          _buildCard(collections[index]),
                    ),
            );
          } else if (state is PaymentCollectionError) {
            return _buildErrorState(state.message);
          }

          return Center(child: Text(AppLocalizations.of(context).noPaymentCollectionsAvailable));
        },
      ),
    );
  }

  Widget _buildCard(PaymentCollectionModel collection) {
    final parts = <String>[
      "${AppLocalizations.of(context).amount}: ${collection.amount.toStringAsFixed(2)}",
      if ((collection.paymentTypeName ?? '').isNotEmpty)
        "Via: ${collection.paymentTypeName}",
      if ((collection.saleReference ?? '').isNotEmpty)
        "${AppLocalizations.of(context).lblSaleRef}: ${collection.saleReference}",
    ];
    return ViewCard(
      title: collection.reference,
      subtitle: parts.join('\n'),
      icon: Icons.payments_outlined,
      dateText: collection.collectionDate ?? collection.created_date ?? '',
      onTap: () {},
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context).errorLoadingPaymentCollections,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: color.textMuted)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context
                .read<PaymentCollectionBloc>()
                .add(LoadPaymentCollections()),
            child: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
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
            child: Icon(Icons.payments_outlined,
                size: 64, color: Theme.of(context).primaryColor),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).noPaymentCollections,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).recordYourFirstPaymentCollectionToGetStarted,
            style: TextStyle(color: color.textMuted, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                AppPageRoute(
                    builder: (_) => const AddPaymentCollectionScreen()),
              );
              if (mounted) {
                context
                    .read<PaymentCollectionBloc>()
                    .add(LoadPaymentCollections());
              }
            },
            icon: const Icon(Icons.add),
            label: Text(AppLocalizations.of(context).addCollection),
          ),
        ],
      ),
    );
  }
}
