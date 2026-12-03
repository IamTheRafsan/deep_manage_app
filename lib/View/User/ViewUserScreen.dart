import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:async';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/User/UserModel.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'UserDetailScreen.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/User/AddUserScreen.dart';

class ViewUserScreen extends StatefulWidget {
  const ViewUserScreen({super.key});

  @override
  State<ViewUserScreen> createState() => _ViewUserScreenState();
}

class _ViewUserScreenState extends State<ViewUserScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _showDeleted = false;

  /// True while the user is typing — used to show the slim progress indicator
  /// without hiding the list.
  bool _searchPending = false;

  /// The last successfully loaded full user list (unfiltered).
  List<UserModel> _cachedUsers = [];

  /// True only on the very first load when there's nothing to display yet.
  bool _initialLoad = true;

  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(LoadUser(showDeleted: _showDeleted));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ── Search ─────────────────────────────────────────────────────────────────
  // User search is done client-side on the cached list — instant, no API call.
  // The pending indicator fires immediately on keystroke and clears after a
  // short debounce, making it feel snappy without any loader flicker.

  void _onSearchChanged(String query) {
    setState(() => _searchPending = true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _searchPending = false);
    });
  }

  List<UserModel> _filteredUsers() {
    final query = _searchController.text.trim().toLowerCase();
    return _cachedUsers.where((user) {
      final isCorrectStatus = _showDeleted ? user.deleted : !user.deleted;
      if (!isCorrectStatus) return false;
      if (query.isEmpty) return true;

      final firstName = user.firstName.toLowerCase();
      final lastName = user.lastName.toLowerCase();
      final fullName = '$firstName $lastName'.trim();
      final email = user.email.toLowerCase();
      final mobile = user.mobile.toLowerCase();
      final roles = user.roles.join(' ').toLowerCase();

      return firstName.contains(query) ||
          lastName.contains(query) ||
          fullName.contains(query) ||
          email.contains(query) ||
          mobile.contains(query) ||
          roles.contains(query);
    }).toList()
      ..sort((a, b) => b.userId.compareTo(a.userId));
  }

  // ── Trash toggle ───────────────────────────────────────────────────────────

  void _toggleDeletedView() {
    _searchController.clear();
    _debounce?.cancel();
    setState(() {
      _showDeleted = !_showDeleted;
      _searchPending = false;
      _cachedUsers = [];
      _initialLoad = true;
    });
    context.read<UserBloc>().add(LoadUser(showDeleted: _showDeleted));
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      floatingActionButton: ListAddButton(
        label: AppLocalizations.of(context).addUser,
        permission: 'CREATE_USER',
        premium: true,
        screen: () => const AddUserScreen(),
        onReturn: () => context.read<UserBloc>().add(LoadUser(showDeleted: _showDeleted)),
      ),
      title: AppLocalizations.of(context).users,
      actions: [
        IconButton(
          icon: Icon(_showDeleted ? Icons.people_outline : Icons.delete_outline),
          tooltip: _showDeleted ? 'Show Active Users' : 'Show Deleted Users',
          onPressed: _toggleDeletedView,
        )
      ],
      body: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserLoaded) {
            setState(() {
              _cachedUsers = state.users;
              _initialLoad = false;
            });
          }
          if (state is UserRestored) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).userRestoredSuccessfully);
            context.read<UserBloc>().add(LoadUser(showDeleted: _showDeleted));
          }
          if (state is UserError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _initialLoad = false);
          }
        },
        builder: (context, state) {
          // Full-screen spinner only on very first load
          if (state is UserLoading && _initialLoad) {
            return const Center(child: CustomCircularIndicator());
          }

          // Error with no cached data
          if (state is UserError && _cachedUsers.isEmpty) {
            return _buildErrorState(state.message);
          }

          final bool isRefreshing = state is UserLoading;
          final List<UserModel> users = _filteredUsers();

          return Column(
            children: [
              _buildSearchBar(isRefreshing: isRefreshing || _searchPending),
              if (_showDeleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.orange.shade50,
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.orange.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context).showingDeletedUsers,
                          style: TextStyle(color: Colors.orange.shade800, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: users.isEmpty
                    ? _searchPending
                        ? const SizedBox.shrink() // debounce hasn't settled yet
                        : _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: () async {
                          context.read<UserBloc>().add(LoadUser(showDeleted: _showDeleted));
                        },
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  key: ValueKey(users.length),
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: users.length,
                                  itemBuilder: (context, index) =>
                                      _buildUserCard(users[index], context),
                                )
                              : GridView.builder(
                                  key: ValueKey(users.length),
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ResponsiveLayout.isDesktop(context) ? 3 : 2,
                                    childAspectRatio: ResponsiveLayout.isDesktop(context) ? 3 : 2.5,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                  ),
                                  itemCount: users.length,
                                  itemBuilder: (context, index) =>
                                      _buildUserCard(users[index], context),
                                ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Widgets ────────────────────────────────────────────────────────────────

  Widget _buildSearchBar({required bool isRefreshing}) {
    return Container(
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        border: Border(bottom: BorderSide(color: color.borderColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).searchByNameEmailOrPhone,
                hintStyle: TextStyle(color: color.textSecondaryColor, fontSize: 14),
                prefixIcon: Icon(Icons.search, color: color.primaryColor),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear, color: color.textSecondaryColor),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: color.backgroundColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color.borderColor),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color.borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: color.primaryColor, width: 1.5),
                ),
              ),
            ),
          ),
          // Thin animated progress bar — only visible while loading/refreshing
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: isRefreshing ? 3 : 0,
            child: isRefreshing
                ? LinearProgressIndicator(
                    backgroundColor: color.borderColor,
                    valueColor: AlwaysStoppedAnimation<Color>(color.primaryColor),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(UserModel user, BuildContext context) {
    return ViewCard(
      title: '${user.firstName} ${user.lastName}',
      subtitle: '${user.email}\n${user.roles.join(', ')}',
      icon: Icons.person_sharp,
      dateText: '${user.created_date}',
      onTap: () async {
        await Navigator.push(
          context,
          AppPageRoute(
            builder: (_) => UserDetailScreen(userId: user.userId),
          ),
        );
        if (!context.mounted) return;
        context.read<UserBloc>().add(LoadUser());
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context).errorLoadingUsers,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<UserBloc>().add(LoadUser(showDeleted: _showDeleted));
            },
            child: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasSearch = _searchController.text.isNotEmpty;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _showDeleted ? Icons.delete_outline : Icons.person_outline,
              size: 64,
              color: _showDeleted ? Colors.red : Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            hasSearch
                ? AppLocalizations.of(context).noUsersMatchSearch
                : _showDeleted
                    ? AppLocalizations.of(context).noDeletedUsersFound
                    : AppLocalizations.of(context).noUsersFound,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            hasSearch
                ? AppLocalizations.of(context).tryDifferentSearch
                : _showDeleted
                    ? AppLocalizations.of(context).noDeletedUsersToShow
                    : AppLocalizations.of(context).createYourFirstUserToGetStarted,
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
            textAlign: TextAlign.center,
          ),
          if (hasSearch) ...[
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
              },
              icon: const Icon(Icons.clear),
              label: Text(AppLocalizations.of(context).clearSearch),
            ),
          ],
        ],
      ),
    );
  }
}
