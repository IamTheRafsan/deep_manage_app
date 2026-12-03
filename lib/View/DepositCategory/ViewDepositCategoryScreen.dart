import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/DepositCategory/DepositCategoryBloc.dart';
import '../../Bloc/DepositCategory/DepositCategoryState.dart';
import '../../Bloc/DepositCategory/DepositCategoryEvent.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'DepositCategoryDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/DepositCategory/AddDepositCategoryScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewDepositCategoryScreen extends StatefulWidget {
  const ViewDepositCategoryScreen({super.key});

  @override
  State<ViewDepositCategoryScreen> createState() => _ViewDepositCategoryScreenState();
}

class _ViewDepositCategoryScreenState extends State<ViewDepositCategoryScreen> {
  bool _showDeleted = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<DepositCategoryBloc>().add(LoadDepositCategory(showDeleted: _showDeleted));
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
        label: AppLocalizations.of(context).addDepositCategory,
        permission: 'CREATE_DEPOSIT_CATEGORY',
        screen: () => const AddDepositCategoryScreen(),
        onReturn: () => context.read<DepositCategoryBloc>().add(LoadDepositCategory(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).depositCategories,
      body: BlocBuilder<DepositCategoryBloc, DepositCategoryState>(
        builder: (context, state) {
          if (state is DepositCategoryLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          } else if (state is DepositCategoryLoaded) {
            final allCategories = state.depositCategories;
            final categories = _searchQuery.isEmpty
                ? allCategories
                : allCategories.where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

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
                          child: Text(AppLocalizations.of(context).showingDeletedCategories,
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
                  child: categories.isEmpty
                      ? _buildEmptyState(_showDeleted)
                      : RefreshIndicator(
                    onRefresh: () async {
                      context.read<DepositCategoryBloc>().add(LoadDepositCategory(showDeleted: _showDeleted));
                    },
                    child: ResponsiveLayout.isMobile(context)
                        ? ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final category = categories[index];

                              return ViewCard(
                                title: category.name,
                                subtitle: "${AppLocalizations.of(context).lblCreated}: ${category.created_date}",
                                icon: Icons.category_outlined,
                                dateText: "${category.created_date}",
                                //isDeleted: category.deleted,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    AppPageRoute(
                                      builder: (_) => DepositCategoryDetailScreen(depositCategoryId: category.id),
                                    ),
                                  );
                                  context.read<DepositCategoryBloc>().add(LoadDepositCategory(showDeleted: _showDeleted));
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
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final category = categories[index];

                              return ViewCard(
                                title: category.name,
                                subtitle: "${AppLocalizations.of(context).lblCreated}: ${category.created_date}",
                                icon: Icons.category_outlined,
                                dateText: "${category.created_date}",
                                //isDeleted: category.deleted,
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    AppPageRoute(
                                      builder: (_) => DepositCategoryDetailScreen(depositCategoryId: category.id),
                                    ),
                                  );
                                  context.read<DepositCategoryBloc>().add(LoadDepositCategory(showDeleted: _showDeleted));
                                },
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          } else if (state is DepositCategoryError) {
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
                  Text(AppLocalizations.of(context).errorLoadingCategories,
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
                      context.read<DepositCategoryBloc>().add(LoadDepositCategory(showDeleted: _showDeleted));
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noCategoriesAvailable),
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
          hintText: AppLocalizations.of(context).searchByCategoryName,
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
              showDeleted ? Icons.delete_outline : Icons.category_outlined,
              size: 64,
              color: showDeleted ? Colors.red : Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            showDeleted ? "No Deleted Categories Found" : "No Deposit Categories Found",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            showDeleted
                ? "There are no deleted categories to show"
                : "Create your first deposit category to get started",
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