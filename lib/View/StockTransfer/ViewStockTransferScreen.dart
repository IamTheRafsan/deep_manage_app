import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockTransfer/StockTransferBloc.dart';
import '../../Bloc/StockTransfer/StockTransferEvent.dart';
import '../../Bloc/StockTransfer/StockTransferState.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/StockTransfer/StockTransferModel.dart';
import 'AddStockTransferScreen.dart';
import 'StockTransferDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewStockTransferScreen extends StatefulWidget {
  const ViewStockTransferScreen({super.key});

  @override
  State<ViewStockTransferScreen> createState() => _ViewStockTransferScreenState();
}

class _ViewStockTransferScreenState extends State<ViewStockTransferScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<StockTransferBloc>().add(LoadStockTransfers());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addStockTransfer,
        permission: 'CREATE_STOCK',
        premium: true,
        screen: () => const AddStockTransferScreen(),
        onReturn: () => context.read<StockTransferBloc>().add(LoadStockTransfers()),
      ),
      title: AppLocalizations.of(context).stockTransfers,
      body: BlocBuilder<StockTransferBloc, StockTransferState>(
        builder: (context, state) {
          if (state is StockTransferLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is StockTransferLoaded) {
            final List<StockTransferModel> allTransfers = state.stockTransfers;
            final transfers = _searchQuery.isEmpty
                ? allTransfers
                : allTransfers.where((t) =>
                    (t.reference ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (t.fromWarehouseName ?? '').toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (t.toOutletName ?? '').toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: transfers.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async => context.read<StockTransferBloc>().add(LoadStockTransfers()),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: transfers.length,
                                  itemBuilder: (context, index) => _buildCard(transfers[index]),
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.4, crossAxisSpacing: 16, mainAxisSpacing: 16,
                                  ),
                                  itemCount: transfers.length,
                                  itemBuilder: (context, index) => _buildCard(transfers[index]),
                                ),
                        ),
                ),
              ],
            );
          } else if (state is StockTransferError) {
            return _buildErrorState(state.message);
          }
          return Center(child: Text(AppLocalizations.of(context).noStockTransfersAvailable));
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: Colors.white,
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val.trim()),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context).searchByReferenceWarehouseOrOutlet,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _searchController.clear(); setState(() => _searchQuery = ''); })
              : null,
          filled: true, fillColor: color.divider,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color.inputBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: color.inputBorder)),
        ),
      ),
    );
  }

  Widget _buildCard(StockTransferModel transfer) {
    return ViewCard(
      title: transfer.reference ?? '',
      subtitle: "${AppLocalizations.of(context).lblFrom}: ${transfer.fromWarehouseName}\n${AppLocalizations.of(context).lblTo}: ${transfer.toOutletName}\n${AppLocalizations.of(context).items}: ${transfer.items.length}",
      icon: Icons.local_shipping_outlined,
      dateText: transfer.transferDate ?? '',
      onTap: () async {
        await Navigator.push(context, AppPageRoute(
          builder: (_) => StockTransferDetailScreen(stockTransferId: transfer.id),
        ));
        if (mounted) context.read<StockTransferBloc>().add(LoadStockTransfers());
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
      const SizedBox(height: 16),
      Text(AppLocalizations.of(context).errorLoadingStockTransfers,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: () => context.read<StockTransferBloc>().add(LoadStockTransfers()),
        child: Text(AppLocalizations.of(context).retry)),
    ]));
  }

  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.local_shipping_outlined, size: 64, color: Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(AppLocalizations.of(context).noStockTransfers,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(AppLocalizations.of(context).stockTransfersWillAppearHere,
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
    ]));
  }
}
