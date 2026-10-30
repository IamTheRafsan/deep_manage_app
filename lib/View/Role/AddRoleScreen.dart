import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Component/Buttons/PrimaryButton.dart';
import 'package:deep_manage_app/Component/GlobalScaffold/GlobalScaffold.dart';
import 'package:deep_manage_app/Component/Inputs/TextInputField.dart';
import 'package:deep_manage_app/Component/SnackBar/SuccessSnackBar.dart';
import 'package:deep_manage_app/Component/SnackBar/WarningSnackBar.dart';
import 'package:deep_manage_app/Styles/Color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Role/RoleBloc.dart';
import '../../Bloc/Role/RoleEvent.dart';
import '../../Const/permisssions.dart';
import '../../Styles/AppText.dart';
import '../../Component/Permission/CategorizedPermissionSelector.dart';

class AddRoleScreen extends StatefulWidget {
  const AddRoleScreen({super.key});

  @override
  State<AddRoleScreen> createState() => _AddRoleScreenState();
}

class _AddRoleScreenState extends State<AddRoleScreen> {
  final TextEditingController _nameController = TextEditingController();
  List<String> selectedPermissions = [];
  bool isLoading = false;

  bool get isAllSelected => selectedPermissions.length == allPermissions.length;

  bool get isNoneSelected => allPermissions.isEmpty;

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).createNewRole,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            // Role Name Field
            Text(AppLocalizations.of(context).roleName,
              style: AppText.SubHeadingText(),
            ),
            const SizedBox(height: 8),
            TextInputField(
              controller: _nameController,
              label: AppLocalizations.of(context).enterRoleName,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Role name cannot be empty';
                }

                if (value.trim().length < 2 || value.trim().length > 100) {
                  return 'Role name must be between 2 and 100 characters';
                }

                return null; // valid
              },
            ),
            const SizedBox(height: 28),

            // Permissions Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context).permissions2,
                  style: AppText.SubHeadingText(),
                ),
                Text(
                  "${selectedPermissions.length} selected",
                  style: AppText.BodyTextBold()
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context).selectPermissionsForThisRole,
              style: AppText.BodyText()
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: isAllSelected
                      ? null
                      : () {
                    setState(() {
                      selectedPermissions.clear();
                      selectedPermissions.addAll(allPermissions);
                    });
                  },
                  icon: const Icon(Icons.select_all),
                  label: Text(AppLocalizations.of(context).selectAll),
                ),
                TextButton.icon(
                  onPressed: isNoneSelected
                      ? null
                      : () {
                    setState(() {
                      selectedPermissions.clear();
                    });
                  },
                  icon: const Icon(Icons.remove_done),
                  label: Text(AppLocalizations.of(context).unselectAll),
                ),
              ],
            ),
            //const SizedBox(height: 12),


            // Permissions List
            Expanded(
              child: SingleChildScrollView(
                child: CategorizedPermissionSelector(
                  allPermissions: allPermissions,
                  selectedPermissions: selectedPermissions,
                  onChanged: (updated) {
                    setState(() {
                      selectedPermissions = updated;
                    });
                  },
                ),
              ),
            ),

            // Create Button
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: PrimaryButton(
                text: AppLocalizations.of(context).create,
                onPressed: isLoading ? null : _createRole,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createRole() async {
    if (_nameController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).roleNameCannotBeEmpty);
      return;
    }

    if (selectedPermissions.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).selectAtLeastOnePermission);
      return;
    }

    setState(() => isLoading = true);

    try {
      final repo = context.read<RoleBloc>().roleRepository;

      await repo.createRole(
        _nameController.text.trim(),
        selectedPermissions,
      );

      SuccessSnackBar.show(context, message: AppLocalizations.of(context).roleCreatedSuccessfully);

      context.read<RoleBloc>().add(LoadRoles());
      Navigator.pop(context);
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }
}