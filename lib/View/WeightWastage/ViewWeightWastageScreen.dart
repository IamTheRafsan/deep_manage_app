import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/WeightWastage/WeightWastageBloc.dart';
import '../../Bloc/WeightWastage/WeightWastageState.dart';
import '../../Bloc/WeightWastage/WeightWastageEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'WeightWastageDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/WeightWastage/WeightWastageScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewWeightWastageScreen extends StatefulWidget {
  const ViewWeightWastageScreen({super.key});

  @override
  State<ViewWeightWastageScreen> createState() => _ViewWeightWastageScreenState();
}

class _ViewWeightWastageScreenState extends State<ViewWeightWastageScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<WeightWastageBloc>().add(LoadWeightWastages(showDeleted: _showDeleted));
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
        label: AppLocalizations.of(context).addWeightWastage,
        permission: 'CREATE_WEIGHT_WASTAGE',
        screen: () => const AddWeightWastageScreen(),
        onReturn: () => context.read<WeightWastageBloc>().add(LoadWeightWastages(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).weightWastageRecords,
      body: BlocBuilder<WeightWastageBloc, WeightWastageState>(
        builder: (context, state) {
          if (state is WeightWastageLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is WeightWastageLoaded) {
            final allWeightWastages = state.weightWastages;
            final weightWastages = _searchQuery.isEmpty
                ? allWeightWastages
                : allWeightWastages.where((w) =>
                    (w.purchaseReference ?? '').toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                if (_showDeleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.orange.shade50,
                    child: Row(children: [
                      const Icon(Icons.info, size: 16, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(child: Text(AppLocalizations.of(context).showingDeletedWeightWastageRecords,
                        style: TextStyle(color: Colors.orange.shade800, fontSize: 12))),
                    ]),
                  ),
                Expanded(
                  child: weightWastages.isEmpty
                      ? _buildEmptyState(_showDeleted)
                      : RefreshIndicator(
                          onRefresh: () async => context.read<WeightWastageBloc>().add(LoadWeightWastages(showDeleted: _showDeleted)),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: weightWastages.length,
                                  itemBuilder: (context, index) {
                                    final weightWastage = weightWastages[index];
                                    return ViewCard(
                                      title: "${AppLocalizations.of(context).lblPurchaseId}: ${weightWastage.purchaseReference ?? 'N/A'}",
                                      subtitle: AppLocalizations.of(context).weightWastageRecord,
                                      icon: Icons.water_damage_outlined,
                                      dateText: weightWastage.createdDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => WeightWastageDetailScreen(weightWastageId: weightWastage.id),
                                        ));
                                        context.read<WeightWastageBloc>().add(LoadWeightWastages(showDeleted: _showDeleted));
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
                                  itemCount: weightWastages.length,
                                  itemBuilder: (context, index) {
                                    final weightWastage = weightWastages[index];
                                    return ViewCard(
                                      title: "${AppLocalizations.of(context).lblPurchaseId}: ${weightWastage.purchaseReference ?? 'N/A'}",
                                      subtitle: AppLocalizations.of(context).weightWastageRecord,
                                      icon: Icons.water_damage_outlined,
                                      dateText: weightWastage.createdDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => WeightWastageDetailScreen(weightWastageId: weightWastage.id),
                                        ));
                                        context.read<WeightWastageBloc>().add(LoadWeightWastages(showDeleted: _showDeleted));
                                      },
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            );
          } else if (state is WeightWastageError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context).errorLoadingWeightWastageRecords,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(state.message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.read<WeightWastageBloc>().add(LoadWeightWastages(showDeleted: _showDeleted)),
                child: Text(AppLocalizations.of(context).retry)),
            ]));
          }
          return Center(child: Text(AppLocalizations.of(context).noWeightWastageRecordsAvailable));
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
          hintText: AppLocalizations.of(context).searchByPurchaseReference,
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

  Widget _buildEmptyState(bool showDeleted) {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Theme.of(context).primaryColor.withOpacity(0.1), shape: BoxShape.circle),
        child: Icon(showDeleted ? Icons.delete_outline : Icons.water_damage_outlined, size: 64,
          color: showDeleted ? Colors.red : Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(showDeleted ? "No Deleted Weight Wastage Records Found" : "No Weight Wastage Records Found",
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(showDeleted ? "There are no deleted weight wastage records to show" : "Record your first weight wastage to get started",
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
    ]));
  }
}