// lib/Screens/Outlet/ViewOutletScreen.dart
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'OutletDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Outlet/AddOutletScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewOutletScreen extends StatefulWidget {
  const ViewOutletScreen({super.key});

  @override
  State<ViewOutletScreen> createState() => _ViewOutletScreenState();
}

class _ViewOutletScreenState extends State<ViewOutletScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: _showDeleted));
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
        label: AppLocalizations.of(context).addOutlet,
        permission: 'CREATE_OUTLET',
        premium: true,
        screen: () => const AddOutletScreen(),
        onReturn: () => context.read<OutletBloc>().add(LoadOutlet(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).outlets,
      body: BlocBuilder<OutletBloc, OutletState>(
        builder: (context, state) {
          if (state is OutletLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          } else if (state is OutletLoaded) {
            final allOutlets = state.outlets;
            final outlets = _searchQuery.isEmpty
                ? allOutlets
                : allOutlets.where((o) =>
                    o.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (o.city != null && o.city!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
                    (o.email != null && o.email!.toLowerCase().contains(_searchQuery.toLowerCase()))).toList();

            return Column(
              children: [
                _buildSearchBar(),
                if (_showDeleted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: Colors.orange.shade50,
                    child: Row(
                      children: [
                        Icon(Icons.info, size: 16, color: Colors.orange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(AppLocalizations.of(context).showingDeletedOutlets,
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
                  child: outlets.isEmpty
                      ? _buildEmptyState(_showDeleted)
                      : RefreshIndicator(
                    onRefresh: () async {
                      context.read<OutletBloc>().add(LoadOutlet(showDeleted: _showDeleted));
                    },
                    child: ResponsiveLayout.isMobile(context)
                        ? ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                            itemCount: outlets.length,
                            itemBuilder: (context, index) {
                              final outlet = outlets[index];

                              return ViewCard(
                                title: outlet.name.isNotEmpty ? outlet.name : "Unnamed Outlet",
                                subtitle: "${outlet.city}, ${outlet.area}\n${outlet.email}",
                                icon: Icons.store_outlined,
                                dateText: outlet.created_date ?? '',
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    AppPageRoute(
                                      builder: (_) => OutletDetailScreen(outletId: outlet.id),
                                    ),
                                  );
                                  context.read<OutletBloc>().add(LoadOutlet(showDeleted: _showDeleted));
                                },
                              );
                            },
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                              childAspectRatio: 2.5,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: outlets.length,
                            itemBuilder: (context, index) {
                              final outlet = outlets[index];

                              return ViewCard(
                                title: outlet.name.isNotEmpty ? outlet.name : "Unnamed Outlet",
                                subtitle: "${outlet.city}, ${outlet.area}\n${outlet.email}",
                                icon: Icons.store_outlined,
                                dateText: outlet.created_date ?? '',
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    AppPageRoute(
                                      builder: (_) => OutletDetailScreen(outletId: outlet.id),
                                    ),
                                  );
                                  context.read<OutletBloc>().add(LoadOutlet(showDeleted: _showDeleted));
                                },
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          } else if (state is OutletError) {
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
                  Text(AppLocalizations.of(context).errorLoadingOutlets,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: color.textMuted),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<OutletBloc>().add(LoadOutlet(showDeleted: _showDeleted));
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noOutletsAvailable),
          );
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
          hintText: AppLocalizations.of(context).searchByOutletNameCityOrEmail,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: color.divider,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: color.inputBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: color.inputBorder),
          ),
        ),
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
              showDeleted ? Icons.delete_outline : Icons.store_outlined,
              size: 64,
              color: showDeleted ? Colors.red : Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            showDeleted ? "No Deleted Outlets Found" : "No Outlets Found",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            showDeleted
                ? "There are no deleted outlets to show"
                : "Create your first outlet to get started",
            style: TextStyle(
              color: color.textMuted,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}