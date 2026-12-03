import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentBloc.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentState.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/StockAdjustment/StockAdjustmentModel.dart';
import 'StockAdjustmentDetailScreen.dart';
import 'AddStockAdjustmentScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewStockAdjustmentScreen extends StatefulWidget {
  const ViewStockAdjustmentScreen({super.key});

  @override
  State<ViewStockAdjustmentScreen> createState() => _ViewStockAdjustmentScreenState();
}

class _ViewStockAdjustmentScreenState extends State<ViewStockAdjustmentScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<StockAdjustmentBloc>().add(LoadStockAdjustments());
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
        label: AppLocalizations.of(context).addStockAdjustment,
        permission: 'CREATE_STOCK',
        screen: () => const AddStockAdjustmentScreen(),
        onReturn: () => context.read<StockAdjustmentBloc>().add(LoadStockAdjustments()),
      ),
      title: AppLocalizations.of(context).stockAdjustments,
      body: BlocBuilder<StockAdjustmentBloc, StockAdjustmentState>(
        builder: (context, state) {
          if (state is StockAdjustmentLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is StockAdjustmentLoaded) {
            final List<StockAdjustmentModel> allAdjustments = state.stockAdjustments;
            final adjustments = _searchQuery.isEmpty
                ? allAdjustments
                : allAdjustments.where((a) =>
                    a.reference.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (a.warehouseName ?? '').toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: adjustments.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async => context.read<StockAdjustmentBloc>().add(LoadStockAdjustments()),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: adjustments.length,
                                  itemBuilder: (context, index) => _buildCard(adjustments[index]),
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.4, crossAxisSpacing: 16, mainAxisSpacing: 16,
                                  ),
                                  itemCount: adjustments.length,
                                  itemBuilder: (context, index) => _buildCard(adjustments[index]),
                                ),
                        ),
                ),
              ],
            );
          } else if (state is StockAdjustmentError) {
            return _buildErrorState(state.message);
          }
          return Center(child: Text(AppLocalizations.of(context).noStockAdjustmentsAvailable));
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
          hintText: AppLocalizations.of(context).searchByReferenceOrWarehouse,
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

  Widget _buildCard(StockAdjustmentModel adjustment) {
    final parts = <String>[
      "Type: ${adjustment.adjustmentType}",
      "${AppLocalizations.of(context).items}: ${adjustment.stockItems.length}",
      if ((adjustment.warehouseName ?? '').isNotEmpty) "Warehouse: ${adjustment.warehouseName}",
    ];
    return ViewCard(
      title: adjustment.reference,
      subtitle: parts.join('\n'),
      icon: Icons.tune_outlined,
      dateText: adjustment.adjustedByName ?? '',
      onTap: () async {
        await Navigator.push(context, AppPageRoute(
          builder: (_) => StockAdjustmentDetailScreen(stockAdjustmentId: adjustment.id),
        ));
        if (mounted) context.read<StockAdjustmentBloc>().add(LoadStockAdjustments());
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
      const SizedBox(height: 16),
      Text(AppLocalizations.of(context).errorLoadingStockAdjustments,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: () => context.read<StockAdjustmentBloc>().add(LoadStockAdjustments()),
        child: Text(AppLocalizations.of(context).retry)),
    ]));
  }

  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.tune_outlined, size: 64, color: Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(AppLocalizations.of(context).noStockAdjustments,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(AppLocalizations.of(context).stockAdjustmentsWillAppearHere,
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
    ]));
  }
}
