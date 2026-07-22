import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentBloc.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentEvent.dart';
import '../../Bloc/StockAdjustment/StockAdjustmentState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/Warehouse/WarehouseBloc.dart';
import '../../Bloc/Warehouse/WarehouseEvent.dart';
import '../../Bloc/Warehouse/WarehouseState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/StockAdjustment/StockAdjustmentModel.dart';

class AddStockAdjustmentScreen extends StatefulWidget {
  const AddStockAdjustmentScreen({super.key});

  @override
  State<AddStockAdjustmentScreen> createState() => _AddStockAdjustmentScreenState();
}

class _AddStockAdjustmentScreenState extends State<AddStockAdjustmentScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();

  String? _selectedWarehouseId;
  String? _selectedWarehouseName;
  String? _selectedOutletId;
  String? _selectedOutletName;
  String _adjustmentType = 'INCREASE';
  
  List<Map<String, dynamic>> _stockItems = [];

  bool _isLoading = false;
  String _currentUserId = '';
  String _currentUserName = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
    context.read<ProductBloc>().add(LoadProduct());
    context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? '';
      _currentUserName = prefs.getString('userName') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addStockAdjustment,
      body: BlocConsumer<StockAdjustmentBloc, StockAdjustmentState>(
        listener: (context, state) {
          if (state is StockAdjustmentCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).stockAdjustmentRecordedSuccessfully);
            Navigator.pop(context);
          }
          if (state is StockAdjustmentError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).reference2,
                  hintText: AppLocalizations.of(context).enterReference,
                ),
                const SizedBox(height: 16),
                
                BlocBuilder<WarehouseBloc, WarehouseState>(
                  builder: (context, state) {
                    if (state is WarehouseLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).warehouse,
                        value: _selectedWarehouseId,
                        items: state.warehouses
                            .where((w) => !w.deleted)
                            .map((w) => DropdownMenuItem<String>(
                                  value: w.id,
                                  child: Text(w.name),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final w = state.warehouses.firstWhere((w) => w.id == v);
                            setState(() {
                              _selectedWarehouseId = v;
                              _selectedWarehouseName = w.name;
                            });
                          }
                        },
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
                const SizedBox(height: 16),
                
                BlocBuilder<OutletBloc, OutletState>(
                  builder: (context, state) {
                    if (state is OutletLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).outlet,
                        value: _selectedOutletId,
                        items: state.outlets
                            .where((o) => !o.deleted)
                            .map((o) => DropdownMenuItem<String>(
                                  value: o.id,
                                  child: Text(o.name),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final o = state.outlets.firstWhere((o) => o.id == v);
                            setState(() {
                              _selectedOutletId = v;
                              _selectedOutletName = o.name;
                            });
                          }
                        },
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
                const SizedBox(height: 16),

                DropDownInputField<String>(
                  label: AppLocalizations.of(context).adjustmentType2,
                  value: _adjustmentType,
                  items:  [
                    DropdownMenuItem(value: 'INCREASE', child: Text(AppLocalizations.of(context).increase)),
                    DropdownMenuItem(value: 'DECREASE', child: Text(AppLocalizations.of(context).decrease)),
                    DropdownMenuItem(value: 'CORRECTION', child: Text(AppLocalizations.of(context).correction)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _adjustmentType = v;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),

                TextInputField(
                  controller: _reasonController,
                  label: AppLocalizations.of(context).reason2,
                  hintText: AppLocalizations.of(context).enterReasonForAdjustment,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context).adjustmentItems, style: AppText.SubHeadingText()),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: _addItem,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),

                if (_stockItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(AppLocalizations.of(context).noItemsAddedClickTheButtonToAddItems,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),

                ..._stockItems.asMap().entries.map(
                      (e) => _itemCard(e.key, e.value),
                    ),

                if (_stockItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalItems2,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade800,
                            ),
                          ),
                          Text(
                            _stockItems.length.toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.blue.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                PrimaryButton(
                  text: _isLoading ? "Saving..." : "Record Adjustment",
                  onPressed: _isLoading ? null : _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _itemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = item['quantity'] ?? 0.0;
    final type = item['type'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '$productName ${productCode.isNotEmpty ? '($productCode)' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                      onPressed: () => _editItem(index),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => _deleteItem(index),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quantity: ${quantity.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Type: $type',
                    style: TextStyle(
                      color: type == 'INCREASE' ? Colors.green : (type == 'DECREASE' ? Colors.red : Colors.orange),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _deleteItem(int index) {
    setState(() => _stockItems.removeAt(index));
  }

  void _editItem(int index) {
    showDialog(
      context: context,
      builder: (_) => _StockAdjustmentItemDialog(
        defaultType: _adjustmentType,
        existingItem: _stockItems[index],
        onSave: (item) {
          setState(() => _stockItems[index] = item);
        },
      ),
    );
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (_) => _StockAdjustmentItemDialog(
        defaultType: _adjustmentType,
        onSave: (item) {
          setState(() => _stockItems.add(item));
        },
      ),
    );
  }

  void _submit() async {
    if (_referenceController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAReference);
      return;
    }

    if (_selectedWarehouseId == null && _selectedOutletId == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAWarehouseOrOutlet);
      return;
    }

    if (_reasonController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAReason);
      return;
    }

    if (_stockItems.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseAddAtLeastOneAdjustmentItem);
      return;
    }

    if (_currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).userNotAuthenticated);
      return;
    }

    setState(() => _isLoading = true);

    final model = StockAdjustmentModel(
      id: '',
      reference: _referenceController.text.trim(),
      warehouseId: _selectedWarehouseId ?? '',
      outletId: _selectedOutletId ?? '',
      reason: _reasonController.text.trim(),
      adjustmentType: _adjustmentType,
      adjustedById: _currentUserId,
      stockItems: _stockItems,
    );

    context.read<StockAdjustmentBloc>().add(CreateStockAdjustment(model));
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _reasonController.dispose();
    super.dispose();
  }
}

class _StockAdjustmentItemDialog extends StatefulWidget {
  final String defaultType;
  final Map<String, dynamic>? existingItem;
  final Function(Map<String, dynamic>) onSave;

  const _StockAdjustmentItemDialog({
    required this.defaultType,
    this.existingItem,
    required this.onSave,
  });

  @override
  State<_StockAdjustmentItemDialog> createState() => _StockAdjustmentItemDialogState();
}

class _StockAdjustmentItemDialogState extends State<_StockAdjustmentItemDialog> {
  String? _productId;
  String? _productName;
  String? _productCode;
  double _quantity = 0.0;
  late String _type;

  @override
  void initState() {
    super.initState();
    _type = widget.defaultType;
    if (widget.existingItem != null) {
      _productId = widget.existingItem!['productId']?.toString();
      _productName = widget.existingItem!['productName']?.toString();
      _productCode = widget.existingItem!['productCode']?.toString();
      _quantity = widget.existingItem!['quantity'] ?? 0.0;
      _type = widget.existingItem!['type'] ?? widget.defaultType;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const AlertDialog(content: Center(child: CircularProgressIndicator()));
        }
        if (state is ProductLoaded) {
          final products = state.products.where((p) => !p.deleted).toList();
          
          if (_productId == null && products.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                _productId = products.first.id;
                _productName = products.first.name;
                _productCode = products.first.code;
              });
            });
          }

          return AlertDialog(
            title: Text(widget.existingItem == null ? "Add Adjustment Item" : "Edit Adjustment Item"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropDownInputField<String>(
                    label: AppLocalizations.of(context).product2,
                    value: _productId,
                    items: products
                        .map((p) => DropdownMenuItem<String>(
                              value: p.id,
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width * 0.6,
                                child: Text(
                                  "${p.name} (${p.code ?? ''})",
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        final selectedProduct = products.firstWhere((p) => p.id == v);
                        setState(() {
                          _productId = v;
                          _productName = selectedProduct.name;
                          _productCode = selectedProduct.code;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  TextInputField(
                    label: AppLocalizations.of(context).quantity2,
                    keyboardType: TextInputType.number,
                    hintText: _quantity > 0 ? _quantity.toString() : "Enter quantity",
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => _quantity = parsed);
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  DropDownInputField<String>(
                    label: AppLocalizations.of(context).type2,
                    value: _type,
                    items:  [
                      DropdownMenuItem(value: 'INCREASE', child: Text(AppLocalizations.of(context).increase)),
                      DropdownMenuItem(value: 'DECREASE', child: Text(AppLocalizations.of(context).decrease)),
                      DropdownMenuItem(value: 'CORRECTION', child: Text(AppLocalizations.of(context).correction)),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _type = v;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context).cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_productId == null || _productId!.isEmpty) {
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAProduct);
                    return;
                  }
                  if (_quantity <= 0) {
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).quantityMustBeGreaterThan0);
                    return;
                  }

                  widget.onSave({
                    'productId': _productId!,
                    'productName': _productName ?? 'Unknown Product',
                    'productCode': _productCode ?? '',
                    'quantity': _quantity,
                    'type': _type,
                  });

                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context).save),
              ),
            ],
          );
        }
        return AlertDialog(content: Center(child: Text(AppLocalizations.of(context).errorLoadingProducts2)));
      },
    );
  }
}
