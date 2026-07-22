import 'package:deep_manage_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Bloc/PaymentType/PaymentTypeEvent.dart';
import '../../Bloc/Product/ProductEvent.dart';
import '../../Bloc/Sale/SaleBloc.dart';
import '../../Bloc/Sale/SaleEvent.dart';
import '../../Bloc/Sale/SaleState.dart';
import '../../Bloc/Product/ProductBloc.dart';
import '../../Bloc/Product/ProductState.dart';
import '../../Bloc/User/UserBloc.dart';
import '../../Bloc/User/UserEvent.dart';
import '../../Bloc/User/UserState.dart';
import '../../Bloc/Outlet/OutletBloc.dart';
import '../../Bloc/Outlet/OutletEvent.dart';
import '../../Bloc/Outlet/OutletState.dart';
import '../../Bloc/PaymentType/PaymentTypeBloc.dart';
import '../../Bloc/PaymentType/PaymentTypeState.dart';
import '../../Component/Buttons/PrimaryButton.dart';
import '../../Component/GlobalScaffold/GlobalScaffold.dart';
import '../../Component/Inputs/DropDownInputField.dart';
import '../../Component/Inputs/TextInputField.dart';
import '../../Component/SnackBar/SuccessSnackBar.dart';
import '../../Component/SnackBar/WarningSnackBar.dart';
import '../../Styles/AppText.dart';
import '../../Model/Sale/SaleModel.dart';
import '../../Bloc/TaxRate/TaxRateBloc.dart';
import '../../Bloc/TaxRate/TaxRateEvent.dart';
import '../../Bloc/TaxRate/TaxRateState.dart';

class UpdateSaleScreen extends StatefulWidget {
  final String saleId;

  const UpdateSaleScreen({super.key, required this.saleId});

  @override
  State<UpdateSaleScreen> createState() => _UpdateSaleScreenState();
}

class _UpdateSaleScreenState extends State<UpdateSaleScreen> {
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _cartDiscountPercentController = TextEditingController();
  final TextEditingController _cartDiscountAmountController = TextEditingController();


  final TextEditingController _saleDateController = TextEditingController();

  String? _selectedOutletId;
  String? _selectedOutletName;
  String? _selectedCustomerId;
  String? _selectedCustomerName;
  String? _selectedPaymentTypeId;
  String? _selectedPaymentTypeName;
  List<Map<String, dynamic>> _saleItems = [];

  bool _isLoading = false;
  bool _initialDataLoaded = false;
  String _currentUserId = '';
  String _currentUserName = '';

  @override
  void initState() {
    super.initState();
    _getCurrentUser();
    context.read<SaleBloc>().add(LoadSaleById(widget.saleId));
    context.read<ProductBloc>().add(LoadProduct());
    context.read<OutletBloc>().add(LoadOutlet(showDeleted: false));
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
      title: AppLocalizations.of(context).updateSale,
      body: BlocConsumer<SaleBloc, SaleState>(
        listener: (context, state) {
          if (state is SaleLoadedSingle && !_initialDataLoaded) {
            final sale = state.sale;
            _referenceController.text = sale.reference;
            _saleDateController.text = sale.saleDate ?? _formatDate(DateTime.now());
            _selectedOutletId = sale.outletId;
            _selectedOutletName = sale.outletName;
            _selectedCustomerId = sale.customerId;
            _selectedCustomerName = sale.customerName;
            _selectedPaymentTypeId = sale.paymentTypeId;
            _selectedPaymentTypeName = sale.paymentTypeName;
            _saleItems = sale.saleItems.map((item) {
              return {
                'productId': item['productId'],
                'productName': item['productName'],
                'productCode': item['productCode'] ?? '',
                'productUnit': item['productUnit'] ?? '',
                'quantity': item['quantity'] ?? 1.0,
                'salePrice': item['salePrice'] ?? 0.0,
                'itemTotal': item['itemTotal'] ?? 0.0,
              };
            }).toList();
            _initialDataLoaded = true;
          }
          if (state is SaleUpdated) {
            SuccessSnackBar.show(context, message: AppLocalizations.of(context).saleUpdatedSuccessfully2);
            Navigator.pop(context);
          }
          if (state is SaleError) {
            WarningSnackBar.show(context, message: state.message);
            setState(() => _isLoading = false);
          }
        },
        builder: (context, state) {
          if (state is SaleLoading && !_initialDataLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is SaleLoadedSingle && state.sale.deleted) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.block, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context).saleIsDeleted,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(color: Colors.red, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context).thisSaleHasBeenDeletedAndCannotBeUpdated,
                      textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context).goBack)),
                ],
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppLocalizations.of(context).saleInformation, style: AppText.SubHeadingText()),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _referenceController,
                  label: AppLocalizations.of(context).referenceNumber,
                  hintText: AppLocalizations.of(context).enterSaleReference,
                ),
                const SizedBox(height: 16),
                TextInputField(
                  controller: _saleDateController,
                  label: AppLocalizations.of(context).saleDate2,
                  hintText: AppLocalizations.of(context).yyyyMmDd,
                ),
                const SizedBox(height: 16),
                BlocBuilder<OutletBloc, OutletState>(
                  builder: (context, state) {
                    if (state is OutletLoaded) {
                      return DropDownInputField<String>(
                        label: AppLocalizations.of(context).outlet2,
                        value: _selectedOutletId,
                        items: state.outlets
                            .where((o) => !o.deleted)
                            .map((o) => DropdownMenuItem(value: o.id, child: Text(o.name)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            final outlet = state.outlets.firstWhere((o) => o.id == v);
                            setState(() {
                              _selectedOutletId = v;
                              _selectedOutletName = outlet.name;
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
                        label: AppLocalizations.of(context).customer,
                        value: _selectedCustomerId,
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
                              _selectedCustomerId = v;
                              _selectedCustomerName = "${user.firstName} ${user.lastName}";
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
                    Text(AppLocalizations.of(context).saleItems, style: AppText.SubHeadingText()),
                    IconButton(
                        onPressed: _addSaleItem,
                        icon: Icon(Icons.add_circle_outline, color: Theme.of(context).primaryColor)),
                  ],
                ),
                const SizedBox(height: 16),
                if (_saleItems.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text(AppLocalizations.of(context).noItemsAddedClickTheButtonToAddItems, style: TextStyle(color: Colors.grey.shade600))),
                  ),
                ..._saleItems.asMap().entries.map((e) => _buildSaleItemCard(e.key, e.value)),
                const SizedBox(height: 16),

                Card(
                  color: Colors.blue.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppLocalizations.of(context).totalAmount2,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade800,
                          ),
                        ),
                        Text(
                          '\$${_saleItems.fold<double>(
                            0,
                                (sum, item) =>
                            sum + ((item['itemTotal'] ?? 0).toDouble()),
                          ).toStringAsFixed(2)}',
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
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: PrimaryButton(
                    text: _isLoading ? 'Updating...' : 'Update Sale',
                    onPressed: _isLoading ? null : _updateSale,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSaleItemCard(int index, Map<String, dynamic> item) {
    final productName = item['productName'] ?? 'Unknown Product';
    final productCode = item['productCode'] ?? '';
    final quantity = item['quantity'] ?? 0.0;
    final price = item['salePrice'] ?? 0.0;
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
                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 20), onPressed: () => _editSaleItem(index)),
                    IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => _removeSaleItem(index)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text('Quantity: $quantity', style: TextStyle(color: Colors.grey.shade600))),
                Expanded(child: Text('Price: \$${price.toStringAsFixed(2)}', style: TextStyle(color: Colors.grey.shade600))),
                Expanded(child: Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _addSaleItem() {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        onSave: (item) {
          setState(() => _saleItems.add(item));
        },
      ),
    );
  }

  void _editSaleItem(int index) {
    showDialog(
      context: context,
      builder: (_) => _ProductDialog(
        existingItem: _saleItems[index],
        onSave: (item) {
          setState(() => _saleItems[index] = item);
        },
      ),
    );
  }

  void _removeSaleItem(int index) {
    setState(() => _saleItems.removeAt(index));
  }

  Future<void> _updateSale() async {
    if (_referenceController.text.isEmpty || _selectedOutletId == null || _saleItems.isEmpty || _currentUserId.isEmpty) {
      WarningSnackBar.show(context, message: AppLocalizations.of(context).pleaseCompleteAllRequiredFields);
      return;
    }
    setState(() => _isLoading = true);
    final now = DateTime.now();
    final sale = SaleModel(
      id: widget.saleId,
      customerId: _selectedCustomerId,
      customerName: _selectedCustomerName,
      soldById: _currentUserId,
      soldByName: _currentUserName,
      outletId: _selectedOutletId!,
      outletName: _selectedOutletName ?? '',
      reference: _referenceController.text.trim(),
      saleDate: _saleDateController.text.trim(),
      paymentTypeId: _selectedPaymentTypeId,
      paymentTypeName: _selectedPaymentTypeName,
      saleItems: _saleItems,
      totalDiscountPercent: double.tryParse(_cartDiscountPercentController.text),
      totalDiscountAmount: double.tryParse(_cartDiscountAmountController.text),
      updatedDate: _formatDate(now),
      updatedTime: "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}",
      updatedById: _currentUserId,
      totalAmount: _calculateTotalAmount(),
    );
    context.read<SaleBloc>().add(UpdateSale(widget.saleId, sale));
  }

  double _calculateTotalAmount() {
    double itemsTotal = _saleItems.fold(0.0, (sum, item) {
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

    _saleDateController.dispose();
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
      price = (widget.existingItem!['salePrice'] as num).toDouble();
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
            title: Text(widget.existingItem == null ? "Add Product" : "Edit Product"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropDownInputField<String>(
                    label: AppLocalizations.of(context).product2,
                    value: productId,
                    items: products.map((p) => DropdownMenuItem(value: p.id, child: Text("${p.name} (${p.code ?? 'No Code'})"))).toList(),
                    onChanged: (v) {
                      if (v != null) {
                        final p = products.firstWhere((p) => p.id == v);
                        setState(() {
                          productId = v;
                          productName = p.name;
                          productCode = p.code;
                        });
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
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(AppLocalizations.of(context).itemTotal, style: TextStyle(fontWeight: FontWeight.bold)),
                          Text("\${_computeItemTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                    'salePrice': price,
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