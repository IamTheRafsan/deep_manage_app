import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Purchase/PurchaseBloc.dart';
import '../../Bloc/Purchase/PurchaseEvent.dart';
import '../../Bloc/Purchase/PurchaseState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Warehouse/WarehouseBloc.dart';
import '../../Bloc/Warehouse/WarehouseEvent.dart';
import '../../Bloc/Warehouse/WarehouseState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/ProductSearchableSelector.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/Purchase/PurchaseModel.dart';
import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';
import 'package:deep_manage_app/Component/Cards/FormCard.dart';
import 'package:deep_manage_app/Styles/AppTokens.dart';
import 'package:deep_manage_app/Styles/Color.dart';

class UpdatePurchaseScreen extends StatefulWidget {
  final String purchaseId;

  const UpdatePurchaseScreen({super.key, required this.purchaseId});

  @override
  State<UpdatePurchaseScreen> createState() => _UpdatePurchaseScreenState();
}

class _UpdatePurchaseScreenState extends State<UpdatePurchaseScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _cartDiscountPercentController = TextEditingController();
  final TextEditingController _cartDiscountAmountController = TextEditingController();


  final TextEditingController _purchaseDateController = TextEditingController();

  String? _selectedWarehouseId;
  String? _selectedWarehouseName;
  String? _selectedSupplierId;
  String? _selectedSupplierName;
  String? _selectedPaymentTypeId;
  String? _selectedPaymentTypeName;
  List<Map<String, dynamic>> _purchaseItems = [];

  bool _isLoading = false;
  bool _initialDataLoaded = false;
  String _currentUserId = '';
  String _currentUserName = '';

  @override
  void initState() {
    super.initState();
    _getCurrentUser();
    context.read<PurchaseBloc>().add(LoadPurchaseById(widget.purchaseId));
    context.read<ProductBloc>().add(LoadProduct());
    context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    context.read<TaxRateBloc>().add(LoadTaxRates());
    context.read<UserBloc>().add(LoadUser());
  }

  Future<void> _getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentUserId = prefs.getString('userId') ?? '';
      _currentUserName = prefs.getString('userName') ?? '';
    });
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).updatePurchase,
      body: BlocConsumer<PurchaseBloc, PurchaseState>(
        listener: (context, state) {
          if (state is PurchaseLoadedSingle && !_initialDataLoaded) {
            final purchase = state.purchase;
            _referenceController.text = purchase.reference;
            _purchaseDateController.text = purchase.purchaseDate ?? _formatDate(DateTime.now());
            _selectedWarehouseId = purchase.warehouseId;
            _selectedWarehouseName = purchase.warehouseName;
            _selectedSupplierId = purchase.supplierId;
            _selectedSupplierName = purchase.supplierName;
            _selectedPaymentTypeId = purchase.paymentTypeId;
            _selectedPaymentTypeName = purchase.paymentTypeName;
            _purchaseItems = purchase.purchaseItems.map((item) {
              return {
                'productId': item['productId'],
                'productName': item['productName'],
                'productCode': item['productCode'] ?? '',
                'productUnit': item['productUnit'] ?? '',
                'quantity': item['quantity'] ?? 1.0,
                'purchasePrice': item['purchasePrice'] ?? 0.0,
                'itemTotal': item['itemTotal'] ?? 0.0,
              };
            }).toList();
            _initialDataLoaded = true;
          }
          if (state is PurchaseUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).purchaseUpdatedSuccessfully2);
            Navigator.pop(context);
          }
          if (state is PurchaseError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          if (state is PurchaseLoading && !_initialDataLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PurchaseLoadedSingle && state.purchase.deleted) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.block, size: 64, color: color.danger),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).purchaseIsDeleted,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: color.danger, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context).thisPurchaseHasBeenDeletedAndCannotBeUpdated,
                      textAlign: TextAlign.center, style: TextStyle(color: color.textMuted)),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).goBack)),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.section),
            child: FormCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).purchaseInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).referenceNumber,
                  hintText: AppLocalizations.of(context).enterPurchaseReference,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _purchaseDateController,
                  label: AppLocalizations.of(context).purchaseDate2,
                  hintText: AppLocalizations.of(context).yyyyMmDd,
                ),
                const SizedBox(height: 16),
                BlocBuilder<WarehouseBloc, WarehouseState>(
                  builder: (context, state) {
                    if (state is WarehouseLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).warehouse2,
                        value: _selectedWarehouseId,
                        items: state.warehouses
                            .where((w) => !w.deleted)
                            .map((w) => DropdownMenuItem(value: w.id, child: Text(w.name)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final wh = state.warehouses.firstWhere((w) => w.id == v);
                            setState(() {
                              _selectedWarehouseId = v;
                              _selectedWarehouseName = wh.name;
                            });
                          }
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 16),
                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    if (state is UserLoaded) {
                      return DropDownInputField<String>(
                        subtitleOf: subtitleLookup(state.users, (u) => u.userId, (u) => u.mobile),
                        label: AppLocalizations.of(context).supplier,
                        value: _selectedSupplierId,
                        items: state.users
                            .where((u) => !u.deleted)
                            .map((u) => DropdownMenuItem(
                          value: u.userId,
                          child: Text("${u.firstName} ${u.lastName}"),
                        ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final user = state.users.firstWhere((u) => u.userId == v);
                            setState(() {
                              _selectedSupplierId = v;
                              _selectedSupplierName = "${user.firstName} ${user.lastName}";
                            });
                          }
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 16),
                BlocBuilder<PaymentTypeBloc, PaymentTypeState>(
                  builder: (context, state) {
                    if (state is PaymentTypeLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).paymentType,
                        value: _selectedPaymentTypeId,
                        items: state.paymentTypes
                            .where((p) => !p.deleted)
                            .map((p) => DropdownMenuItem(value: p.id, child: Text(p.name)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final pt = state.paymentTypes.firstWhere((p) => p.id == v);
                            setState(() {
                              _selectedPaymentTypeId = v;
                              _selectedPaymentTypeName = pt.name;
                            });
                          }
                        },
                      );
                    }
                    return const CircularProgressIndicator();
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context).purchaseItems, style: AppText.SubHeadingText()),
                    IconButton(
                        onPressed: _addPurchaseItem,
                        icon: Icon(Icons.add_circle_outline, color: Theme.of(context).primaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                if (_purchaseItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(border: Border.all(color: color.inputBorder), borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text(AppLocalizations.of(context).noItemsAddedClickTheButtonToAddItems, style: TextStyle(color: color.textMuted))),
                  ),
                ..._purchaseItems.asMap().entries.map((e) => _buildPurchaseItemCard(e.key, e.value)),
                const SizedBox(height: 16),

                Card(
                  color: color.infoTint,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).totalAmount2,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: color.info,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '৳${_purchaseItems.fold<double>(
                              0,
                                  (sum, item) =>
                              sum + ((item['itemTotal'] ?? 0).toDouble()),
                            ).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: color.info,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    text: AppLocalizations.of(context)?.updatePurchase ?? 'Update Purchase',
                    isLoading: _isLoading,
                    onPressed: _updatePurchase,
                  ),
                ),
              ],
            )),
          );
        },
      ),
    );
  }

  Widget _buildPurchaseItemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = item['quantity'] ?? 0.0;
    final price = item['purchasePrice'] ?? 0.0;
    final discountPercent = item['discountPercent'] ?? 0.0;
    final discountAmount = item['discountAmount'] ?? 0.0;
    final taxPercent = item['taxPercent'] ?? 0.0;
    final taxAmount = item['taxAmount'] ?? 0.0;
    final total = (item['itemTotal'] ?? (quantity * price)).toDouble();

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
                Expanded(child: Text('$productName ${productCode.isNotEmpty ? '($productCode)' : ''}', style: const TextStyle(fontWeight: FontWeight.bold))),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit, color: color.info, size: 20), onPressed: () => _editPurchaseItem(index)),
                    IconButton(icon: const Icon(Icons.delete, color: color.danger, size: 20), onPressed: () => _removePurchaseItem(index)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text('${AppLocalizations.of(context).quantity}: $quantity', style: TextStyle(color: color.textMuted))),
                Expanded(child: Text('${AppLocalizations.of(context).price}: ৳${price.toStringAsFixed(2)}', style: TextStyle(color: color.textMuted))),
                Expanded(child: Text('${AppLocalizations.of(context).lblTotal}: ৳${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addPurchaseItem() {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        onSave: (item) {
          setState(() => _purchaseItems.add(item));
        },
      ),
    );
  }

  void _editPurchaseItem(int index) {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        existingItem: _purchaseItems[index],
        onSave: (item) {
          setState(() => _purchaseItems[index] = item);
        },
      ),
    );
  }

  void _removePurchaseItem(int index) {
    setState(() => _purchaseItems.removeAt(index));
  }

  Future<void> _updatePurchase() async {
    if (_referenceController.text.isEmpty || _selectedWarehouseId == null || _purchaseItems.isEmpty || _currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseCompleteAllRequiredFields);
      return;
    }
    setState(() => _isLoading = true);
    final now = DateTime.now();
    final purchase = PurchaseModel(
      id: widget.purchaseId,
      supplierId: _selectedSupplierId,
      supplierName: _selectedSupplierName,
      purchasedById: _currentUserId,
      purchasedByName: _currentUserName,
      warehouseId: _selectedWarehouseId!,
      warehouseName: _selectedWarehouseName ?? '',
      reference: _referenceController.text.trim(),
      purchaseDate: _purchaseDateController.text.trim(),
      paymentTypeId: _selectedPaymentTypeId,
      paymentTypeName: _selectedPaymentTypeName,
      purchaseItems: _purchaseItems,
      totalDiscountPercent: double.tryParse(_cartDiscountPercentController.text),
      totalDiscountAmount: double.tryParse(_cartDiscountAmountController.text),
      updatedDate: _formatDate(now),
      updatedTime: "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      updatedById: _currentUserId,
      totalAmount: _calculateTotalAmount(),
    );
    context.read<PurchaseBloc>().add(UpdatePurchase(widget.purchaseId, purchase));
  }

  double _calculateTotalAmount() {
    double itemsTotal = _purchaseItems.fold(0.0, (sum, item) {
      return sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0);
    });

    double cartDiscountPercent = double.tryParse(_cartDiscountPercentController.text) ?? 0.0;
    double cartDiscountAmount = double.tryParse(_cartDiscountAmountController.text) ?? 0.0;

    double discount = 0.0;
    if (cartDiscountPercent > 0) {
      discount = (itemsTotal * cartDiscountPercent / 100 * 100).roundToDouble() / 100;
    } else if (cartDiscountAmount > 0) {
      discount = cartDiscountAmount;
    }

    if (discount > itemsTotal) {
      discount = itemsTotal;
    }

    return itemsTotal - discount;
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _cartDiscountPercentController.dispose();
    _cartDiscountAmountController.dispose();

    _purchaseDateController.dispose();
    super.dispose();
  }
}

class _ProductDialog extends StatefulWidget {
  final Map<String, dynamic>? existingItem;
  final Function(Map<String, dynamic>) onSave;

  const _ProductDialog({this.existingItem, required this.onSave});

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  String? productId;
  String? productName;
  String? productCode;
  String? productUnit;
  double quantity = 1;
  double price = 0;
  double discountPercent = 0;
  double discountAmount = 0;
  double taxPercent = 0;
  double taxAmount = 0;
  String? selectedTaxRateId;

  double _round2(double v) => (v * 100).roundToDouble() / 100;

  double _computeItemTotal() {
    final subtotal = price * quantity;
    double discount = discountPercent > 0
        ? _round2(subtotal * discountPercent / 100)
        : (discountAmount > 0 ? discountAmount : 0);
    if (discount > subtotal) discount = subtotal;
    final afterDiscount = subtotal - discount;
    final tax = taxPercent > 0
        ? _round2(afterDiscount * taxPercent / 100)
        : (taxAmount > 0 ? taxAmount : 0);
    return afterDiscount + tax;
  }


  @override
  void initState() {
    super.initState();
    if (widget.existingItem != null) {
      productId = widget.existingItem!['productId'].toString();
      productName = widget.existingItem!['productName']?.toString();
      productCode = widget.existingItem!['productCode']?.toString();
      productUnit = widget.existingItem!['productUnit']?.toString();
      quantity = (widget.existingItem!['quantity'] as num).toDouble();
      price = (widget.existingItem!['purchasePrice'] as num).toDouble();
      discountPercent = (widget.existingItem!['discountPercent'] as num?)?.toDouble() ?? 0.0;
      discountAmount = (widget.existingItem!['discountAmount'] as num?)?.toDouble() ?? 0.0;
      taxPercent = (widget.existingItem!['taxPercent'] as num?)?.toDouble() ?? 0.0;
      taxAmount = (widget.existingItem!['taxAmount'] as num?)?.toDouble() ?? 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoading) {
          return const AlertDialog(content: Center(child: CircularProgressIndicator()));
        }
        if (state is ProductError) {
          return AlertDialog(title: Text(AppLocalizations.of(context).error), content: Text(state.message), actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).ok))
          ]);
        }
        if (state is ProductLoaded) {
          final products = state.products.where((p) => !p.deleted).toList();
          if (products.isEmpty) {
            return AlertDialog(title: Text(AppLocalizations.of(context).noProducts), content: Text(AppLocalizations.of(context).noProductsAvailable2), actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).ok))
            ]);
          }
          if (productId == null && products.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                productId = products[0].id;
                productName = products[0].name;
                productCode = products[0].code;
              });
            });
          }
          return AlertDialog(
            title: Text(widget.existingItem == null ? AppLocalizations.of(context).addProduct : AppLocalizations.of(context).editProduct),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ProductSearchableSelector(
                    label: AppLocalizations.of(context).product2,
                    selectedProductId: productId,
                    products: products,
                    isSale: false,
                    onProductSelected: (p) {
                      setState(() {
                        productId = p.id;
                        productName = p.name;
                        productCode = p.code;
                        if (price == 0.0 && p.costPrice != null && p.costPrice! > 0) {
                          price = p.costPrice!;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: AppLocalizations.of(context).price2,
                    keyboardType: TextInputType.number,
                    hintText: price.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      if (parsed >= 0) {
                        setState(() => price = parsed);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: AppLocalizations.of(context).discount,
                    keyboardType: TextInputType.number,
                    hintText: discountPercent.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => discountPercent = parsed >= 0 ? parsed : 0.0);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: AppLocalizations.of(context).discountAmount,
                    keyboardType: TextInputType.number,
                    hintText: discountAmount.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => discountAmount = parsed >= 0 ? parsed : 0.0);
                    },
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<TaxRateBloc, TaxRateState>(
                    builder: (context, state) {
                      if (state is TaxRateLoaded) {
                        return DropDownInputField<String>(
                          label: AppLocalizations.of(context).taxRate,
                          value: selectedTaxRateId,
                          items: [
                            DropdownMenuItem<String>(value: "", child: Text(AppLocalizations.of(context).noneManual)),
                            ...state.taxRates.where((t) => !t.deleted).map((t) => DropdownMenuItem<String>(
                              value: t.id,
                              child: Text("${t.name} (${t.rate}%)"),
                            )).toList()
                          ],
                          onChanged: (v) {
                            setState(() {
                              selectedTaxRateId = v == "" ? null : v;
                              if (selectedTaxRateId != null) {
                                final selected = state.taxRates.firstWhere((t) => t.id == v);
                                taxPercent = selected.rate;
                              } else {
                                taxPercent = 0.0;
                              }
                            });
                          },
                        );
                      } else if (state is TaxRateLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: AppLocalizations.of(context).taxManual,
                    keyboardType: TextInputType.number,
                    hintText: taxPercent.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() {
                        taxPercent = parsed >= 0 ? parsed : 0.0;
                        selectedTaxRateId = null; // Clear dropdown selection
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: AppLocalizations.of(context).taxAmount,
                    keyboardType: TextInputType.number,
                    hintText: taxAmount.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 0.0;
                      setState(() => taxAmount = parsed >= 0 ? parsed : 0.0);
                    },
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: color.infoTint,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).itemTotal,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                "৳${_computeItemTotal().toStringAsFixed(2)}",
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).cancel)),
              ElevatedButton(
                onPressed: () {
                  if (productId == null) return;
                  widget.onSave({
                    'productId': productId!,
                    'productName': productName ?? 'Unknown Product',
                    'productCode': productCode,
                    'productUnit': productUnit,
                    'quantity': quantity,
                    'purchasePrice': price,
                    'discountPercent': discountPercent,
                    'discountAmount': discountAmount,
                    'taxPercent': taxPercent,
                    'taxAmount': taxAmount,
                    'itemTotal': _computeItemTotal(),
                  });
                  Navigator.pop(context);
                },
                child: Text(AppLocalizations.of(context).save),
              ),
            ],
          );
        }
        return const AlertDialog(content: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
