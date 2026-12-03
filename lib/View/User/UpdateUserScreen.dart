import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class UpdateUserScreen extends StatefulWidget {
  final String userId;

  const UpdateUserScreen({super.key, required this.userId});

  @override
  State<UpdateUserScreen> createState() => _UpdateUserScreenState();
}

class _UpdateUserScreenState extends State<UpdateUserScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  final List<String> _selectedRoleIds = [];
  final List<String> _selectedRoleNames = [];
  bool _isLoading = false;
  bool _isUserLoaded = false;
  bool _isRolesLoaded = false;
  bool _hasMappedRoles = false;

  List<RoleModel> _availableRoles = [];
  bool _loadingRoles = true;
  List<String> _userRoleIds = [];
  Map<String, String> _roleNameToIdMap = {};

  final List<String> _selectedWarehouseIds = [];
  final List<String> _selectedWarehouseNames = [];
  List<WarehouseModel> _availableWarehouses = [];
  bool _loadingWarehouses = true;
  bool _isWarehousesLoaded = false;

  final List<String> _selectedOutletIds = [];
  final List<String> _selectedOutletNames = [];
  List<OutletModel> _availableOutlets = [];
  bool _loadingOutlets = true;
  bool _isOutletsLoaded = false;

  final List<String> _genderOptions = ['MALE', 'FEMALE'];
  String _selectedGender = 'MALE';
  late final List<DropdownMenuItem<String>> genderMenuItems = _genderOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

  final List<String> _countryOptions = ['Bangladesh'];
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
    context.read<UserBloc>().add(LoadUserById(widget.userId));
    context.read<RoleBloc>().add(LoadRoles());
    context.read<WarehouseBloc>().add(LoadWarehouse());
    context.read<OutletBloc>().add(LoadOutlet());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).updateUser,
      body: MultiBlocListener(
        listeners: [
          BlocListener<UserBloc, UserState>(
            listener: (context, state) {
              if (state is UserLoadedSingle && !_isUserLoaded) {
                final user = state.user;
                String _clean(String val) => (val.trim().toLowerCase() == 'null') ? '' : val.trim();

                _firstNameController.text = _clean(user.firstName);
                _lastNameController.text = _clean(user.lastName);
                _emailController.text = _clean(user.email);
                _mobileController.text = _clean(user.mobile);
                _genderController.text = _clean(user.gender);
                _countryController.text = _clean(user.country);
                _cityController.text = _clean(user.city);
                _addressController.text = _clean(user.address);

                final g = _clean(user.gender).toUpperCase();
                _selectedGender = _genderOptions.contains(g) ? g : 'MALE';

                final c = _clean(user.country);
                _selectedCountry = _countryOptions.contains(c) ? c : 'Bangladesh';

                _userRoleIds = List<String>.from(user.roles);
                _isUserLoaded = true;

                // Pre-populate warehouse/outlet selections from user data
                if (user.warehouses.isNotEmpty) {
                  _selectedWarehouseIds.clear();
                  _selectedWarehouseIds.addAll(user.warehouses);
                  _tryMapWarehouses();
                }
                if (user.outlets.isNotEmpty) {
                  _selectedOutletIds.clear();
                  _selectedOutletIds.addAll(user.outlets);
                  _tryMapOutlets();
                }

                _tryMapRoles();
              }

              if (state is UserUpdated) {
                SuccessSnackBar.show(context, message: AppLocalizations.of(context).userUpdatedSuccessfully2);
                Navigator.pop(context);
              }

              if (state is UserError) {
                WarningSnackBar.show(context, message: state.message);
                setState(() => _isLoading = false);
              }
            },
          ),
          BlocListener<RoleBloc, RoleState>(
            listener: (context, state) {
              if (state is RoleLoaded && !_isRolesLoaded) {
                setState(() {
                  _availableRoles = state.roles;
                  _loadingRoles = false;
                  _isRolesLoaded = true;

                  _roleNameToIdMap = {};
                  for (var role in state.roles) {
                    _roleNameToIdMap[role.name] = role.role_id;
                  }
                });

                _tryMapRoles();
              }
              if (state is RoleError) {
                setState(() {
                  _loadingRoles = false;
                });
                WarningSnackBar.show(context, message: AppLocalizations.of(context).failedToLoadRoles);
              }
            },
          ),
          BlocListener<WarehouseBloc, WarehouseState>(
            listener: (context, state) {
              if (state is WarehouseLoaded) {
                setState(() {
                  _availableWarehouses = state.warehouses;
                  _loadingWarehouses = false;
                  _isWarehousesLoaded = true;
                });
                _tryMapWarehouses();
              }
              if (state is WarehouseError) {
                setState(() {
                  _loadingWarehouses = false;
                });
              }
            },
          ),
          BlocListener<OutletBloc, OutletState>(
            listener: (context, state) {
              if (state is OutletLoaded) {
                setState(() {
                  _availableOutlets = state.outlets;
                  _loadingOutlets = false;
                  _isOutletsLoaded = true;
                });
                _tryMapOutlets();
              }
              if (state is OutletError) {
                setState(() {
                  _loadingOutlets = false;
                });
              }
            },
          ),
        ],
        child: Builder(
          builder: (context) {
            if (!_isUserLoaded || _loadingRoles) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(AppLocalizations.of(context).loadingUserData,
                      style: TextStyle(
                        fontSize: 16,
                        color: color.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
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

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context).gender2,
                        style: AppText.BodyText(),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        child: DropDownInputField<String>(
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
                      ),
                    ],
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
                        label: AppLocalizations.of(context).country,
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
                      onPressed: _updateUser,
                      isLoading: _isLoading,
                      text: AppLocalizations.of(context)?.updateUser ?? 'Update User',
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              )),
            );
          },
        ),
      ),
    );
  }

  void _tryMapRoles() {
    if (_isUserLoaded && _isRolesLoaded && !_hasMappedRoles) {
      _mapUserRoles();
    }
  }

  void _mapUserRoles() {
    if (_hasMappedRoles) return;
    if (_userRoleIds.isEmpty) return;
    if (_availableRoles.isEmpty) return;

    _selectedRoleIds.clear();
    _selectedRoleNames.clear();

    for (var roleIdentifier in _userRoleIds) {
      if (roleIdentifier.startsWith('DeepManageRole')) {
        final role = _availableRoles.firstWhere(
              (r) => r.role_id == roleIdentifier,
          orElse: () => RoleModel(
            role_id: roleIdentifier,
            name: 'Unknown Role',
            created_by_id: null,
            created_by_name: null,
            updated_by_id: null,
            updated_by_name: null,
            permission: [],
            created_date: null,
            created_time: null,
            updated_date: null,
            updated_time: null,
            deleted: false,
            deletedById: null,
            deletedByName: null,
            deletedDate: null,
            deletedTime: null,
          ),
        );
        _selectedRoleIds.add(roleIdentifier);
        _selectedRoleNames.add(role.name);
      }
      else if (_roleNameToIdMap.containsKey(roleIdentifier)) {
        final roleId = _roleNameToIdMap[roleIdentifier]!;
        _selectedRoleIds.add(roleId);
        _selectedRoleNames.add(roleIdentifier);
      }
    }

    _hasMappedRoles = true;
    setState(() {});
  }

  void _tryMapWarehouses() {
    if (!_isUserLoaded || !_isWarehousesLoaded) return;
    if (_selectedWarehouseIds.isEmpty) return;

    _selectedWarehouseNames.clear();
    for (var whId in _selectedWarehouseIds) {
      final match = _availableWarehouses.where((w) => w.id == whId);
      _selectedWarehouseNames.add(match.isNotEmpty ? match.first.name : 'Warehouse #$whId');
    }
    setState(() {});
  }

  void _tryMapOutlets() {
    if (!_isUserLoaded || !_isOutletsLoaded) return;
    if (_selectedOutletIds.isEmpty) return;

    _selectedOutletNames.clear();
    for (var olId in _selectedOutletIds) {
      final match = _availableOutlets.where((o) => o.id == olId);
      _selectedOutletNames.add(match.isNotEmpty ? match.first.name : 'Outlet #$olId');
    }
    setState(() {});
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

  Future<void> _updateUser() async {
    if (_firstNameController.text.isEmpty ||
        _lastNameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _mobileController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    if (!_emailController.text.contains('@')) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidEmail);
      return;
    }

    if (_selectedRoleIds.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAtLeastOneRole);
      return;
    }

    setState(() => _isLoading = true);

    final mobileNumber = _mobileController.text.trim();

    final now = DateTime.now();
    final updatedData = {
      "firstName": _firstNameController.text.trim(),
      "lastName": _lastNameController.text.trim(),
      "email": _emailController.text.trim(),
      "gender": _selectedGender,
      "mobile": mobileNumber,
      "country": _selectedCountry,
      "city": _cityController.text.trim(),
      "address": _addressController.text.trim(),
      "role_id": _selectedRoleIds,
      "password": null,
      "created_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "created_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      "warehouse": _selectedWarehouseIds.map((id) => int.tryParse(id) ?? 0).toList(),
      "outlet": _selectedOutletIds.map((id) => int.tryParse(id) ?? 0).toList(),
    };

    try {
      context.read<UserBloc>().add(UpdateUser(widget.userId, updatedData));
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
    _genderController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}