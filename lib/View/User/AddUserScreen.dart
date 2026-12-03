import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Role/RoleBloc.dart';
import '../../Bloc/Role/RoleEvent.dart';
import '../../Bloc/Role/RoleState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/RoleModel/RoleModel.dart';
import '../../Model/Warehouse/WarehouseModel.dart';
import '../../Model/Outlet/OutletModel.dart';
import '../../Bloc/Warehouse/WarehouseBloc.dart';
import '../../Bloc/Warehouse/WarehouseEvent.dart';
import '../../Bloc/Warehouse/WarehouseState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Styles/AppText.dart';
import '../../Styles/Color.dart';
import 'ViewUserScreen.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  final List<String> _selectedRoleIds = [];
  final List<String> _selectedRoleNames = [];
  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  List<RoleModel> _availableRoles = [];
  bool _loadingRoles = true;
  Map<String, String> _roleNameToIdMap = {};

  final List<String> _selectedWarehouseIds = [];
  final List<String> _selectedWarehouseNames = [];
  List<WarehouseModel> _availableWarehouses = [];
  bool _loadingWarehouses = true;

  final List<String> _selectedOutletIds = [];
  final List<String> _selectedOutletNames = [];
  List<OutletModel> _availableOutlets = [];
  bool _loadingOutlets = true;

  final List<String> _genderOptions = ['MALE', 'FEMALE'];
  String _selectedGender = 'MALE';
  late final List<DropdownMenuItem<String>> genderMenuItems = _genderOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

  final List<String> _countryOptions = [
    'Bangladesh'
  ];
  String _selectedCountry = 'Bangladesh';

  late final List<DropdownMenuItem<String>> countryItems = _countryOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

  @override
  void initState() {
    super.initState();
    context.read<RoleBloc>().add(LoadRoles());
    context.read<WarehouseBloc>().add(LoadWarehouse());
    context.read<OutletBloc>().add(LoadOutlet());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addNewUser,
      body: BlocConsumer<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).userCreatedSuccessfully);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(
                  builder: (context) => ViewUserScreen(),
                ),
                    (route) => route.isFirst,
              );
            });
          }

          if (state is UserError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          return MultiBlocListener(
            listeners: [
              BlocListener<RoleBloc, RoleState>(
                listener: (context, roleState) {
                  if (roleState is RoleLoaded) {
                    setState(() {
                      _availableRoles = roleState.roles;
                      _loadingRoles = false;

                      _roleNameToIdMap = {};
                      for (var role in roleState.roles) {
                        _roleNameToIdMap[role.name] = role.role_id;
                      }
                    });
                  }
                  if (roleState is RoleError) {
                    setState(() {
                      _loadingRoles = false;
                    });
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).failedToLoadRoles);
                  }
                },
              ),
              BlocListener<WarehouseBloc, WarehouseState>(
                listener: (context, warehouseState) {
                  if (warehouseState is WarehouseLoaded) {
                    setState(() {
                      _availableWarehouses = warehouseState.warehouses;
                      _loadingWarehouses = false;
                    });
                  }
                  if (warehouseState is WarehouseError) {
                    setState(() {
                      _loadingWarehouses = false;
                    });
                  }
                },
              ),
              BlocListener<OutletBloc, OutletState>(
                listener: (context, outletState) {
                  if (outletState is OutletLoaded) {
                    setState(() {
                      _availableOutlets = outletState.outlets;
                      _loadingOutlets = false;
                    });
                  }
                  if (outletState is OutletError) {
                    setState(() {
                      _loadingOutlets = false;
                    });
                  }
                },
              ),
            ],
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
              child: FormCard(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context).personalInformation,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextInputField(
                          controller: _firstNameController,
                          label: AppLocalizations.of(context).firstName,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextInputField(
                          controller: _lastNameController,
                          label: AppLocalizations.of(context).lastName,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _emailController,
                    label: AppLocalizations.of(context).email2,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _mobileController,
                    label: AppLocalizations.of(context).mobileNumber,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppLocalizations.of(context).gender2,
                              style: AppText.BodyText(),
                            ),
                            const SizedBox(height: 8),
                            DropDownInputField<String>(
                              value: _selectedGender,
                              label: AppLocalizations.of(context).gender2,
                              items: genderMenuItems,
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedGender = newValue!;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please select gender';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _passwordController,
                    label: AppLocalizations.of(context).password2,
                    obscureText: !_showPassword,
                    suffixIcon: Icon(
                      _showPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onSuffixPressed: () {
                      setState(() => _showPassword = !_showPassword);
                    },
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _confirmPasswordController,
                    label: AppLocalizations.of(context).confirmPassword,
                    obscureText: !_showConfirmPassword,
                    suffixIcon: Icon(
                      _showConfirmPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onSuffixPressed: () {
                      setState(() => _showConfirmPassword = !_showConfirmPassword);
                    },
                  ),

                  const SizedBox(height: 24),

                  Text(AppLocalizations.of(context).addressInformation,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropDownInputField(
                        value: _selectedCountry,
                        label: AppLocalizations.of(context).country2,
                        items: countryItems,
                        onChanged: (String? newValue){
                          setState(() {
                            _selectedCountry = newValue!;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select country';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _cityController,
                    label: AppLocalizations.of(context).city2,
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _addressController,
                    label: AppLocalizations.of(context).address2,
                    maxLines: 2,
                  ),

                  const SizedBox(height: 24),

                  Text(AppLocalizations.of(context).roleAssignment,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  _buildRoleSelection(),

                  const SizedBox(height: 24),

                  Text(AppLocalizations.of(context).warehouseAssignment,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  _buildWarehouseSelection(),

                  const SizedBox(height: 24),

                  Text(AppLocalizations.of(context).outletAssignment,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  _buildOutletSelection(),

                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      onPressed: _isLoading ? null : _createUser,
                      text: _isLoading ? AppLocalizations.of(context).creatingEllipsis : AppLocalizations.of(context).createUser,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              )),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRoleSelection() {
    if (_loadingRoles) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_availableRoles.isEmpty) {
      return Text(AppLocalizations.of(context).noRolesAvailable,
        style: TextStyle(color: color.textMuted),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedRoleNames.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context).selectedRoles,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedRoleNames.map((roleName) {
                  return Chip(
                    label: Text(roleName, style: AppText.BodyText(),),
                    backgroundColor: color.cardBackgroundColor,
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      setState(() {
                        final index = _selectedRoleNames.indexOf(roleName);
                        _selectedRoleNames.removeAt(index);
                        _selectedRoleIds.removeAt(index);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),

        DropDownInputField<String>(
          value: null,
          label: AppLocalizations.of(context).selectRole,
          items: _availableRoles.map((role) {
            return DropdownMenuItem<String>(
              value: role.role_id,
              child: Text(role.name),
            );
          }).toList(),
          onChanged: (String? selectedRoleId) {
            if (selectedRoleId != null) {
              final selectedRole = _availableRoles.firstWhere(
                    (role) => role.role_id == selectedRoleId,
              );

              if (!_selectedRoleIds.contains(selectedRoleId)) {
                setState(() {
                  _selectedRoleIds.add(selectedRoleId);
                  _selectedRoleNames.add(selectedRole.name);
                });
              }
            }
          },
          validator: (value) {
            if (_selectedRoleIds.isEmpty) {
              return 'Please select at least one role';
            }
            return null;
          },
        ),

        const SizedBox(height: 8),
        Text(AppLocalizations.of(context).tipSelectRolesFromDropdownToAssignToUser,
          style: TextStyle(
            fontSize: 12,
            color: color.textMuted,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildWarehouseSelection() {
    if (_loadingWarehouses) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_availableWarehouses.isEmpty) {
      return Text(AppLocalizations.of(context).noWarehousesAvailable,
        style: TextStyle(color: color.textMuted),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedWarehouseNames.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context).selectedWarehouses,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedWarehouseNames.map((name) {
                  return Chip(
                    label: Text(name, style: AppText.BodyText()),
                    backgroundColor: color.cardBackgroundColor,
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      setState(() {
                        final index = _selectedWarehouseNames.indexOf(name);
                        _selectedWarehouseNames.removeAt(index);
                        _selectedWarehouseIds.removeAt(index);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),

        DropDownInputField<String>(
          value: null,
          label: AppLocalizations.of(context).selectWarehouse,
          items: _availableWarehouses.map((warehouse) {
            return DropdownMenuItem<String>(
              value: warehouse.id,
              child: Text(warehouse.name),
            );
          }).toList(),
          onChanged: (String? selectedId) {
            if (selectedId != null && !_selectedWarehouseIds.contains(selectedId)) {
              final selected = _availableWarehouses.firstWhere((w) => w.id == selectedId);
              setState(() {
                _selectedWarehouseIds.add(selectedId);
                _selectedWarehouseNames.add(selected.name);
              });
            }
          },
        ),

        const SizedBox(height: 8),
        Text(AppLocalizations.of(context).tipSelectWarehouse,
          style: TextStyle(
            fontSize: 12,
            color: color.textMuted,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Widget _buildOutletSelection() {
    if (_loadingOutlets) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_availableOutlets.isEmpty) {
      return Text(AppLocalizations.of(context).noOutletsAvailable,
        style: TextStyle(color: color.textMuted),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedOutletNames.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(context).selectedOutlets,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _selectedOutletNames.map((name) {
                  return Chip(
                    label: Text(name, style: AppText.BodyText()),
                    backgroundColor: color.cardBackgroundColor,
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      setState(() {
                        final index = _selectedOutletNames.indexOf(name);
                        _selectedOutletNames.removeAt(index);
                        _selectedOutletIds.removeAt(index);
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),

        DropDownInputField<String>(
          value: null,
          label: AppLocalizations.of(context).selectOutlet,
          items: _availableOutlets.map((outlet) {
            return DropdownMenuItem<String>(
              value: outlet.id,
              child: Text(outlet.name),
            );
          }).toList(),
          onChanged: (String? selectedId) {
            if (selectedId != null && !_selectedOutletIds.contains(selectedId)) {
              final selected = _availableOutlets.firstWhere((o) => o.id == selectedId);
              setState(() {
                _selectedOutletIds.add(selectedId);
                _selectedOutletNames.add(selected.name);
              });
            }
          },
        ),

        const SizedBox(height: 8),
        Text(AppLocalizations.of(context).tipSelectOutlet,
          style: TextStyle(
            fontSize: 12,
            color: color.textMuted,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  Future<void> _createUser() async {
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _mobileController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty ||
        _cityController.text.isEmpty ||
        _addressController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    if (!_emailController.text.contains('@')) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidEmail);
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).passwordsDoNotMatch);
      return;
    }

    if (_selectedRoleIds.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAtLeastOneRole);
      return;
    }

    setState(() => _isLoading = true);

    final mobileNumber = _mobileController.text.trim();

    final now = DateTime.now();
    final userData = {
      "firstName": _firstNameController.text.trim(),
      "lastName": _lastNameController.text.trim(),
      "email": _emailController.text.trim(),
      "gender": _selectedGender,
      "mobile": mobileNumber,
      "country": _selectedCountry,
      "city": _cityController.text.trim(),
      "address": _addressController.text.trim(),
      "role_id": _selectedRoleIds,
      "password": _passwordController.text,
      "created_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "created_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      "warehouse": _selectedWarehouseIds.map((id) => int.tryParse(id) ?? 0).toList(),
      "outlet": _selectedOutletIds.map((id) => int.tryParse(id) ?? 0).toList(),
    };

    if (kDebugMode) print('📤 Creating user with data: $userData');

    try {
      context.read<UserBloc>().add(CreateUser(userData));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}