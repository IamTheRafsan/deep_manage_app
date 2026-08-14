import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'dart:async';
import 'package:deep_manage_app/Component/Cards/ViewCard.dart';
import 'package:deep_manage_app/Component/CircularIndicator/CustomCircularIndicator.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Model/User/UserModel.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'UserDetailScreen.dart';

class ViewUserScreen extends StatefulWidget {
  const ViewUserScreen({super.key});

  @override
  State<ViewUserScreen> createState() => _ViewUserScreenState();
}

class _ViewUserScreenState extends State<ViewUserScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _showDeleted = false;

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

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<UserBloc>().add(
        LoadUser(
          searchQuery: query.trim().isEmpty ? null : query.trim(),
          showDeleted: _showDeleted,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).users,
      actions: [
        IconButton(
          icon: Icon(_showDeleted ? Icons.restore_from_trash : Icons.delete_outline),
          tooltip: _showDeleted ? 'Show Active Users' : 'Show Deleted Users',
          onPressed: () {
            setState(() {
              _showDeleted = !_showDeleted;
            });
            context.read<UserBloc>().add(
              LoadUser(
                showDeleted: _showDeleted,
                searchQuery: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
              ),
            );
          },
        )
      ],
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: BlocBuilder<UserBloc, UserState>(
              builder: (context, state) {
                if (state is UserLoading) {
                  return const Center(child: CustomCircularIndicator());
                } else if (state is UserLoaded) {
                  final String query = _searchController.text.trim().toLowerCase();
                  final List<UserModel> activeUsers = state.users.where((user) {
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

                  if (activeUsers.isEmpty) {
                    return _buildEmptyState();
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<UserBloc>().add(
                        LoadUser(
                          searchQuery: _searchController.text.trim().isEmpty
                              ? null
                              : _searchController.text.trim(),
                          showDeleted: _showDeleted,
                        ),
                      );
                    },
                    child: ResponsiveLayout.isMobile(context)
                        ? ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: activeUsers.length,
                            itemBuilder: (context, index) {
                              return _buildUserCard(
                                activeUsers[index],
                                context,
                              );
                            },
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  ResponsiveLayout.isDesktop(context)
                                      ? 3
                                      : 2,
                              childAspectRatio:
                                  ResponsiveLayout.isDesktop(context)
                                      ? 3
                                      : 2.5,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemCount: activeUsers.length,
                            itemBuilder: (context, index) {
                              return _buildUserCard(
                                activeUsers[index],
                                context,
                              );
                            },
                          ),
                  );
                } else if (state is UserError) {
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
                        Text(
                          AppLocalizations.of(context).errorLoadingUsers,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            context.read<UserBloc>().add(
                              LoadUser(
                                showDeleted: _showDeleted,
                                searchQuery: _searchController.text.trim().isEmpty
                                    ? null
                                    : _searchController.text.trim(),
                              ),
                            );
                          },
                          child: Text(AppLocalizations.of(context).retry),
                        ),
                      ],
                    ),
                  );
                }

                return Center(child: Text(AppLocalizations.of(context).noUsersAvailable));
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: color.cardBackgroundColor,
        border: Border(bottom: BorderSide(color: color.borderColor)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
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
    );
  }

  Widget _buildUserCard(UserModel user, BuildContext context) {
    return ViewCard(
      title: "${user.firstName} ${user.lastName}",
      subtitle: "${user.email}\n${user.roles.join(', ')}",
      icon: Icons.person_sharp,
      dateText: "${user.created_date}",
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserDetailScreen(userId: user.userId),
          ),
        );
        if (!context.mounted) return;
        context.read<UserBloc>().add(LoadUser());
      },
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
              Icons.person_outline,
              size: 64,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).noUsersFound,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).createYourFirstUserToGetStarted,
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
