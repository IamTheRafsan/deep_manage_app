// lib/Screens/Expense/ViewExpenseScreen.dart
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Expense/ExpenseBloc.dart';
import '../../Bloc/Expense/ExpenseState.dart';
import '../../Bloc/Expense/ExpenseEvent.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Model/Expense/ExpenseModel.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import '../../Model/User/UserModel.dart';
import 'ExpenseDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Expense/AddExpenseScreen.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class ViewExpenseScreen extends StatefulWidget {
  const ViewExpenseScreen({super.key});

  @override
  State<ViewExpenseScreen> createState() => _ViewExpenseScreenState();
}

class _ViewExpenseScreenState extends State<ViewExpenseScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<ExpenseBloc>().add(LoadExpense());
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
        label: AppLocalizations.of(context).addExpense,
        permission: 'CREATE_EXPENSE',
        screen: () => const AddExpenseScreen(),
        onReturn: () => context.read<ExpenseBloc>().add(LoadExpense()),
      ),
      title: AppLocalizations.of(context).expenses,
      body: BlocBuilder<ExpenseBloc, ExpenseState>(
        builder: (context, expenseState) {
          if (expenseState is ExpenseLoading) {
            return const Center(
              child: CustomCircularIndicator(),
            );
          } else if (expenseState is ExpenseLoaded) {
            final List<ExpenseModel> allExpenses = expenseState.expenses;
            final expenses = _searchQuery.isEmpty
                ? allExpenses
                : allExpenses.where((e) =>
                    e.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                    (e.categoryName != null && e.categoryName!.toLowerCase().contains(_searchQuery.toLowerCase()))).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: expenses.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async {
                            context.read<ExpenseBloc>().add(LoadExpense());
                          },
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: expenses.length,
                                  itemBuilder: (context, index) {
                                    final expense = expenses[index];

                                    // Get user name from the user object
                                    final userName = expense.user != null
                                        ? "${expense.user!.firstName} ${expense.user!.lastName}"
                                        : 'Unassigned';

                                    return ViewCard(
                                      title: expense.name,
                                      subtitle: "${expense.categoryName ?? 'No Category'}\n"
                                          "By: ${expense.userName}\n"  // Use the getter instead
                                          "৳${expense.amount}",
                                      icon: Icons.money_off_outlined,
                                      dateText: expense.created_date ?? '',
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          AppPageRoute(
                                            builder: (_) => ExpenseDetailScreen(expenseId: expense.id),
                                          ),
                                        );
                                        context.read<ExpenseBloc>().add(LoadExpense());
                                      },
                                    );
                                  },
                                )
                              : GridView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: 2.2,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                                  itemCount: expenses.length,
                                  itemBuilder: (context, index) {
                                    final expense = expenses[index];

                                    // Get user name from the user object
                                    final userName = expense.user != null
                                        ? "${expense.user!.firstName} ${expense.user!.lastName}"
                                        : 'Unassigned';

                                    return ViewCard(
                                      title: expense.name,
                                      subtitle: "${expense.categoryName ?? 'No Category'}\n"
                                          "By: ${expense.userName}\n"  // Use the getter instead
                                          "৳${expense.amount}",
                                      icon: Icons.money_off_outlined,
                                      dateText: expense.created_date ?? '',
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          AppPageRoute(
                                            builder: (_) => ExpenseDetailScreen(expenseId: expense.id),
                                          ),
                                        );
                                        context.read<ExpenseBloc>().add(LoadExpense());
                                      },
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            );
          } else if (expenseState is ExpenseError) {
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
                  Text(AppLocalizations.of(context).errorLoadingExpenses,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    expenseState.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: color.textMuted),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ExpenseBloc>().add(LoadExpense());
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noExpensesAvailable),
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
          hintText: AppLocalizations.of(context).searchByExpenseNameOrCategory,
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
              Icons.money_off_outlined,
              size: 64,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).noExpensesFound,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).createYourFirstExpenseToGetStarted,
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