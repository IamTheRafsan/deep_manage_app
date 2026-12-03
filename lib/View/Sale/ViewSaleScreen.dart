import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/User/UserBloc.dart';
import 'package:deep_manage_app/Bloc/User/UserEvent.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Service/FileExportService.dart';
import 'SaleDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Sale/AddSaleScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewSaleScreen extends StatefulWidget {
  const ViewSaleScreen({super.key});

  @override
  State<ViewSaleScreen> createState() => _ViewSaleScreenState();
}

class _ViewSaleScreenState extends State<ViewSaleScreen> {
  bool _showDeleted = false;
  bool _exporting = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted));
    context.read<UserBloc>().add(LoadUser());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportCsv() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final bytes = await context.read<SaleBloc>().saleRepository.exportSalesCsv();
      await FileExportService.saveAndShare(bytes: bytes, fileName: 'sales.csv', mimeType: 'text/csv');
      if (mounted) SuccessSnackBar.show(context, message: AppLocalizations.of(context).salesExported);
    } catch (e) {
      if (mounted) WarningSnackBar.show(context, message: "Export failed: $e");
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addSale,
        permission: 'CREATE_SALE',
        screen: () => const AddSaleScreen(),
        onReturn: () => context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).sales,
      actions: [
        IconButton(
          tooltip: AppLocalizations.of(context).exportCsv,
          icon: _exporting
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.download_outlined),
          onPressed: _exporting ? null : _exportCsv,
        ),
      ],
      body: BlocBuilder<SaleBloc, SaleState>(
        builder: (context, state) {
          if (state is SaleLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is SaleLoaded) {
            final allSales = state.sales;
            final sales = _searchQuery.isEmpty
                ? allSales
                : allSales.where((s) =>
                    s.reference.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (s.soldByName ?? '').toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                if (_showDeleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.orange.shade50,
                    child: Row(children: [
                      Icon(Icons.info, size: 16, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(child: Text(AppLocalizations.of(context).showingDeletedSales,
                        style: TextStyle(color: Colors.orange.shade800, fontSize: 12))),
                    ]),
                  ),
                Expanded(
                  child: sales.isEmpty
                      ? _buildEmptyState(_showDeleted)
                      : RefreshIndicator(
                          onRefresh: () async => context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted)),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: sales.length,
                                  itemBuilder: (context, index) => _buildSaleCard(sales[index]),
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: ResponsiveLayout.isDesktop(context) ? 3 : 2.5,
                                    crossAxisSpacing: 16, mainAxisSpacing: 16,
                                  ),
                                  itemCount: sales.length,
                                  itemBuilder: (context, index) => _buildSaleCard(sales[index]),
                                ),
                        ),
                ),
              ],
            );
          } else if (state is SaleError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context).errorLoadingSales,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(state.message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted)),
                child: Text(AppLocalizations.of(context).retry)),
            ]));
          }
          return Center(child: Text(AppLocalizations.of(context).noSalesAvailable));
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
          hintText: AppLocalizations.of(context).searchByReferenceOrSoldBy,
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

  Widget _buildSaleCard(sale) {
    return ViewCard(
      title: sale.reference,
      subtitle: "${AppLocalizations.of(context).soldBy}: ${sale.soldByName}\n${AppLocalizations.of(context).lblTotal}: ৳${(sale.totalAmount ?? 0).toStringAsFixed(2)}",
      icon: Icons.shopping_bag_outlined,
      dateText: sale.saleDate ?? sale.createdDate ?? '',
      onTap: () async {
        await Navigator.push(context, AppPageRoute(builder: (_) => SaleDetailScreen(saleId: sale.id)));
        context.read<SaleBloc>().add(LoadSales(showDeleted: _showDeleted));
      },
    );
  }

  Widget _buildEmptyState(bool showDeleted) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(showDeleted ? Icons.delete_outline : Icons.shopping_bag_outlined, size: 64,
          color: showDeleted ? Colors.red : Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(
        showDeleted
            ? AppLocalizations.of(context).noDeletedSalesFound
            : AppLocalizations.of(context).noSalesFound,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(
        showDeleted
            ? AppLocalizations.of(context).noDeletedSalesToShow
            : AppLocalizations.of(context).createYourFirstSaleToGetStarted,
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
    ]));
  }
}