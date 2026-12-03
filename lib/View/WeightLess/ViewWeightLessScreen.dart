import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/WeightLess/WeightLessBloc.dart';
import '../../Bloc/WeightLess/WeightLessState.dart';
import '../../Bloc/WeightLess/WeightLessEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Cards/ViewCard.dart';
import '../../Component/CircularIndicator/CustomCircularIndicator.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'WeightLessDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/WeightLess/AddWeightLessScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewWeightLessScreen extends StatefulWidget {
  const ViewWeightLessScreen({super.key});

  @override
  State<ViewWeightLessScreen> createState() => _ViewWeightLessScreenState();
}

class _ViewWeightLessScreenState extends State<ViewWeightLessScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<WeightLessBloc>().add(LoadWeightLesses(showDeleted: _showDeleted));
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
        label: AppLocalizations.of(context).addWeightLess,
        permission: 'CREATE_WEIGHT_LESS',
        screen: () => const AddWeightLessScreen(),
        onReturn: () => context.read<WeightLessBloc>().add(LoadWeightLesses(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).weightLessRecords,
      body: BlocBuilder<WeightLessBloc, WeightLessState>(
        builder: (context, state) {
          if (state is WeightLessLoading) {
            return const Center(child: CustomCircularIndicator());
          } else if (state is WeightLessLoaded) {
            final allWeightLesses = state.weightLesses;
            final weightLesses = _searchQuery.isEmpty
                ? allWeightLesses
                : allWeightLesses.where((w) =>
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
                      Expanded(child: Text(AppLocalizations.of(context).showingDeletedWeightLossRecords,
                        style: TextStyle(color: Colors.orange.shade800, fontSize: 12))),
                    ]),
                  ),
                Expanded(
                  child: weightLesses.isEmpty
                      ? _buildEmptyState(_showDeleted)
                      : RefreshIndicator(
                          onRefresh: () async => context.read<WeightLessBloc>().add(LoadWeightLesses(showDeleted: _showDeleted)),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: weightLesses.length,
                                  itemBuilder: (context, index) {
                                    final weightLess = weightLesses[index];
                                    return ViewCard(
                                      title: "${AppLocalizations.of(context).lblPurchaseId}: ${weightLess.purchaseReference ?? 'N/A'}",
                                      subtitle: AppLocalizations.of(context).weightLossRecord,
                                      icon: Icons.scale_outlined,
                                      dateText: weightLess.createdDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => WeightLessDetailScreen(weightLessId: weightLess.id),
                                        ));
                                        context.read<WeightLessBloc>().add(LoadWeightLesses(showDeleted: _showDeleted));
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
                                  itemCount: weightLesses.length,
                                  itemBuilder: (context, index) {
                                    final weightLess = weightLesses[index];
                                    return ViewCard(
                                      title: "${AppLocalizations.of(context).lblPurchaseId}: ${weightLess.purchaseReference ?? 'N/A'}",
                                      subtitle: AppLocalizations.of(context).weightLossRecord,
                                      icon: Icons.scale_outlined,
                                      dateText: weightLess.createdDate ?? '',
                                      onTap: () async {
                                        await Navigator.push(context, AppPageRoute(
                                          builder: (_) => WeightLessDetailScreen(weightLessId: weightLess.id),
                                        ));
                                        context.read<WeightLessBloc>().add(LoadWeightLesses(showDeleted: _showDeleted));
                                      },
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            );
          } else if (state is WeightLessError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context).errorLoadingWeightLossRecords,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(state.message, textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.read<WeightLessBloc>().add(LoadWeightLesses(showDeleted: _showDeleted)),
                child: Text(AppLocalizations.of(context).retry)),
            ]));
          }
          return Center(child: Text(AppLocalizations.of(context).noWeightLossRecordsAvailable));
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
        child: Icon(showDeleted ? Icons.delete_outline : Icons.scale_outlined, size: 64,
          color: showDeleted ? Colors.red : Theme.of(context).primaryColor)),
      const SizedBox(height: 24),
      Text(showDeleted ? "No Deleted Weight Loss Records Found" : "No Weight Loss Records Found",
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Text(showDeleted ? "There are no deleted weight loss records to show" : "Record your first weight loss to get started",
        style: TextStyle(color: color.textMuted, fontSize: 16), textAlign: TextAlign.center),
    ]));
  }
}