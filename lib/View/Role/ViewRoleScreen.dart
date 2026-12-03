import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Cards/RoleCard.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Role/RoleBloc.dart';
import '../../Bloc/Role/RoleState.dart';
import '../../Bloc/Role/RoleEvent.dart';
import '../../Model/RoleModel/RoleModel.dart';
import '../../Styles/Color.dart';
import 'RoleDetailScreen.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Responsive/ResponsiveLayout.dart';
import 'package:deep_manage_app/Component/Buttons/ListAddButton.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/View/Role/AddRoleScreen.dart';

class ViewRoleScreen extends StatefulWidget {
  const ViewRoleScreen({super.key});

  @override
  State<ViewRoleScreen> createState() => _ViewRoleScreenState();
}

class _ViewRoleScreenState extends State<ViewRoleScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<RoleBloc>().add(LoadRoles());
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
        label: AppLocalizations.of(context).addRole,
        permission: 'CREATE_ROLE',
        premium: true,
        screen: () => const AddRoleScreen(),
        onReturn: () => context.read<RoleBloc>().add(LoadRoles()),
      ),
      title: AppLocalizations.of(context).roles,
      body: BlocBuilder<RoleBloc, RoleState>(
        builder: (context, state) {
          if (state is RoleLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (state is RoleLoaded) {
            final List<RoleModel> allRoles = state.roles
                .where((role) => role.deleted != 1)
                .toList()
                ..sort((a, b) => b.role_id.compareTo(a.role_id));

            final roles = _searchQuery.isEmpty
                ? allRoles
                : allRoles.where((r) => r.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

            return Column(
              children: [
                _buildSearchBar(),
                Expanded(
                  child: roles.isEmpty
                      ? _buildEmptyState()
                      : RefreshIndicator(
                          onRefresh: () async {
                            context.read<RoleBloc>().add(LoadRoles());
                          },
                          child: ResponsiveLayout.isMobile(context)
                              ? ListView.builder(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, AppSpacing.fabClearance),
                                  itemCount: roles.length,
                                  itemBuilder: (context, index) {
                                    final role = roles[index];
                                    return RoleCard(
                                      role: role,
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          AppPageRoute(
                                            builder: (_) => RoleDetailScreen(roleId: role.role_id),
                                          ),
                                        );
                                        context.read<RoleBloc>().add(LoadRoles());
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
                                  itemCount: roles.length,
                                  itemBuilder: (context, index) {
                                    final role = roles[index];
                                    return RoleCard(
                                      role: role,
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          AppPageRoute(
                                            builder: (_) => RoleDetailScreen(roleId: role.role_id),
                                          ),
                                        );
                                        context.read<RoleBloc>().add(LoadRoles());
                                      },
                                    );
                                  },
                                ),
                        ),
                ),
              ],
            );
          } else if (state is RoleError) {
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
                  Text(AppLocalizations.of(context).errorLoadingRoles,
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
                      context.read<RoleBloc>().add(LoadRoles());
                    },
                    child: Text(AppLocalizations.of(context).retry),
                  ),
                ],
              ),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noRolesAvailable),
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
          hintText: AppLocalizations.of(context).searchByRoleName,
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
          fillColor: Colors.grey.shade100,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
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
              Icons.badge_outlined,
              size: 64,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context).noRolesFound,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(AppLocalizations.of(context).createYourFirstRoleToGetStarted,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}