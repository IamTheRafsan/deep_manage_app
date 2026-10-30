import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Expense/ExpenseBloc.dart';
import '../../Bloc/Expense/ExpenseEvent.dart';
import '../../Bloc/Expense/ExpenseState.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryBloc.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryEventBloc.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryStateBloc.dart';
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
import '../../Model/ExpenseCategory/ExpenseCategoryModel.dart';

class UpdateExpenseScreen extends StatefulWidget {
  final String expenseId;

  const UpdateExpenseScreen({super.key, required this.expenseId});

  @override
  State<UpdateExpenseScreen> createState() => _UpdateExpenseScreenState();
}

class _UpdateExpenseScreenState extends State<UpdateExpenseScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = false;
  bool _initialDataLoaded = false;
  List<ExpenseCategoryModel> _categories = [];
  bool _loadingCategories = true;
  String? _categoriesError;

  final List<String> _statusOptions = ['PAID', 'UNPAID', 'DUE'];
  String _selectedStatus = 'DUE';

  String? _selectedCategoryId;
  String? _selectedCategoryName;
  String? _selectedPaymentType;
  String? userId;
  String? warehouseId;
  String? warehouseName;
  String? outletId;
  String? outletName;
  String? paymentTypeId;
  String? paymentTypeName;

  late final List<DropdownMenuItem<String>> statusMenuItems = _statusOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

  @override
  void initState() {
    super.initState();
    if (kDebugMode) print('UpdateExpenseScreen initState called for expense ID: ${widget.expenseId}');

    // Load data after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (kDebugMode) print('Loading expense and categories...');
      context.read<ExpenseBloc>().add(LoadExpenseById(widget.expenseId));
      context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
      context.read<UserBloc>().add(LoadUser());
      context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
      context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
      context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    });
  }

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) print('UpdateExpenseScreen build called');
    if (kDebugMode) print('_loadingCategories: $_loadingCategories');
    if (kDebugMode) print('_categories length: ${_categories.length}');
    if (kDebugMode) print('_categoriesError: $_categoriesError');

    return GlobalScaffold(
      title: AppLocalizations.of(context).updateExpense,
      body: MultiBlocListener(
        listeners: [
          BlocListener<ExpenseBloc, ExpenseState>(
            listener: (context, state) {
              if (kDebugMode) print('ExpenseBloc state: ${state.runtimeType}');

              if (state is ExpenseLoadedSingle && !_initialDataLoaded) {
                if (kDebugMode) print('Expense loaded: ${state.expense.name}');
                final expense = state.expense;
                _nameController.text = expense.name;
                _amountController.text = expense.amount.toString();
                _descriptionController.text = expense.description;
                _selectedStatus = expense.status;
                _selectedCategoryId = expense.categoryId;
                _selectedCategoryName = expense.categoryName;

                if (kDebugMode) print('Loaded category ID: $_selectedCategoryId');
                if (kDebugMode) print('Loaded category name: $_selectedCategoryName');

                _initialDataLoaded = true;
                setState(() {});
              }

              if (state is ExpenseUpdated) {
                SuccessSnackBar.show(context, message: AppLocalizations.of(context).expenseUpdatedSuccessfully2);
                Navigator.pop(context);
              }

              if (state is ExpenseError) {
                WarningSnackBar.show(context, message: state.message);
                setState(() => _isLoading = false);
              }
            },
          ),
          BlocListener<ExpenseCategoryBloc, ExpenseCategoryState>(
            listener: (context, categoryState) {
              if (kDebugMode) print('ExpenseCategoryBloc state: ${categoryState.runtimeType}');

              if (categoryState is ExpenseCategoryLoading) {
                if (kDebugMode) print('Categories loading...');
                setState(() {
                  _loadingCategories = true;
                  _categoriesError = null;
                });
              }

              if (categoryState is ExpenseCategoryLoaded) {
                if (kDebugMode) print('Categories loaded successfully');
                if (kDebugMode) print('Number of categories: ${categoryState.expenseCategories.length}');

                setState(() {
                  _categories = categoryState.expenseCategories;
                  _loadingCategories = false;
                  _categoriesError = null;
                });

                // Log categories
                if (_categories.isNotEmpty) {
                  if (kDebugMode) print('Available categories:');
                  for (var category in _categories) {
                    if (kDebugMode) print('  ${category.id}: ${category.name}');
                  }
                }
              }

              if (categoryState is ExpenseCategoryError) {
                if (kDebugMode) print('Categories error: ${categoryState.message}');
                setState(() {
                  _loadingCategories = false;
                  _categoriesError = categoryState.message;
                });
              }
            },
          ),
        ],
        child: BlocBuilder<ExpenseBloc, ExpenseState>(
          builder: (context, state) {
            if (state is ExpenseLoading && !_initialDataLoaded) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(AppLocalizations.of(context).loadingExpenseData,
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
                  Text(AppLocalizations.of(context).expenseInformation,
                    style: AppText.SubHeadingText(),
                  ),
                  const SizedBox(height: 16),

                  TextInputField(
                    controller: _nameController,
                    label: AppLocalizations.of(context).expenseName,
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
                      setState(() {
                        _selectedStatus = newValue!;
                      });
                    },
                    validator: (String? value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select status';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  //User
                  BlocBuilder<UserBloc, UserState>(
                    builder: (context, state) {
                      if (state is UserLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).assignedUser,
                          value: userId,
                          items: state.users
                              .where((u) => !u.deleted) // Filter out deleted
                              .map((u) => DropdownMenuItem<String>(
                            value: u.userId,
                            child: Text("${u.firstName} ${u.lastName}"),
                          ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              final selectedUser = state.users
                                  .firstWhere((u) => u.userId == v);
                              setState(() {
                                userId = v;
                              });
                            }
                          },
                        );
                      }
                      if (state is UserLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Text(AppLocalizations.of(context).errorLoadingSuppliers);
                    },
                  ),
                  const SizedBox(height: 16),

                  /// Warehouse
                  BlocBuilder<WarehouseBloc, WarehouseState>(
                    builder: (context, state) {
                      if (state is WarehouseLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).warehouse2,
                          value: warehouseId,
                          items: state.warehouses
                              .where((w) => !w.deleted) // Filter out deleted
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

                  /// Outlet
                  BlocBuilder<OutletBloc, OutletState>(
                    builder: (context, state) {
                      if (state is OutletLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).outlet2,
                          value: outletId,
                          items: state.outlets
                              .where((o) => !o.deleted) // Filter out deleted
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

                  /// Payment Type
                  BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
                    builder: (context, state) {
                      if (state is PaymentTypeLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).paymentType,
                          value: paymentTypeId,
                          items: state.paymentTypes
                              .where((p) => !p.deleted) // Filter out deleted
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
                      onPressed: _updateExpense,
                      isLoading: _isLoading,
                      text: AppLocalizations.of(context)?.updateExpense ?? 'Update Expense',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Debug button to retry loading categories
                  if (_categoriesError != null || _loadingCategories)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (kDebugMode) print('Retrying to load categories...');
                          setState(() {
                            _loadingCategories = true;
                            _categoriesError = null;
                          });
                          context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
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
                Text(AppLocalizations.of(context).loadingExpenseCategories),
              ],
            ),
          ),
        ],
      );
    }

    if (_categoriesError != null) {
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Error loading categories: $_categoriesError",
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 8),
                Text(AppLocalizations.of(context).youCanStillUpdateOtherFields,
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
        label: AppLocalizations.of(context).category2,
        items: const [],
        hintText: AppLocalizations.of(context).noCategoryCreatedCreateFirst,
        enabled: false,
        onChanged: (_) {},
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppLocalizations.of(context).category2,
          style: AppText.BodyText(),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCategoryId,
                isExpanded: true,
                hint: Text(AppLocalizations.of(context).selectCategory),
                items: _categories.map((category) {
                  if (kDebugMode) print('Dropdown item: ${category.id} - ${category.name}');
                  return DropdownMenuItem<String>(
                    value: category.id,
                    child: Text(category.name),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (kDebugMode) print('Category selected: $newValue');
                  setState(() {
                    _selectedCategoryId = newValue;
                    if (newValue != null) {
                      try {
                        final selectedCategory = _categories.firstWhere(
                              (category) => category.id == newValue,
                        );
                        _selectedCategoryName = selectedCategory.name;
                        if (kDebugMode) print('Category name set to: $_selectedCategoryName');
                      } catch (e) {
                        if (kDebugMode) print('Error finding category: $e');
                      }
                    }
                  });
                },
              ),
            ),
          ),
        ),
        if (_selectedCategoryId != null && _selectedCategoryId!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              'Selected: ${_selectedCategoryName ?? "Unknown"}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.green,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _updateExpense() async {
    if (kDebugMode) print('=== UPDATE EXPENSE DEBUG ===');
    if (kDebugMode) print('Name: ${_nameController.text}');
    if (kDebugMode) print('Amount: ${_amountController.text}');
    if (kDebugMode) print('Category ID: $_selectedCategoryId');
    if (kDebugMode) print('Category Name: $_selectedCategoryName');
    if (kDebugMode) print('Status: $_selectedStatus');
    if (kDebugMode) print('Description: ${_descriptionController.text}');
    if (kDebugMode) print('Categories loaded: ${_categories.isNotEmpty}');
    if (kDebugMode) print('===========================');

    // Validation
    if (_nameController.text.isEmpty || _amountController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillNameAndAmountFields);
      return;
    }

    if (_selectedCategoryId == null || _selectedCategoryId!.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).noCategorySelectedUsingDefault);
      if (_categories.isNotEmpty) {
        _selectedCategoryId = _categories.first.id;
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
      "status": _selectedStatus,
      "userId": userId,
      "warehouseId": warehouseId,
      "outletId": outletId,
      "paymentType": paymentTypeId != null ? {"id": int.parse(paymentTypeId!)} : null,
      "category": {"id": _selectedCategoryId,},
      "updated_date": "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      "updated_time": "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
    };

    if (kDebugMode) print('Sending update data: $updatedData');

    try {
      context.read<ExpenseBloc>().add(UpdateExpense(widget.expenseId, updatedData));
    } catch (e) {
      if (kDebugMode) print('Error updating expense: $e');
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