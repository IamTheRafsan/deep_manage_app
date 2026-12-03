import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/TaxRate/TaxRateModel.dart';
import 'AddTaxRateScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewTaxRateScreen extends StatefulWidget {
  const ViewTaxRateScreen({super.key});

  @override
  State<ViewTaxRateScreen> createState() => _ViewTaxRateScreenState();
}

class _ViewTaxRateScreenState extends State<ViewTaxRateScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<TaxRateBloc>().add(LoadTaxRates());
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
        label: AppLocalizations.of(context).addTaxRate,
        screen: () => const AddTaxRateScreen(),
        onReturn: () => context.read<TaxRateBloc>().add(LoadTaxRates()),
      ),
      title: AppLocalizations.of(context).taxRates,
      body: BlocBuilder<TaxRateBloc, TaxRateState>(
        builder: (context, state) {
          if (state is TaxRateLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is TaxRateLoaded) {
            final List<TaxRateModel> allTaxRates = state.taxRates;
            final taxRates = _searchQuery.isEmpty
                ? allTaxRates
                : allTaxRates.where((t) => t.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: taxRates.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async => context.read<TaxRateBloc>().add(LoadTaxRates()),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: taxRates.length,
                                  itemBuilder: (context, index) => _buildCard(taxRates[index]),
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.6, crossAxisSpacing: 16, mainAxisSpacing: 16,
                                  ),
                                  itemCount: taxRates.length,
                                  itemBuilder: (context, index) => _buildCard(taxRates[index]),
                                ),
                        ),
                ),
              ],
            );
          } else if (state is TaxRateError) {
            return _buildErrorState(state.message);
          }
          return Center(child: Text(AppLocalizations.of(context).noTaxRatesAvailable));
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
          hintText: AppLocalizations.of(context).searchByTaxRateName,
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

  Widget _buildCard(TaxRateModel taxRate) {
    return ViewCard(
      title: taxRate.name,
      subtitle: "${AppLocalizations.of(context).lblRate}: ${taxRate.rate.toStringAsFixed(2)}%",
      icon: Icons.percent_outlined,
      dateText: taxRate.created_date ?? '',
      onTap: () {},
    );
  }

  Widget _buildErrorState(String message) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
      const SizedBox(height: 16),
      Text(AppLocalizations.of(context).errorLoadingTaxRates,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: () => context.read<TaxRateBloc>().add(LoadTaxRates()),
        child: Text(AppLocalizations.of(context).retry)),
    ]));
  }

  Widget _buildEmptyState() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(Icons.percent_outlined, size: 64, color: Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(AppLocalizations.of(context).noTaxRatesFound,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(AppLocalizations.of(context).createYourFirstTaxRateToGetStarted,
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
      const SizedBox(height: 24),
      ElevatedButton.icon(
        onPressed: () async {
          await Navigator.push(context, AppPageRoute(builder: (_) => const AddTaxRateScreen()));
          if (mounted) context.read<TaxRateBloc>().add(LoadTaxRates());
        },
        icon: const Icon(Icons.add),
        label: Text(AppLocalizations.of(context).addTaxRate)),
    ]));
  }
}
