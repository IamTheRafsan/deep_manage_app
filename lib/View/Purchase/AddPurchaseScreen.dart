import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:deep_manage_app/Model/Purchase/PurchaseModel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/Purchase/PurchaseBloc.dart';
import '../../Bloc/Purchase/PurchaseEvent.dart';
import '../../Bloc/Purchase/PurchaseState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/Warehouse/WarehouseBloc.dart';
import '../../Bloc/Warehouse/WarehouseEvent.dart';
import '../../Bloc/Warehouse/WarehouseState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';

class AddPurchaseScreen extends StatefulWidget {
  const AddPurchaseScreen({super.key});

  @override
  State<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends State<AddPurchaseScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _cartDiscountPercentController = TextEditingController();
  final TextEditingController _cartDiscountAmountController = TextEditingController();



  String? warehouseId;
  String? warehouseName;
  String? supplierId;
  String? supplierName;
  String? paymentTypeId;
  String? paymentTypeName;

  List<Map<String, dynamic>> purchaseItems = [];

  bool isLoading = false;
  String currentUserId = '';
  String currentUserName = '';

  @override
  void initState() {
    super.initState();
    _loadUser();

    context.read<WarehouseBloc>().add(LoadWarehouse(showDeleted: false));
    context.read<ProductBloc>().add(LoadProduct());
    context.read<PaymentTypeBloc>().add(LoadPaymentTypes());
    context.read<TaxRateBloc>().add(LoadTaxRates());
    context.read<UserBloc>().add(LoadUser());
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      currentUserId = prefs.getString('userId') ?? '';
      currentUserName = prefs.getString('userName') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlobalScaffold(
      title: AppLocalizations.of(context).addPurchase,
      body: BlocConsumer<PurchaseBloc, PurchaseState>(
        listener: (context, state) {
          if (state is PurchaseCreated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).purchaseCreatedSuccessfully);
            context.read<ProductBloc>().add(LoadProduct());
            Navigator.pop(context);
          }
          if (state is PurchaseError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => isLoading = false);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Reference
                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).reference2,
                  hintText: AppLocalizations.of(context).enterPurchaseReference,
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

                /// Supplier
                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    if (state is UserLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).supplier,
                        value: supplierId,
                        items: state.users
                            .where((u) =>
                                !u.deleted &&
                                (u.userType?.toUpperCase() == 'SUPPLIER' ||
                                    u.roles.any((r) => r.toLowerCase() == 'supplier')))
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
                              supplierId = v;
                              supplierName = "${selectedUser.firstName} ${selectedUser.lastName}";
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
                          child: Text(p.name.toLowerCase() == 'cash'
                              ? AppLocalizations.of(context).cash
                              : p.name),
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

                const SizedBox(height: 24),

                /// Purchase Items
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppLocalizations.of(context).purchaseItems, style: AppText.SubHeadingText()),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: _addItem,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),

                if (purchaseItems.isEmpty)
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

                ...purchaseItems.asMap().entries.map(
                      (e) => _itemCard(e.key, e.value),
                ),


                // Cart Discount UI
                if (purchaseItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  TextInputField(
                    controller: _cartDiscountPercentController,
                    label: AppLocalizations.of(context).cartDiscount,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalItems2, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                          Text(purchaseItems.length.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green.shade800)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: Colors.purple.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalQuantity, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple.shade800)),
                          Text(
                            purchaseItems.fold<double>(0.0, (sum, item) => sum + (double.tryParse(item['quantity']?.toString() ?? '0') ?? 0.0)).toStringAsFixed(2),
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.purple.shade800),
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
                          Text(AppLocalizations.of(context).subTotal, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
                          Text("৳${(purchaseItems.fold(0.0, (sum, item) => sum + (double.tryParse(item['itemTotal']?.toString() ?? '0') ?? 0.0))).toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.orange.shade800)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).totalAmount2, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
                          Text("৳${_calculateTotalAmount().toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blue.shade800)),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 30),

                PrimaryButton(
                  text: isLoading
                      ? AppLocalizations.of(context).savingEllipsis
                      : AppLocalizations.of(context).createPurchase,
                  onPressed: isLoading ? null : _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ITEM CARD WITH EDIT + DELETE
  Widget _itemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = item['quantity'] ?? 0.0;
    final price = item['purchasePrice'] ?? 0.0;
    final discountPercent = item['discountPercent'] ?? 0.0;
    final discountAmount = item['discountAmount'] ?? 0.0;
    final taxPercent = item['taxPercent'] ?? 0.0;
    final taxAmount = item['taxAmount'] ?? 0.0;
    final total = (item['itemTotal'] ?? (quantity * price)).toDouble();
    final unit = item['productUnit'] ?? '';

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
            Wrap(
              spacing: 16,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Quantity: $quantity $unit',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                Text(
                  'Price: ৳${price.toStringAsFixed(2)}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                if (discountPercent > 0 || discountAmount > 0)
                  Text(
                    'Disc: ${discountPercent > 0 ? '$discountPercent%' : '৳$discountAmount'}',
                    style: TextStyle(color: Colors.orange.shade700),
                  ),
                if (taxPercent > 0 || taxAmount > 0)
                  Text(
                    'Tax: ${taxPercent > 0 ? '$taxPercent%' : '৳$taxAmount'}',
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                Text(
                  'Total: ৳${total.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _deleteItem(int index) {
    setState(() => purchaseItems.removeAt(index));
  }

  void _editItem(int index) {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        existingItem: purchaseItems[index],
        onSave: (item) {
          setState(() => purchaseItems[index] = item);
        },
      ),
    );
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        onSave: (item) {
          setState(() => purchaseItems.add(item));
        },
      ),
    );
  }

  double _calculateTotalAmount() {
    double itemsTotal = purchaseItems.fold(0.0, (sum, item) {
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

  /// SUBMIT - FIXED
  void _submit() {
    // Validation
    if (_referenceController.text.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseEnterReferenceNumber);
      return;
    }

    if (warehouseId == null) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAWarehouse);
      return;
    }

    if (purchaseItems.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseAddAtLeastOneItem);
      return;
    }

    if (currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).userNotAuthenticated);
      return;
    }

    setState(() => isLoading = true);

    final now = DateTime.now();

    // Create PurchaseModel object
    final purchase = PurchaseModel(
      id: '',
      supplierId: supplierId,
      purchasedById: currentUserId,
      warehouseId: warehouseId!,
      reference: _referenceController.text.trim(),
      purchaseDate: "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}",
      paymentTypeId: paymentTypeId,
      purchaseItems: purchaseItems,
      totalDiscountPercent: double.tryParse(_cartDiscountPercentController.text),
      totalDiscountAmount: double.tryParse(_cartDiscountAmountController.text),
      totalAmount: _calculateTotalAmount(),
    );

    // Pass PurchaseModel to the event
    context.read<PurchaseBloc>().add(CreatePurchase(purchase));
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _cartDiscountPercentController.dispose();
    _cartDiscountAmountController.dispose();

    super.dispose();
  }
}

/// ================= PRODUCT DIALOG =================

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
          return const AlertDialog(
            content: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is ProductError) {
          return AlertDialog(
            title: Text(AppLocalizations.of(context).error),
            content: Text(state.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(AppLocalizations.of(context).ok),
              ),
            ],
          );
        }

        if (state is ProductLoaded) {
          final products = state.products.where((p) => !p.deleted).toList();

          if (products.isEmpty) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context).noProducts),
              content: Text(AppLocalizations.of(context).noProductsAvailablePleaseAddProductsFirst),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(AppLocalizations.of(context).ok),
                ),
              ],
            );
          }

          // Auto-select first product if not selected
          if (productId == null && products.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() {
                productId = products[0].id;
                productName = products[0].name;
                productCode = products[0].code;
               // productUnit = products[0].unit;
                //price = products[0].purchasePrice ?? 0.0;
              });
            });
          }

          return AlertDialog(
            title: Text(widget.existingItem == null ? "Add Product" : "Edit Product"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropDownInputField<String>(
                    label: AppLocalizations.of(context).product2,
                    value: productId,
                    items: products
                        .map((p) => DropdownMenuItem<String>(
                      value: p.id,
                      child: Text("${p.name} (${p.code ?? 'No Code'})"),
                    ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        final selectedProduct = products.firstWhere((p) => p.id == v);
                        setState(() {
                          productId = v;
                          productName = selectedProduct.name;
                          productCode = selectedProduct.code;
                          // productUnit = selectedProduct.unit;
                          // price = selectedProduct.purchasePrice ?? 0.0;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  TextInputField(
                    label: AppLocalizations.of(context).quantity,
                    keyboardType: TextInputType.number,
                    hintText: quantity.toString(),
                    onChanged: (v) {
                      final parsed = double.tryParse(v) ?? 1.0;
                      if (parsed > 0) {
                        setState(() => quantity = parsed);
                      }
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
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).itemTotal, style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("৳${_computeItemTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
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
                  if (productId == null || productId!.isEmpty) {
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseSelectAProduct);
                    return;
                  }

                  if (quantity <= 0) {
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).quantityMustBeGreaterThan0);
                    return;
                  }

                  if (price < 0) {
                    WarningSnackBar.show(context, message: AppLocalizations.of(context).priceCannotBeNegative);
                    return;
                  }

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

        return const AlertDialog(
          content: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}