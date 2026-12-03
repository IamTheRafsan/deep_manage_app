import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:deep_manage_app/Styles/Color.dart';

import '../../Bloc/SaleReturn/SaleReturnBloc.dart';
import '../../Bloc/SaleReturn/SaleReturnEvent.dart';
import '../../Bloc/SaleReturn/SaleReturnState.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'SaleReturnDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/SaleReturn/AddSaleReturnScreen.dart';

class ViewSaleReturnScreen extends StatefulWidget {
  const ViewSaleReturnScreen({super.key});

  @override
  State<ViewSaleReturnScreen> createState() => _ViewSaleReturnScreenState();
}

class _ViewSaleReturnScreenState extends State<ViewSaleReturnScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<SaleReturnBloc>().add(LoadSaleReturns());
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
        label: AppLocalizations.of(context).addSaleReturn,
        permission: 'CREATE_SALE',
        screen: () => const AddSaleReturnScreen(),
        onReturn: () => context.read<SaleReturnBloc>().add(LoadSaleReturns()),
      ),
      title: AppLocalizations.of(context).saleReturns,
      body: BlocBuilder<SaleReturnBloc, SaleReturnState>(
        builder: (context, state) {
          if (state is SaleReturnLoading) {
            return const Center(child: CustomCircularIndicator());
          }

          if (state is SaleReturnLoaded) {
            final allReturns = state.saleReturns;
            final saleReturns = _searchQuery.isEmpty
                ? allReturns
                : allReturns.where((r) =>
                    r.reference.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (r.saleReference ?? '').toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: saleReturns.isEmpty
                      ? _emptyState()
                      : RefreshIndicator(
                          onRefresh: () async => context.read<SaleReturnBloc>().add(LoadSaleReturns()),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: saleReturns.length,
                                  itemBuilder: (context, index) {
                                    final saleReturn = saleReturns[index];
                                    return ViewCard(
                                      title: saleReturn.reference,
                                      subtitle: "${AppLocalizations.of(context).lblSaleRef}: ${saleReturn.saleReference ?? saleReturn.saleId}\n${AppLocalizations.of(context).amount}: ৳ ${saleReturn.totalReturnAmount.toStringAsFixed(2)}",
                                      icon: Icons.assignment_return_outlined,
                                      dateText: saleReturn.returnDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => SaleReturnDetailScreen(saleReturnId: saleReturn.id),
                                        ));
                                        context.read<SaleReturnBloc>().add(LoadSaleReturns());
                                      },
                                    );
                                  },
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.2, crossAxisSpacing: 16, mainAxisSpacing: 16,
                                  ),
                                  itemCount: saleReturns.length,
                                  itemBuilder: (context, index) {
                                    final saleReturn = saleReturns[index];
                                    return ViewCard(
                                      title: saleReturn.reference,
                                      subtitle: "${AppLocalizations.of(context).lblSaleRef}: ${saleReturn.saleReference ?? saleReturn.saleId}\n${AppLocalizations.of(context).amount}: ৳ ${saleReturn.totalReturnAmount.toStringAsFixed(2)}",
                                      icon: Icons.assignment_return_outlined,
                                      dateText: saleReturn.returnDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => SaleReturnDetailScreen(saleReturnId: saleReturn.id),
                                        ));
                                        context.read<SaleReturnBloc>().add(LoadSaleReturns());
                                      },
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            );
          }

          if (state is SaleReturnError) {
            return Center(child: Text(state.message));
          }

          return Center(child: Text(AppLocalizations.of(context).noSaleReturnsAvailable));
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
          hintText: AppLocalizations.of(context).searchByReferenceOrSaleReference,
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

  Widget _emptyState() {
    return Center(child: Text(AppLocalizations.of(context).noSaleReturnsFound));
  }
}