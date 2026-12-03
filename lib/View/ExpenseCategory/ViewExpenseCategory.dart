// lib/Screens/ExpenseCategory/ViewExpenseCategoryScreen.dart
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryBloc.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryEventBloc.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryStateBloc.dart';
import '../../Model/ExpenseCategory/ExpenseCategoryModel.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import 'ExpenseCategoryDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/ExpenseCategory/AddExpenseCategoryScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewExpenseCategoryScreen extends StatefulWidget {
  const ViewExpenseCategoryScreen({super.key});

  @override
  State<ViewExpenseCategoryScreen> createState() => _ViewExpenseCategoryScreenState();
}

class _ViewExpenseCategoryScreenState extends State<ViewExpenseCategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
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
        label: AppLocalizations.of(context).addExpenseCategory,
        permission: 'CREATE_EXPENSE_CATEGORY',
        screen: () => const AddExpenseCategoryScreen(),
        onReturn: () => context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory()),
      ),
      title: AppLocalizations.of(context).expenseCategories,
      body: BlocBuilder<ExpenseCategoryBloc, ExpenseCategoryState>(
        builder: (context, state) {
          if (state is ExpenseCategoryLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          } else if (state is ExpenseCategoryLoaded) {
            final List<ExpenseCategoryModel> allCategories = state.expenseCategories;
            final categories = _searchQuery.isEmpty
                ? allCategories
                : allCategories.where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: categories.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async {
                            context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
                          },
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final category = categories[index];

                              return ViewCard(
                                title: category.name,
                                subtitle: "${AppLocalizations.of(context).lblCreated}: ${category.created_date}",
                                icon: Icons.category_outlined,
                                dateText: "${category.created_date}",
                                onTap: () async {
                                  await Navigator.push(
                                    context,
                                    AppPageRoute(
                                      builder: (_) => ExpenseCategoryDetailScreen(expenseCategoryId: category.id),
                                    ),
                                  );
                                  context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          } else if (state is ExpenseCategoryError) {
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
                      context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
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
            child: Icon(
              Icons.category_outlined,
              size: 64,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).noExpenseCategoriesFound,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).createYourFirstExpenseCategoryToGetStarted,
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