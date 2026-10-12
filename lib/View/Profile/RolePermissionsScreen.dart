import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Authentication/AuthBloc.dart';
import '../../Bloc/Authentication/AuthState.dart';
import '../../Bloc/Role/RoleBloc.dart';
import '../../Bloc/Role/RoleEvent.dart';
import '../../Bloc/Role/RoleState.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Model/RoleModel/RoleModel.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';

class RolePermissionsScreen extends StatefulWidget {
  const RolePermissionsScreen({super.key});

  @override
  State<RolePermissionsScreen> createState() => _RolePermissionsScreenState();
}

class _RolePermissionsScreenState extends State<RolePermissionsScreen> {
  List<RoleModel> _userRolesWithPermissions = [];
  bool _isLoading = true;
  List<String> _userRoleNames = [];

  @override
  void initState() {
    super.initState();
    _loadUserRoles();
  }

  void _loadUserRoles() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) {
      setState(() {
        _userRoleNames = authState.user.roles;
      });
      if (kDebugMode) print('📋 User role names: $_userRoleNames');

      // Load all roles to find matching ones
      context.read<RoleBloc>().add(LoadRoles());
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).myPermissions,
      body: BlocListener<RoleBloc, RoleState>(
        listener: (context, state) {
          if (state is RoleLoaded) {
            _extractUserRolePermissions(state.roles);
          }
          if (state is RoleError) {
            setState(() {
              _isLoading = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${state.message}')),
            );
          }
        },
        child: BlocBuilder<RoleBloc, RoleState>(
          builder: (context, state) {
            if (state is RoleLoading || _isLoading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(AppLocalizations.of(context).loadingYourPermissions),
                  ],
                ),
              );
            }

            if (_userRolesWithPermissions.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.security_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(AppLocalizations.of(context).noPermissionsFound,
                      style: AppText.HeadingText(),
                    ),
                    const SizedBox(height: 8),
                    Text(AppLocalizations.of(context).youDonTHaveAnyPermissionsAssignedYet,
                      style: AppText.BodyText().copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Roles Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: color.cardBackgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.primaryColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: color.primaryColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.badge_outlined,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(AppLocalizations.of(context).myRoles,
                                    style: AppText.HeadingText(),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: _userRoleNames.map((role) {
                                      return Chip(
                                        label: Text(role),
                                        backgroundColor: color.primaryColor,
                                        labelStyle: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Permissions Section
                  Text(AppLocalizations.of(context).myPermissions,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  // Show permissions for each role
                  ..._userRolesWithPermissions.map((role) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: color.primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            role.name,
                            style: AppText.BodyText().copyWith(
                              fontWeight: FontWeight.bold,
                              color: color.primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: role.permission.map(
                                (perm) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Chip(
                                label: Text(perm),
                                backgroundColor: color.cardBackgroundColor,
                                labelStyle: AppText.BodyText(),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(
                                    color: Theme.of(context)
                                        .primaryColor
                                        .withOpacity(0.3),
                                  ),
                                ),
                              ),
                            ),
                          ).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],
                    );
                  }).toList(),

                  // All unique permissions combined
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context).allPermissionsCombined,
                          style: AppText.BodyText().copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _getAllUniquePermissions().map(
                                (perm) => Chip(
                              label: Text(perm),
                              backgroundColor: Colors.green[50],
                              labelStyle: AppText.BodyText(),
                              avatar: const Icon(
                                Icons.check_circle,
                                size: 16,
                                color: Colors.green,
                              ),
                            ),
                          ).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _extractUserRolePermissions(List<RoleModel> allRoles) {
    List<RoleModel> matchedRoles = [];

    if (kDebugMode) print('========== FINDING USER ROLES ==========');
    if (kDebugMode) print('User role names: $_userRoleNames');

    for (var userRoleName in _userRoleNames) {
      // Find the role that matches the user's role name
      for (var role in allRoles) {
        if (role.name == userRoleName) {
          if (kDebugMode) print('✅ Found role: ${role.name}');
          if (kDebugMode) print('   Permissions: ${role.permission}');
          matchedRoles.add(role);
          break;
        }
      }
    }

    setState(() {
      _userRolesWithPermissions = matchedRoles;
      _isLoading = false;
    });

    if (kDebugMode) print('Total matched roles: ${matchedRoles.length}');
    if (kDebugMode) print('=========================================');
  }

  List<String> _getAllUniquePermissions() {
    Set<String> allPermissions = {};
    for (var role in _userRolesWithPermissions) {
      allPermissions.addAll(role.permission);
    }
    return allPermissions.toList()..sort();
  }
}