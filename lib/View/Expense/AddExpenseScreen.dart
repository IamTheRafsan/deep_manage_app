// lib/Screens/Expense/AddExpenseScreen.dart
import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletBloc.dart';
import 'package:deep_manage_app/Bloc/Outlet/OutletEvent.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseBloc.dart';
import 'package:deep_manage_app/Bloc/Warehouse/WarehouseEvent.dart';
import 'package:flutter/material.dart';
import 'package:deep_manage_app/Utility/AppPageRoute.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../Bloc/Expense/ExpenseBloc.dart';
import '../../Bloc/Expense/ExpenseEvent.dart';
import '../../Bloc/Expense/ExpenseState.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryBloc.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryEventBloc.dart';
import '../../Bloc/ExpenseCategory/ExpenseCategoryStateBloc.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Warehouse/WarehouseState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/ExpenseCategory/ExpenseCategoryModel.dart';
import 'ViewExpenseScreen.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isLoading = false;
  List<ExpenseCategoryModel> _categories = [];
  bool _loadingCategories = true;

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

  late final List<DropdownMenuItem<String>> statusMenuItems = _statusOptions
      .map((String value) => DropdownMenuItem<String>(
    value: value,
    child: Text(value),
  ))
      .toList();

  @override
  void initState() {
    super.initState();
    context.read<ExpenseCategoryBloc>().add(LoadExpenseCategory());
    context.read<UserBloc>().add(LoadUser());
    context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addNewExpense,
      body: BlocConsumer<ExpenseBloc, ExpenseState>(
        listener: (context, state) {
          if (state is ExpenseCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).expenseCreatedSuccessfully);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushAndRemoveUntil(
                context,
                AppPageRoute(
                  builder: (context) => ViewExpenseScreen(),
                ),
                    (route) => route.isFirst,
              );
            });
          }

          if (state is ExpenseError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          return BlocListener<ExpenseCategoryBloc, ExpenseCategoryState>(
            listener: (context, categoryState) {
              if (categoryState is ExpenseCategoryLoaded) {
                setState(() {
                  _categories = categoryState.expenseCategories;
                  _loadingCategories = false;
                });
              }
              if (categoryState is ExpenseCategoryError) {
                setState(() {
                  _loadingCategories = false;
                });
                WarningSnackBar.show(context, message: AppLocalizations.of(context).failedToLoadCategories);
              }
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
              child: FormCard(child: Column(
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
                    validator: (value) {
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
                        final users = state.users.where((u) => !u.deleted).toList();

                        String? validUserId = userId;
                        if (userId != null && !users.any((u) => u.userId == userId)) {
                          validUserId = null;
                        }

                        return DropDownInputField<String>(
                          subtitleOf: subtitleLookup(state.users, (u) => u.userId, (u) => u.mobile),
                          label: AppLocalizations.of(context).assignedUserOptional,
                          value: validUserId,
                          // This is correct - using userId as String
                          items: state.users
                              .where((u) => !u.deleted)
                              .map((u) => DropdownMenuItem<String>(
                            value: u.userId,  // ✅ String value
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
                      onPressed: _isLoading ? null : _createExpense,
                      text: _isLoading ? AppLocalizations.of(context).creatingEllipsis : AppLocalizations.of(context).createExpense,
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

  Widget _buildCategoryDropdown() {
    if (_loadingCategories) {
      return const Center(child: CircularProgressIndicator());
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

    return DropDownInputField<String>(
      value: _selectedCategoryId,
      label: AppLocalizations.of(context).category2,
      hintText: AppLocalizations.of(context).selectCategory,
      items: _categories.map((category) {
        return DropdownMenuItem<String>(
          value: category.id,
          child: Text(category.name),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedCategoryId = newValue;
          if (newValue != null) {
            final selected = _categories.firstWhere((c) => c.id == newValue);
            _selectedCategoryName = selected.name;
          }
        });
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select category';
        }
        return null;
      },
    );
  }

  Future<void> _createExpense() async {
    if (_nameController.text.isEmpty ||
        _amountController.text.isEmpty ||
        _selectedCategoryId == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseFillAllRequiredFields);
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAValidAmount);
      return;
    }

    setState(() => _isLoading = true);

    final expenseData = {
      "name": _nameController.text.trim(),
      "amount": amount,
      "description": _descriptionController.text.trim(),
      "userId": userId,
      "warehouseId": warehouseId,
      "outletId": outletId,
      "paymentType": paymentTypeId != null ? int.parse(paymentTypeId!) : null,
      "status": _selectedStatus,
      "category": {"id": int.parse(_selectedCategoryId!)},
    };

    try {
      context.read<ExpenseBloc>().add(CreateExpense(expenseData));
    } catch (e) {
      WarningSnackBar.show(context, message: "Error: $e");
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