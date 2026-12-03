import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/WeightWastage/WeightWastageBloc.dart';
import '../../Bloc/WeightWastage/WeightWastageEvent.dart';
import '../../Bloc/WeightWastage/WeightWastageState.dart';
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
import '../../Component/Inputs/ProductSearchableSelector.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Model/Product/ProductModel.dart';
import '../../Model/WeightWastage/WeightWastageItemModel.dart';
import '../../Styles/AppText.dart';
import '../../Model/WeightWastage/WeightWastageModel.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class AddWeightWastageScreen extends StatefulWidget {
  const AddWeightWastageScreen({super.key});

  @override
  State<AddWeightWastageScreen> createState() => _AddWeightWastageScreenState();
}

class _AddWeightWastageScreenState extends State<AddWeightWastageScreen> {
  final TextEditingController _reasonController = TextEditingController();

  String? _selectedWarehouseId;
  String? _selectedOutletId;
  List<Map<String, dynamic>> _weightWastageItems = [];

  bool _isLoading = false;
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
    context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
    context.read<ProductBloc>().add(LoadProduct());
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addWeightWastage,
      body: BlocConsumer<WeightWastageBloc, WeightWastageState>(
        listener: (context, state) {
          if (state is WeightWastageCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).weightWastageRecordedSuccessfully);
            Navigator.pop(context);
          }
          if (state is WeightWastageError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
            child: FormCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Optional Warehouse Selection
                BlocBuilder<WarehouseBloc, WarehouseState>(
                  builder: (context, state) {
                    if (state is WarehouseLoaded) {
                      final items = [
                        DropdownMenuItem<String>(
                          value: null,
                          child: Text("${AppLocalizations.of(context).warehouse} (None / Optional)"),
                        ),
                        ...state.warehouses
                            .where((w) => !w.deleted)
                            .map((w) => DropdownMenuItem<String>(
                                  value: w.id,
                                  child: Text(w.name),
                                )),
                      ];
                      return DropDownInputField<String>(
                        label: "${AppLocalizations.of(context).warehouse} (Optional)",
                        value: _selectedWarehouseId,
                        items: items,
                        onChanged: (v) {
                          setState(() {
                            _selectedWarehouseId = v;
                          });
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 16),

                /// Optional Outlet Selection
                BlocBuilder<OutletBloc, OutletState>(
                  builder: (context, state) {
                    if (state is OutletLoaded) {
                      final items = [
                        DropdownMenuItem<String>(
                          value: null,
                          child: Text("${AppLocalizations.of(context).outlet} (None / Optional)"),
                        ),
                        ...state.outlets
                            .where((o) => !o.deleted)
                            .map((o) => DropdownMenuItem<String>(
                                  value: o.id,
                                  child: Text(o.name),
                                )),
                      ];
                      return DropDownInputField<String>(
                        label: "${AppLocalizations.of(context).outlet} (Optional)",
                        value: _selectedOutletId,
                        items: items,
                        onChanged: (v) {
                          setState(() {
                            _selectedOutletId = v;
                          });
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                const SizedBox(height: 16),

                /// Reason
                TextInputField(
                  controller: _reasonController,
                  label: AppLocalizations.of(context).reason2,
                  hintText: AppLocalizations.of(context).enterReasonForWeightWastage,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),

                /// Weight Wastage Items
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context).weightWastageItems, style: AppText.SubHeadingText()),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: _addItem,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),

                if (_weightWastageItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      border: Border.all(color: color.inputBorder),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context).noItemsAddedClickTheButtonToAddWeightWastageItems,
                        style: const TextStyle(color: color.textMuted),
                      ),
                    ),
                  ),

                ..._weightWastageItems.asMap().entries.map(
                      (e) => _itemCard(e.key, e.value),
                ),

                // Display totals
                if (_weightWastageItems.isNotEmpty) ...[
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
                            _weightWastageItems.length.toString(),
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
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalWeightWastage2,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade800,
                            ),
                          ),
                          Text(
                            "${_calculateTotalWeightWastage().toStringAsFixed(2)} units",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 30),

                PrimaryButton(
                  text: _isLoading ? AppLocalizations.of(context).savingEllipsis : AppLocalizations.of(context).recordWeightWastage,
                  onPressed: _isLoading ? null : _submit,
                ),
              ],
            )),
          );
        },
      ),
    );
  }

  /// ITEM CARD
  Widget _itemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = item['quantity'] ?? 0.0;
    final reason = item['reason'] ?? '';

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
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                      onPressed: () => _deleteItem(index),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Wastage Amount: ${quantity.toStringAsFixed(2)} units',
              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
            ),
            if (reason.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Reason: $reason',
                style: TextStyle(color: Colors.orange.shade800, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _deleteItem(int index) {
    setState(() => _weightWastageItems.removeAt(index));
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (_) => _WeightWastageItemDialog(
        onSave: (item) {
          setState(() => _weightWastageItems.add(item));
        },
      ),
    );
  }

  double _calculateTotalWeightWastage() {
    return _weightWastageItems.fold(0.0, (sum, item) {
      final quantity = item['quantity'] ?? 0.0;
      return sum + quantity;
    });
  }

  /// SUBMIT
  void _submit() async {
    if (_reasonController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterAReason);
      return;
    }

    if (_weightWastageItems.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseAddAtLeastOneWeightWastageItem);
      return;
    }

    if (_currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).userNotAuthenticated);
      return;
    }

    setState(() => _isLoading = true);

    final weightWastageItems = _weightWastageItems.map((item) {
      return WeightWastageItemModel(
        id: '',
        weightWastageId: '',
        productId: item['productId']?.toString(),
        purchaseItemId: item['purchaseItemId']?.toString(),
        quantity: item['quantity'],
        reason: item['reason']?.toString(),
      );
    }).toList();

    final weightWastage = WeightWastageModel(
      id: '',
      warehouseId: _selectedWarehouseId,
      outletId: _selectedOutletId,
      userId: _currentUserId,
      reason: _reasonController.text.trim(),
      weightWastageItems: weightWastageItems,
    );

    context.read<WeightWastageBloc>().add(CreateWeightWastage(weightWastage));
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }
}

/// ================= WEIGHT WASTAGE ITEM DIALOG =================

class _WeightWastageItemDialog extends StatefulWidget {
  final Map<String, dynamic>? existingItem;
  final Function(Map<String, dynamic>) onSave;

  const _WeightWastageItemDialog({
    this.existingItem,
    required this.onSave,
  });

  @override
  State<_WeightWastageItemDialog> createState() => _WeightWastageItemDialogState();
}

class _WeightWastageItemDialogState extends State<_WeightWastageItemDialog> {
  String? _selectedProductId;
  String? _productName;
  String? _productCode;
  double _weightWastage = 0.0;
  final TextEditingController _itemReasonController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  List<ProductModel> _cachedProducts = [];

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(LoadProduct());
    if (widget.existingItem != null) {
      _selectedProductId = widget.existingItem!['productId']?.toString();
      _productName = widget.existingItem!['productName']?.toString();
      _productCode = widget.existingItem!['productCode']?.toString();
      _weightWastage = widget.existingItem!['quantity'] ?? 0.0;
      _weightController.text = _weightWastage > 0 ? _weightWastage.toString() : '';
      _itemReasonController.text = widget.existingItem!['reason']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _itemReasonController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingItem == null ? AppLocalizations.of(context).addWeightWastageItem : AppLocalizations.of(context).editWeightWastageItem),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Product Selection
            BlocBuilder<ProductBloc, ProductState>(
              builder: (context, state) {
                if (state is ProductLoaded) {
                  _cachedProducts = state.products.where((p) => !p.deleted).toList();
                }

                if (state is ProductLoading && _cachedProducts.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (_cachedProducts.isEmpty && state is! ProductLoading) {
                  return Text(AppLocalizations.of(context).errorLoadingProducts2);
                }

                return ProductSearchableSelector(
                  label: AppLocalizations.of(context).product2,
                  selectedProductId: _selectedProductId,
                  products: _cachedProducts,
                  isSale: false,
                  onProductSelected: (selectedProduct) {
                    setState(() {
                      _selectedProductId = selectedProduct.id;
                      _productName = selectedProduct.name;
                      _productCode = selectedProduct.code;
                    });
                  },
                );
              },
            ),

            const SizedBox(height: 16),

            // Weight Wastage Input
            TextInputField(
              controller: _weightController,
              label: AppLocalizations.of(context).weightWastage2,
              keyboardType: TextInputType.number,
              hintText: AppLocalizations.of(context).enterWeightWastageAmount,
              onChanged: (v) {
                final parsed = double.tryParse(v) ?? 0.0;
                setState(() => _weightWastage = parsed);
              },
            ),

            const SizedBox(height: 16),

            // Item-specific reason
            TextInputField(
              controller: _itemReasonController,
              label: AppLocalizations.of(context).itemReasonOptional,
              hintText: AppLocalizations.of(context).reasonForThisSpecificItemSWeightWastage,
              maxLines: 2,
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
            if (_selectedProductId == null || _selectedProductId!.isEmpty) {
              WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAProduct);
              return;
            }

            if (_weightWastage <= 0) {
              WarningSnackBar.show(context, message: AppLocalizations.of(context).weightWastageMustBeGreaterThan0);
              return;
            }

            widget.onSave({
              'productId': _selectedProductId!,
              'productName': _productName ?? 'Unknown Product',
              'productCode': _productCode ?? '',
              'quantity': _weightWastage,
              'reason': _itemReasonController.text.trim(),
            });

            Navigator.pop(context);
          },
          child: Text(AppLocalizations.of(context).save),
        ),
      ],
    );
  }
}