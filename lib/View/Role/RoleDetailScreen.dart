import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/SafeArea/DetailScreenSafeArea.dart';
import 'package:deep_manage_app/Component/SnackBar/SuccessSnackBar.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Styles/AppText.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:deep_manage_app/Utility/ConfirmDialog.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Role/RoleBloc.dart';
import '../../Bloc/Role/RoleEvent.dart';
import '../../Bloc/Role/RoleState.dart';
import '../../Component/Buttons/RedButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Permission/PermissionGuard.dart';
import '../../Component/Permission/CategorizedPermissionSelector.dart';
import 'UpdateRoleScreen.dart';
import 'package:deep_manage_app/Component/Cards/InfoCard.dart';
import '../../Model/RoleModel/RoleModel.dart';

class RoleDetailScreen extends StatefulWidget {
  final String roleId;

  const RoleDetailScreen({super.key, required this.roleId});

  @override
  State<RoleDetailScreen> createState() => _RoleDetailScreenState();
}

class _RoleDetailScreenState extends State<RoleDetailScreen> {
  RoleModel? _cachedRole;

  @override
  void initState() {
    super.initState();
    context.read<RoleBloc>().add(LoadRoleById(widget.roleId));
  }

  Future<void> _confirmDeleteRole(BuildContext context, String roleId, String roleName) async {
    final confirmed = await ConfirmDialog.show(context);
    if (confirmed && context.mounted) {
      context.read<RoleBloc>().add(DeleteRoleById(roleId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).roleDetails,
      onBackPressed: () {
        final roleBloc = context.read<RoleBloc>();
        Navigator.of(context).pop();
        roleBloc.add(LoadRoles());
      },
      body: BlocConsumer<RoleBloc, RoleState>(
        listener: (context, state) {
          if (state is RoleDeleted) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).roleDeletedSuccessfully);
            context.read<RoleBloc>().add(LoadRoles());
            Navigator.pop(context);
          }

          if (state is RoleUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).roleUpdatedSucessfully);
            context.read<RoleBloc>().add(LoadRoleById(widget.roleId));
          }

          if (state is RoleError) {
            WarningSnackBar.show(context, message: state.message);
          }
        },
        builder: (context, state) {
          if (state is RoleLoadedSingle) {
            _cachedRole = state.role;
          }

          final role = (state is RoleLoadedSingle) ? state.role : _cachedRole;

          if (role != null) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: color.cardBackgroundColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: color.primaryColor),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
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
                                    Text(role.name, style: AppText.HeadingText()),
                                    if (role.systemRole) ...[
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.shade100,
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.amber.shade300),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.lock_outline_rounded, size: 13, color: Colors.amber.shade700),
                                            const SizedBox(width: 4),
                                            Text(
                                              'System Role',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.amber.shade800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        Text(AppLocalizations.of(context).roleDetails, style: AppText.SubHeadingText()),
                        const SizedBox(height: 16),

                        InfoCard(
                          icon: Icons.calendar_today_outlined,
                          title: AppLocalizations.of(context).createdDate,
                          value: "${role.created_date} at ${role.created_time}",
                        ),

                        const SizedBox(height: 12),

                        InfoCard(
                          icon: Icons.update_outlined,
                          title: AppLocalizations.of(context).lastUpdated,
                          value: "${role.updated_date} at ${role.updated_time}",
                        ),

                        const SizedBox(height: 28),

                        Text(AppLocalizations.of(context).permissions, style: AppText.SubHeadingText()),
                        const SizedBox(height: 12),

                        ..._buildCategorizedPermissions(context, role.permission),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),

                //Bottom Buttons
                CustomSafeArea(
                    child: role.systemRole
                        ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            margin: const EdgeInsets.symmetric(horizontal: 0),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.amber.shade300),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.lock_outline_rounded, size: 18, color: Colors.amber.shade700),
                                const SizedBox(width: 8),
                                Text(
                                  'System role — cannot be modified or deleted',
                                  style: TextStyle(
                                    color: Colors.amber.shade800,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: PermissionGuard(
                                  permission: 'DELETE_ROLE',
                                  child: RedButton(
                                    text: AppLocalizations.of(context).deleteRole,
                                    onPressed: () => _confirmDeleteRole(context, role.role_id, role.name),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: PermissionGuard(
                                  permission: 'UPDATE_ROLE',
                                  child: PrimaryButton(
                                    text: AppLocalizations.of(context).updateRole,
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        AppPageRoute(
                                          builder: (context) =>
                                              UpdateRoleScreen(roleId: role.role_id),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                )
              ],
            );
          }

          if (state is RoleLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Center(
            child: Text(AppLocalizations.of(context).noRoleInformationAvailable),
          );
        },
      ),
    );
  }

  List<Widget> _buildCategorizedPermissions(BuildContext context, List<String> permissions) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final Map<String, List<String>> grouped = {};

    for (final perm in permissions) {
      final category = CategorizedPermissionSelector.categoryFor(perm);
      grouped.putIfAbsent(category, () => []).add(perm);
    }

    return grouped.entries.map((entry) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.cardBackgroundColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color.primaryColor.withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.folder_special_outlined,
                  size: 18,
                  color: color.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  CategorizedPermissionSelector.categoryLabel(entry.key, isBn),
                  style: AppText.SubHeadingText().copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: color.primaryColor,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${entry.value.length}",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entry.value.map((perm) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: color.primaryColor.withOpacity(0.25),
                    ),
                  ),
                  child: Text(
                    CategorizedPermissionSelector.labelFor(perm, isBn),
                    style: AppText.BodyText().copyWith(
                      fontSize: 12,
                      color: color.textPrimaryColor,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }).toList();
  }
}
