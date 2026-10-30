import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Deposit/DepositBloc.dart';
import '../../Bloc/Deposit/DepositEvent.dart';
import '../../Bloc/Deposit/DepositState.dart';
import '../../Bloc/DepositCategory/DepositCategoryBloc.dart';
import '../../Bloc/DepositCategory/DepositCategoryEvent.dart';
import '../../Bloc/DepositCategory/DepositCategoryState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Warehouse/WarehouseBloc.dart';
import '../../Bloc/Warehouse/WarehouseEvent.dart';
import '../../Bloc/Warehouse/WarehouseState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/DepositCategory/DepositCategoryModel.dart';

class UpdateDepositScreen extends StatefulWidget {
  final String depositId;

  const UpdateDepositScreen({super.key, required this.depositId});

  @override
  State<UpdateDepositScreen> createState() => _UpdateDepositScreenState();
}

class _UpdateDepositScreenState extends State<UpdateDepositScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = false;
  bool _initialDataLoaded = false;
  List<DepositCategoryModel> _categories = [];
  bool _loadingCategories = true;
  bool _categoriesError = false;

  final List<String> _statusOptions = ['PAID', 'UNPAID', 'DUE'];
  String _selectedStatus = 'PAID';

  String? _selectedCategoryId;
  String? _selectedCategoryName;

  String? userId;
  String? warehouseId;
  String? warehouseName;
  String? outletId;
  String? outletName;
  String? paymentTypeId;
  String? paymentTypeName;

  // Store the original category ID from the deposit
  String? _originalCategoryId;

  late final List<DropdownMenuItem<String>> statusMenuItems = _statusOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DepositBloc>().add(LoadDepositById(widget.depositId));
      context.read<DepositCategoryBloc>().add(LoadDepositCategory());
      context.read<UserBloc>().add(LoadUser());
      context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
      context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
      context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).updateDeposit,
      body: MultiBlocListener(
        listeners: [
          BlocListener<DepositBloc, DepositState>(
            listener: (context, state) {
              if (state is DepositLoadedSingle && !_initialDataLoaded) {
                final deposit = state.deposit;
                _nameController.text = deposit.name;
                _amountController.text = deposit.amount.toString();
                _descriptionController.text = deposit.description;
                _selectedStatus = deposit.status;
                userId = deposit.userId;
                warehouseId = deposit.warehouseId;
                outletId = deposit.outletId;
                paymentTypeId = deposit.paymentTypeId;

                // Store the original category ID
                _originalCategoryId = deposit.categoryId?.toString();

                // Only set the selected category if categories are already loaded
                if (_categories.isNotEmpty) {
                  _updateSelectedCategoryFromOriginalId();
                } else {
                  // Temporarily store the original ID
                  _selectedCategoryId = _originalCategoryId;
                }

                _initialDataLoaded = true;
                setState(() {});
              }

              if (state is DepositUpdated) {
                SuccessSnackBar.show(context, message: AppLocalizations.of(context).depositUpdatedSuccessfully2);
                Navigator.pop(context);
              }

              if (state is DepositError) {
                WarningSnackBar.show(context, message: state.message);
                setState(() => _isLoading = false);
              }
            },
          ),
          BlocListener<DepositCategoryBloc, DepositCategoryState>(
            listener: (context, categoryState) {
              if (categoryState is DepositCategoryLoaded) {
                setState(() {
                  _categories = categoryState.depositCategories;
                  _loadingCategories = false;
                  _categoriesError = false;
                });

                if (_originalCategoryId != null) {
                  _updateSelectedCategoryFromOriginalId();
                } else if (_categories.isNotEmpty && _selectedCategoryId == null) {
                  _selectedCategoryId = _categories.first.id.toString();
                  _selectedCategoryName = _categories.first.name;
                }
              }

              if (categoryState is DepositCategoryLoading) {
                setState(() {
                  _loadingCategories = true;
                  _categoriesError = false;
                });
              }

              if (categoryState is DepositCategoryError) {
                setState(() {
                  _loadingCategories = false;
                  _categoriesError = true;
                });
                WarningSnackBar.show(context, message: "Failed to load categories: ${categoryState.message}");
              }
            },
          ),
        ],
        child: BlocBuilder<DepositBloc, DepositState>(
          builder: (context, state) {
            if (state is DepositLoading && !_initialDataLoaded) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(AppLocalizations.of(context).loadingDepositData,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context).depositInformation,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _nameController,
                    label: AppLocalizations.of(context).depositName,
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _amountController,
                    label: AppLocalizations.of(context).amount2,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  _buildCategoryDropdown(),
                  const SizedBox(height: 16),

                  DropDownInputField<String>(
                    value: _selectedStatus,
                    label: AppLocalizations.of(context).status2,
                    items: statusMenuItems,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedStatus = newValue;
                        });
                      }
                    },
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select status';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // User Selector
                  BlocBuilder<UserBloc, UserState>(
                    builder: (context, state) {
                      if (state is UserLoaded) {
                        final users = state.users.where((u) => !u.deleted).toList();

                        String? validUserId = userId;
                        if (userId != null && !users.any((u) => u.userId == userId)) {
                          validUserId = null;
                        }

                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).assignedUserOptional,
                          value: validUserId,
                          items: users
                              .map((u) => DropdownMenuItem<String>(
                            value: u.userId,
                            child: Text("${u.firstName} ${u.lastName}"),
                          ))
                              .toList(),
                          onChanged: (v) {
                            setState(() {
                              userId = v;
                            });
                          },
                        );
                      }
                      if (state is UserLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).assignedUserOptional,
                        value: null,
                        items: const [],
                        enabled: false,
                        onChanged: (_) {},
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Warehouse Selector
                  BlocBuilder<WarehouseBloc, WarehouseState>(
                    builder: (context, state) {
                      if (state is WarehouseLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).warehouse2,
                          value: warehouseId,
                          items: state.warehouses
                              .where((w) => !w.deleted)
                              .map((w) => DropdownMenuItem<String>(
                            value: w.id,
                            child: Text(w.name),
                          ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              final selectedWarehouse = state.warehouses
                                  .firstWhere((w) => w.id == v);
                              setState(() {
                                warehouseId = v;
                                warehouseName = selectedWarehouse.name;
                              });
                            }
                          },
                        );
                      }
                      if (state is WarehouseLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Text(AppLocalizations.of(context).errorLoadingWarehouses2);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Outlet Selector
                  BlocBuilder<OutletBloc, OutletState>(
                    builder: (context, state) {
                      if (state is OutletLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).outlet2,
                          value: outletId,
                          items: state.outlets
                              .where((o) => !o.deleted)
                              .map((o) => DropdownMenuItem<String>(
                            value: o.id,
                            child: Text(o.name),
                          ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              final selectedOutlet = state.outlets
                                  .firstWhere((o) => o.id == v);
                              setState(() {
                                outletId = v;
                                outletName = selectedOutlet.name;
                              });
                            }
                          },
                        );
                      }
                      if (state is OutletLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Text(AppLocalizations.of(context).errorLoadingOutlets2);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Payment Type Selector
                  BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
                    builder: (context, state) {
                      if (state is PaymentTypeLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).paymentType,
                          value: paymentTypeId,
                          items: state.paymentTypes
                              .where((p) => !p.deleted)
                              .map((p) => DropdownMenuItem<String>(
                            value: p.id,
                            child: Text(p.name),
                          ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              final selectedPaymentType = state.paymentTypes
                                  .firstWhere((p) => p.id == v);
                              setState(() {
                                paymentTypeId = v;
                                paymentTypeName = selectedPaymentType.name;
                              });
                            }
                          },
                        );
                      }
                      if (state is PaymentTypeLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Text(AppLocalizations.of(context).errorLoadingPaymentTypes2);
                    },
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _descriptionController,
                    label: AppLocalizations.of(context).description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: PrimaryButton(
                      onPressed: _updateDeposit,
                      isLoading: _isLoading,
                      text: AppLocalizations.of(context)?.updateDeposit ?? 'Update Deposit',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Debug button to manually trigger category load
                  if (_loadingCategories || _categoriesError)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (kDebugMode) print('Manually reloading categories...');
                          setState(() {
                            _loadingCategories = true;
                            _categoriesError = false;
                          });
                          context.read<DepositCategoryBloc>().add(LoadDepositCategory());
                        },
                        child: Text(AppLocalizations.of(context).retryLoadingCategories),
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

  // Helper method to update selected category from original ID
  void _updateSelectedCategoryFromOriginalId() {
    if (_originalCategoryId != null && _categories.isNotEmpty) {
      if (kDebugMode) print('Looking for category with ID: $_originalCategoryId');
      if (kDebugMode) print('Available IDs: ${_categories.map((c) => c.id.toString()).toList()}');

      try {
        final matchingCategory = _categories.firstWhere(
              (category) => category.id.toString() == _originalCategoryId,
        );

        _selectedCategoryId = matchingCategory.id.toString();
        _selectedCategoryName = matchingCategory.name;

        if (kDebugMode) print('Found matching category: $_selectedCategoryId ($_selectedCategoryName)');
      } catch (e) {
        if (kDebugMode) print('Category not found, using first category as fallback');
        _selectedCategoryId = _categories.first.id.toString();
        _selectedCategoryName = _categories.first.name;
      }

      setState(() {});
    }
  }

  Widget _buildCategoryDropdown() {
    if (kDebugMode) print('Building category dropdown');
    if (kDebugMode) print('_loadingCategories: $_loadingCategories');
    if (kDebugMode) print('_categoriesError: $_categoriesError');
    if (kDebugMode) print('_categories length: ${_categories.length}');
    if (kDebugMode) print('_selectedCategoryId: $_selectedCategoryId');

    if (_loadingCategories) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).category2,
            style: AppText.BodyText(),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 12),
                Text(AppLocalizations.of(context).loadingCategories),
              ],
            ),
          ),
        ],
      );
    }

    if (_categoriesError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context).category2,
            style: AppText.BodyText(),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.red),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(AppLocalizations.of(context).failedToLoadCategoriesPleaseCheckYourConnectionAndTryAgain,
                  style: TextStyle(color: Colors.red),
                ),
                SizedBox(height: 8),
                Text(
                  "You can continue without selecting a category, but the deposit may not save properly.",
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (_categories.isEmpty) {
      return DropDownInputField<String>(
        value: null,
        label: '${AppLocalizations.of(context).category2} *',
        items: const [],
        onChanged: (value) {},
        enabled: false,
        hintText: AppLocalizations.of(context).noCategoryCreatedCreateFirst,
      );
    }

    final categoryItems = _categories.map((category) {
      return DropdownMenuItem<String>(
        value: category.id.toString(),
        child: Text(category.name),
      );
    }).toList();

    return DropDownInputField<String>(
      value: _selectedCategoryId,
      label: '${AppLocalizations.of(context).category2} *',
      items: categoryItems,
      onChanged: (String? newValue) {
        setState(() {
          _selectedCategoryId = newValue;
          if (newValue != null) {
            try {
              final selectedCategory = _categories.firstWhere(
                    (category) => category.id.toString() == newValue,
              );
              _selectedCategoryName = selectedCategory.name;
            } catch (e) {
              if (_categories.isNotEmpty) {
                _selectedCategoryId = _categories.first.id.toString();
                _selectedCategoryName = _categories.first.name;
              }
            }
          }
        });
      },
      validator: (String? value) {
        if (value == null || value.isEmpty) {
          return 'Please select category';
        }
        return null;
      },
    );
  }

  Future<void> _updateDeposit() async {
    if (kDebugMode) print('=== UPDATE DEPOSIT DEBUG ===');
    if (kDebugMode) print('Name: ${_nameController.text}');
    if (kDebugMode) print('Amount: ${_amountController.text}');
    if (kDebugMode) print('Category ID: $_selectedCategoryId');
    if (kDebugMode) print('Category Name: $_selectedCategoryName');
    if (kDebugMode) print('Original Category ID: $_originalCategoryId');
    if (kDebugMode) print('Status: $_selectedStatus');
    if (kDebugMode) print('Description: ${_descriptionController.text}');
    if (kDebugMode) print('Categories loaded: ${_categories.isNotEmpty}');
    if (kDebugMode) print('===========================');

    // Validation
    if (_nameController.text.isEmpty ||
        _amountController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillNameAndAmountFields);
      return;
    }

    // Warn but don't block if category is not selected
    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).noCategorySelectedUsingDefaultCategory);
      if (_categories.isNotEmpty) {
        _selectedCategoryId = _categories.first.id.toString();
        _selectedCategoryName = _categories.first.name;
      }
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidAmount);
      return;
    }

    setState(() => _isLoading = true);

    final now = DateTime.now();

    final updatedData = {
      "name": _nameController.text.trim(),
      "amount": amount,
      "description": _descriptionController.text.trim(),
      "userId": userId,
      "warehouseId": warehouseId != null ? int.tryParse(warehouseId!) : null,
      "outletId": outletId != null ? int.tryParse(outletId!) : null,
      "paymentType": paymentTypeId != null ? int.tryParse(paymentTypeId!) : null,
      "status": _selectedStatus,
      "category": {"id": int.tryParse(_selectedCategoryId!) ?? 1,},
      "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
    };

    if (kDebugMode) print('Sending update data: $updatedData');

    try {
      context.read<DepositBloc>().add(UpdateDeposit(widget.depositId, updatedData));
    } catch (e) {
      if (kDebugMode) print('Error updating deposit: $e');
      WarningSnackBar.show(context, message: "Error: ${e.toString()}");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}